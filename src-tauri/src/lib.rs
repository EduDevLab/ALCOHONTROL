use std::net::{SocketAddr, TcpStream};
use std::path::PathBuf;
use std::process::{Child, Command, Stdio};
use std::sync::Mutex;
use std::time::{Duration, Instant};
use tauri::{Manager, RunEvent};

#[cfg(target_os = "windows")]
use std::os::windows::process::CommandExt;

const API_PORT: u16 = 3001;

#[cfg(target_os = "windows")]
const CREATE_NO_WINDOW: u32 = 0x08000000;

struct BackendState(Mutex<Option<Child>>);

fn is_backend_listening() -> bool {
    let addr = SocketAddr::from(([127, 0, 0, 1], API_PORT));
    TcpStream::connect_timeout(&addr, Duration::from_millis(200)).is_ok()
}

fn has_backend_script(dir: &PathBuf) -> bool {
    dir.join("backend").join("server.ts").is_file()
}

fn find_project_root() -> Option<PathBuf> {
    if let Ok(exe_path) = std::env::current_exe() {
        let mut cur = exe_path.parent().map(|p| p.to_path_buf());
        for _ in 0..7 {
            if let Some(ref dir) = cur {
                if has_backend_script(dir) {
                    return Some(dir.clone());
                }
                cur = dir.parent().map(|p| p.to_path_buf());
            } else {
                break;
            }
        }
    }

    if let Ok(cwd) = std::env::current_dir() {
        if has_backend_script(&cwd) {
            return Some(cwd);
        }
    }

    let manifest_parent = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .map(|p| p.to_path_buf());
    if let Some(dir) = manifest_parent {
        if has_backend_script(&dir) {
            return Some(dir);
        }
    }

    None
}

fn start_backend_if_needed() -> Option<Child> {
    if is_backend_listening() {
        return None;
    }

    let root = find_project_root()?;

    let mut cmd = Command::new("node");
    cmd.arg("backend/server.ts")
        .current_dir(&root)
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null());

    #[cfg(target_os = "windows")]
    cmd.creation_flags(CREATE_NO_WINDOW);

    let child = cmd.spawn().ok()?;

    // Esperar brevemente a que Express escuche en el puerto 3001 antes de mostrar la ventana
    let deadline = Instant::now() + Duration::from_secs(5);
    while Instant::now() < deadline {
        if is_backend_listening() {
            break;
        }
        std::thread::sleep(Duration::from_millis(120));
    }

    Some(child)
}

fn stop_backend(state: &BackendState) {
    if let Ok(mut guard) = state.0.lock() {
        if let Some(mut child) = guard.take() {
            let _ = child.kill();
            let _ = child.wait();
        }
    }
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    let app = tauri::Builder::default()
        .manage(BackendState(Mutex::new(None)))
        .setup(|app| {
            let child = start_backend_if_needed();
            if let Some(proc) = child {
                let state = app.state::<BackendState>();
                if let Ok(mut guard) = state.0.lock() {
                    *guard = Some(proc);
                };
            }

            if let Some(window) = app.get_webview_window("main") {
                let _ = window.show();
            }

            Ok(())
        })
        .build(tauri::generate_context!())
        .expect("error al construir la aplicación Tauri de Alcohontrol");

    app.run(|app_handle, event| {
        if matches!(event, RunEvent::Exit | RunEvent::ExitRequested { .. }) {
            let state = app_handle.state::<BackendState>();
            stop_backend(&state);
        }
    });
}
