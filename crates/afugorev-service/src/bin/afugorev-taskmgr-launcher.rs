#![windows_subsystem = "windows"]
fn main() {
    if let Some(code) = afugorev_service::admin::launcher_mode() {
        std::process::exit(code);
    }
    std::process::exit(afugorev_service::taskmgr::launcher_main());
}
