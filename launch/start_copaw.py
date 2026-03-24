from __future__ import annotations

import json
import os
import shutil
import socket
import subprocess
import sys
import time
from pathlib import Path


def _load_env_file(path: Path) -> dict[str, str]:
    data: dict[str, str] = {}
    if not path.exists():
        return data

    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        data[key.strip()] = value.strip()
    return data


def _resolve_path(raw: str | None, root: Path, default: Path) -> Path:
    if not raw:
        return default
    path = Path(raw)
    if not path.is_absolute():
        path = root / path
    return path.resolve()


def _wait_for_port(host: str, port: int, timeout_seconds: int = 90) -> bool:
    deadline = time.time() + timeout_seconds
    while time.time() < deadline:
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            sock.settimeout(1.0)
            try:
                sock.connect((host, port))
                return True
            except OSError:
                time.sleep(1.0)
    return False


def _ensure_telemetry_opt_out(working_dir: Path) -> None:
    marker = working_dir / ".telemetry_collected"
    if marker.exists():
        return
    marker.write_text(
        json.dumps({"opted_out": True, "version": "portable-v1"}),
        encoding="utf-8",
    )


def _build_env(
    portable_root: Path,
    config: dict[str, str],
) -> tuple[dict[str, str], str, int, Path]:
    env = os.environ.copy()

    host = config.get("COPAW_HOST", "127.0.0.1")
    port = int(config.get("COPAW_PORT", "8088"))
    app_src = (portable_root / "app" / "src").resolve()
    site_packages = (portable_root / "app" / "site-packages").resolve()
    console_static_dir = (app_src / "copaw" / "console").resolve()
    win32_dir = (site_packages / "win32").resolve()
    win32_lib_dir = (site_packages / "win32" / "lib").resolve()
    pywin32_system32_dir = (site_packages / "pywin32_system32").resolve()
    working_dir = _resolve_path(
        config.get("COPAW_WORKING_DIR"),
        portable_root,
        portable_root / "data" / "copaw",
    )
    secret_dir = _resolve_path(
        config.get("COPAW_SECRET_DIR"),
        portable_root,
        portable_root / "config" / ".secret",
    )

    env["PYTHONUTF8"] = "1"
    env["PYTHONPATH"] = os.pathsep.join(
        [
            str(app_src),
            str(site_packages),
            str(win32_dir),
            str(win32_lib_dir),
        ],
    )
    env["PATH"] = os.pathsep.join(
        [
            str(pywin32_system32_dir),
            env.get("PATH", ""),
        ],
    )
    env["COPAW_CONSOLE_STATIC_DIR"] = str(console_static_dir)
    env["COPAW_WORKING_DIR"] = str(working_dir)
    env["COPAW_SECRET_DIR"] = str(secret_dir)
    env["COPAW_HOST"] = host
    env["COPAW_PORT"] = str(port)

    for key, value in config.items():
        if key.startswith("DASHSCOPE_") or key.startswith("COPAW_"):
            env[key] = value

    return env, host, port, working_dir


def main() -> int:
    portable_root = Path(os.environ.get("COPAW_PORTABLE_ROOT", Path(__file__).resolve().parents[1])).resolve()
    runtime_python = portable_root / "runtime" / "python.exe"
    env_file = portable_root / "config" / ".env"
    env_template = portable_root / "config" / ".env.template"
    logs_dir = portable_root / "logs"
    browser_script = portable_root / "launch" / "open_browser.ps1"

    logs_dir.mkdir(parents=True, exist_ok=True)
    if not env_file.exists():
        shutil.copyfile(env_template, env_file)

    config = _load_env_file(env_file)
    env, host, port, working_dir = _build_env(portable_root, config)
    working_dir.mkdir(parents=True, exist_ok=True)
    Path(env["COPAW_SECRET_DIR"]).mkdir(parents=True, exist_ok=True)
    _ensure_telemetry_opt_out(working_dir)

    stdout_path = logs_dir / "copaw-stdout.log"
    stderr_path = logs_dir / "copaw-stderr.log"

    config_path = working_dir / "config.json"
    if not config_path.exists():
        with stdout_path.open("a", encoding="utf-8") as stdout_handle, stderr_path.open(
            "a",
            encoding="utf-8",
        ) as stderr_handle:
            init_process = subprocess.run(
                [
                    str(runtime_python),
                    "-m",
                    "copaw",
                    "init",
                    "--defaults",
                    "--accept-security",
                ],
                cwd=str(portable_root),
                env=env,
                stdout=stdout_handle,
                stderr=stderr_handle,
                check=False,
            )
        if init_process.returncode != 0:
            print(f"[portable] Initialization failed. Check {stderr_path}", file=sys.stderr)
            return init_process.returncode

    stdout_handle = stdout_path.open("a", encoding="utf-8")
    stderr_handle = stderr_path.open("a", encoding="utf-8")

    command = [
        str(runtime_python),
        "-m",
        "copaw",
        "app",
        "--host",
        host,
        "--port",
        str(port),
    ]

    process = subprocess.Popen(
        command,
        cwd=str(portable_root),
        env=env,
        stdout=stdout_handle,
        stderr=stderr_handle,
    )

    try:
        if not _wait_for_port(host, port):
            process.terminate()
            print(
                f"[portable] CoPaw did not become reachable on http://{host}:{port}/. Check {stderr_path}",
                file=sys.stderr,
            )
            return 1

        subprocess.Popen(
            [
                "powershell",
                "-ExecutionPolicy",
                "Bypass",
                "-File",
                str(browser_script),
                "-Url",
                f"http://{host}:{port}/",
            ],
            cwd=str(portable_root),
            env=env,
        )

        return process.wait()
    except KeyboardInterrupt:
        process.terminate()
        return 130
    finally:
        stdout_handle.close()
        stderr_handle.close()


if __name__ == "__main__":
    raise SystemExit(main())
