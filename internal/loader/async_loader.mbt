///|
async fn[T : @host.HostFs] read_justfile(
  host : T,
  path : @path.PathValue,
) -> Bytes raise LoaderError {
  @host.HostFs::read_source(
    host,
    path,
    @lexer.LexerLimits::default().max_source_bytes(),
  ) catch {
    error => {
      let metadata = @host.HostFs::metadata(host, path) catch {
        _ => raise Host(error)
      }
      if metadata.is_directory() {
        raise SourceIsDirectory(path)
      }
      raise Host(error)
    }
  }
}

///|
/// Read one source through the bounded production host capability.
pub async fn[T : @host.HostFs] load(
  host : T,
  path : @path.PathValue,
  source_id : @source.SourceId,
  environment~ : ArrayView[(String, String)] = [],
) -> LoadedSource raise LoaderError {
  let bytes = read_justfile(host, path)
  let source = source_from_file_bytes(bytes, source_id, path)
  let ast = parse_loaded_source(source, environment~)
  let canonical_path = @host.HostFs::canonicalize(host, path) catch {
    error => raise Host(error)
  }
  {
    path,
    canonical_path,
    source,
    ast,
    parent: None,
    import_span: None,
    relation: RootSource,
    module_path: @modulepath.ModulePath::root(),
    module_directory: source_directory(path),
  }
}

///|
/// Reuse bytes during one async graph load while preserving the bounded host
/// read and Markdown tangle semantics.
async fn[T : @host.HostFs] load_cached(
  host : T,
  path : @path.PathValue,
  canonical : @path.PathValue,
  source_id : @source.SourceId,
  cache : Map[String, Bytes],
  environment : ArrayView[(String, String)],
) -> LoadedSource raise LoaderError {
  if is_markdown_path(path) {
    return load(host, path, source_id, environment~)
  }
  let key = canonical.as_string()
  match cache.get(key) {
    Some(bytes) => {
      let source = source_from_file_bytes(bytes, source_id, path)
      let ast = parse_loaded_source(source, environment~)
      {
        path,
        canonical_path: canonical,
        source,
        ast,
        parent: None,
        import_span: None,
        relation: RootSource,
        module_path: @modulepath.ModulePath::root(),
        module_directory: source_directory(path),
      }
    }
    None => {
      let bytes = read_justfile(host, path)
      let source = source_from_file_bytes(bytes, source_id, path)
      let ast = parse_loaded_source(source, environment~)
      let loaded = {
        path,
        canonical_path: canonical,
        source,
        ast,
        parent: None,
        import_span: None,
        relation: RootSource,
        module_path: @modulepath.ModulePath::root(),
        module_directory: source_directory(path),
      }
      cache[key] = loaded.source().bytes().to_owned()
      loaded
    }
  }
}

///|
async fn[T : @host.HostFs] build_graph(
  host : T,
  root_source : LoadedSource,
  source_id : @source.SourceId,
  limits : GraphLimits,
  platform : @semantic.TargetPlatform,
  environment : ArrayView[(String, String)],
) -> LoadedGraph raise LoaderError {
  let root = root_source.path()
  let files : Array[LoadedSource] = []
  let source_cache : Map[String, Bytes] = Map([])
  let canonical_cache : Map[String, @path.PathValue] = Map([])
  let directory_cache : Map[@path.PathValue, Set[String]] = Map([])
  let active : Set[GraphNodeKey] = Set([])
  let active_paths : Set[@path.PathValue] = Set([])
  let visited : Map[GraphNodeKey, Int32] = Map([])
  let imports : Map[Int32, Array[Int32]] = Map([])
  let active_stack : Array[@path.PathValue] = []
  async fn visit(
    path : @path.PathValue,
    next_id : @source.SourceId,
    parent : @path.PathValue?,
    import_span : @source.Span?,
    relation : SourceRelation,
    module_path : @modulepath.ModulePath,
    module_directory : @path.PathValue,
  ) -> Int32 raise LoaderError {
    let canonical = if parent is None {
      root_source.canonical_path()
    } else {
      let key = path.as_string()
      match canonical_cache.get(key) {
        Some(value) => value
        None => {
          let value = @host.HostFs::canonicalize(host, path) catch {
            error => raise Host(error)
          }
          canonical_cache[key] = value
          value
        }
      }
    }
    let key = { canonical_path: canonical, module_path, }
    if active.contains(key) || active_paths.contains(canonical) {
      raise ImportCycle(path~, chain=active_stack.copy(), span=import_span)
    }
    if visited.get(key) is Some(index) {
      return index
    }
    if files.length() >= limits.max_files {
      raise Host(InvalidInput("import graph file limit exceeded"))
    }
    active.insert(key)
    active_paths.insert(canonical)
    active_stack.push(path)
    let loaded = if parent is None {
      root_source.with_context(
        parent, import_span, relation, module_path, module_directory,
      )
    } else {
      let parent_directory = source_directory(parent.unwrap())
      let parent_key = parent_directory.as_string()
      let canonical_parent_directory = match canonical_cache.get(parent_key) {
        Some(value) => value
        None => {
          let value = @host.HostFs::canonicalize(host, parent_directory) catch {
            error => raise Host(error)
          }
          canonical_cache[parent_key] = value
          value
        }
      }
      let source_path = if path_is_within(canonical_parent_directory, canonical) {
        path
      } else {
        canonical
      }
      load_cached(
        host, source_path, canonical, next_id, source_cache, environment,
      ).with_context(
        parent, import_span, relation, module_path, module_directory,
      )
    }
    let index = files.length()
    files.push(loaded)
    let children = []
    let mut pending_attributes : Array[@syntax.Attribute] = []
    for item in loaded.ast().items() {
      match item {
        Attribute(value) => {
          pending_attributes.push(value)
          continue
        }
        Import(value) => {
          let enabled = @semantic.platform_attributes_match(
            pending_attributes, platform,
          )
          pending_attributes = []
          if !enabled {
            continue
          }
          let child = import_path(path, value.path(), environment~)
          let exists = @host.HostFs::file_exists(host, child) catch {
            error => raise Host(error)
          }
          if exists || !value.optional() {
            if !exists {
              raise ImportFileMissing(
                span=value.path().span(),
                source=loaded.source(),
              )
            }
            let target = visit(
              child,
              @source.SourceId::new(source_id.value() + files.length()),
              Some(path),
              Some(value.span()),
              ImportedSource,
              module_path,
              module_directory,
            )
            children.push(target)
          }
        }
        Module(value) => {
          pending_attributes = []
          if !@semantic.platform_attributes_match(value.attributes(), platform) {
            continue
          }
          match
            resolve_module_file(
              host,
              path,
              value,
              environment~,
              directory_cache~,
              source=loaded.source(),
            ) {
            None => ()
            Some(child) =>
              visit(
                child,
                @source.SourceId::new(source_id.value() + files.length()),
                Some(path),
                Some(value.span()),
                ModuleSource,
                module_path.child(value.name()) catch {
                  _ => raise Host(InvalidInput("invalid module name"))
                },
                source_directory(child),
              )
              |> ignore
          }
        }
        _ => pending_attributes = []
      }
    }
    active.remove(key)
    active_paths.remove(canonical)
    active_stack.pop() |> ignore
    visited[key] = index
    if !children.is_empty() {
      imports[index] = children
    }
    index
  }
  visit(
    root,
    source_id,
    None,
    None,
    RootSource,
    @modulepath.ModulePath::root(),
    source_directory(root),
  )
  |> ignore
  { files, imports, }
}

///|
fn async_graph_expansion_required(source : LoadedSource) -> Bool {
  for item in source.ast().items() {
    match item {
      Import(_) | Module(_) => return true
      _ => ()
    }
  }
  false
}

///|
/// Recursively load a filesystem graph without reading any source past the
/// lexer byte limit plus one.
pub async fn[T : @host.HostFs] load_graph(
  host : T,
  root : @path.PathValue,
  source_id : @source.SourceId,
  limits~ : GraphLimits = GraphLimits::default(),
  platform~ : @semantic.TargetPlatform = @semantic.TargetPlatform::new(
    Other("unknown"),
    false,
  ),
  environment~ : ArrayView[(String, String)] = [],
) -> LoadedGraph raise LoaderError {
  let root_source = load(host, root, source_id, environment~)
  if limits.max_files > 0 && !async_graph_expansion_required(root_source) {
    return { files: [root_source], imports: Map([]), }
  }
  build_graph(host, root_source, source_id, limits, platform, environment)
}

///|
pub async fn[T : @host.HostFs] load_stdin_graph(
  host : T,
  bytes : Bytes,
  source_id : @source.SourceId,
  base : @path.PathValue,
  limits~ : GraphLimits = GraphLimits::default(),
  platform~ : @semantic.TargetPlatform = @semantic.TargetPlatform::new(
    Other("unknown"),
    false,
  ),
  environment~ : ArrayView[(String, String)] = [],
) -> LoadedGraph raise LoaderError {
  let loaded = load_stdin(bytes, source_id, environment~)
  let name = @path.PathValue::new("<stdin>", base.flavor()) catch {
    _ => raise Host(InvalidInput("invalid stdin graph path"))
  }
  let path = base.join(name) catch {
    _ => raise Host(InvalidInput("stdin graph path flavor mismatch"))
  }
  let root = {
    path,
    canonical_path: path,
    source: loaded.source(),
    ast: loaded.ast(),
    parent: None,
    import_span: None,
    relation: RootSource,
    module_path: @modulepath.ModulePath::root(),
    module_directory: base,
  }
  build_graph(host, root, source_id, limits, platform, environment)
}
