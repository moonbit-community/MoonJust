///|
pub extend ProcessAdapter with @cli/just/internal/host.HostAsyncOutput::{
  write_output,
}

///|
pub extend ProcessAdapter with @cli/just/internal/host.HostProcess::{
  run_process,
}
