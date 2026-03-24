# CoPaw Portable Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a Windows-first portable edition of CoPaw that runs from removable storage, bundles its own Python runtime, launches a local browser UI, and defaults to cloud API usage.

**Architecture:** Package CoPaw as a self-contained runtime directory with a bundled Python interpreter, preinstalled dependencies, portable config/data/log directories, and a launcher that starts the service and opens a browser on localhost. Keep the first release Windows-only, then mirror the packaging flow for macOS with platform-specific runtime and launcher changes.

**Tech Stack:** Python 3.10+, portable Python runtime, batch/shell launchers, browser-based local UI, zip packaging, optional PowerShell for smoke tests.

**Repository-specific adjustments (confirmed after repo review):**
- CoPaw's default web port is `8088`, so all launcher and smoke-test examples should use `http://127.0.0.1:8088/`.
- Source builds require a console frontend build first: `console/dist` must be produced and staged into the packaged `copaw/console` directory.
- Portable mode should rely on `COPAW_WORKING_DIR` and `COPAW_SECRET_DIR` so writable state stays inside the removable drive layout.

---

### Task 1: Define the portable directory contract

**Files:**
- Create: `portable/README.txt`
- Create: `portable/config/.env.template`
- Create: `portable/data/.gitkeep`
- Create: `portable/logs/.gitkeep`
- Create: `portable/launch/.gitkeep`

**Step 1: Write the target tree**

Document this structure in `portable/README.txt`:

```text
copaw-portable/
  runtime/
  app/
  config/
  data/
  logs/
  launch/
  start.bat
```

**Step 2: Define writable paths**

State that only these directories may change at runtime:

- `config/`
- `data/`
- `logs/`

**Step 3: Define first-run behavior**

Document:

- if `config/.env` is missing, copy `config/.env.template`
- never install dependencies at first run
- never write user data to `%USERPROFILE%`

**Step 4: Review**

Check that the tree supports removable-drive use and no absolute paths.

**Step 5: Commit**

```bash
git add portable
git commit -m "docs: define copaw portable directory contract"
```

### Task 2: Freeze the Windows runtime

**Files:**
- Create: `portable/runtime/README.txt`
- Create: `scripts/build_windows_runtime.ps1`

**Step 1: Define runtime source**

Document that Windows v1 uses:

- embedded or portable Python 3.10+
- preinstalled CoPaw dependencies
- no host Python requirement

**Step 2: Write the build script skeleton**

`scripts/build_windows_runtime.ps1` should:

- clear previous staging dir
- copy Python runtime into `portable/runtime/`
- verify `python.exe` exists
- print version

**Step 3: Add smoke command**

The script must run:

```powershell
portable\runtime\python.exe --version
```

Expected: Python 3.10+ prints successfully.

**Step 4: Fail fast**

Exit with non-zero code if runtime copy or version check fails.

**Step 5: Commit**

```bash
git add scripts/build_windows_runtime.ps1 portable/runtime/README.txt
git commit -m "build: add windows runtime staging script"
```

### Task 3: Freeze the application and dependencies

**Files:**
- Create: `scripts/build_windows_app.ps1`
- Create: `portable/app/README.txt`
- Create: `requirements-lock.txt`

**Step 1: Lock dependency versions**

Create `requirements-lock.txt` with exact versions used for the portable build.

**Step 2: Stage application code**

`scripts/build_windows_app.ps1` should:

- copy CoPaw source into `portable/app/`
- install dependencies into the bundled runtime or a vendored site-packages path
- avoid any dependency resolution during runtime

**Step 3: Add verification**

Run:

```powershell
portable\runtime\python.exe -c "import copaw; print('ok')"
```

Expected: prints `ok`.

**Step 4: Document app boundary**

`portable/app/README.txt` should state:

- source is frozen at build time
- upgrades happen only in rebuilds

**Step 5: Commit**

```bash
git add scripts/build_windows_app.ps1 portable/app/README.txt requirements-lock.txt
git commit -m "build: stage portable app and locked dependencies"
```

### Task 4: Build the Windows launcher

**Files:**
- Create: `portable/start.bat`
- Create: `portable/launch/start_copaw.py`
- Create: `portable/launch/open_browser.ps1`

**Step 1: Implement environment setup**

`portable/start.bat` must:

- resolve its own directory with relative paths only
- set `PORTABLE_ROOT`
- set `COPAW_CONFIG_DIR`, `COPAW_DATA_DIR`, `COPAW_LOG_DIR`
- prepend `portable/runtime/` to process-local `PATH`

**Step 2: Implement first-run bootstrap**

If `portable/config/.env` is missing:

- copy from `portable/config/.env.template`

**Step 3: Launch CoPaw**

Run:

```bat
runtime\python.exe launch\start_copaw.py
```

`start_copaw.py` should:

- start CoPaw with the intended localhost port
- write stdout/stderr to `logs/`

**Step 4: Open the browser**

After port becomes reachable, open:

```text
http://127.0.0.1:7860
```

**Step 5: Commit**

```bash
git add portable/start.bat portable/launch/start_copaw.py portable/launch/open_browser.ps1
git commit -m "feat: add windows portable launcher"
```

### Task 5: Define portable configuration behavior

**Files:**
- Modify: `portable/config/.env.template`
- Create: `portable/config/README.txt`

**Step 1: Keep cloud-first defaults**

Template should include:

- API base URL
- model name
- API key placeholder
- default localhost port

**Step 2: Keep secrets user-editable**

Do not bake production API keys into the package.

**Step 3: Document support policy**

`portable/config/README.txt` should state:

- cloud API is the only supported default for v1
- local large-model mode is out of scope for v1

**Step 4: Add validation checklist**

At startup, validate:

- API key exists
- port is free
- config file is readable

**Step 5: Commit**

```bash
git add portable/config/.env.template portable/config/README.txt
git commit -m "docs: define portable configuration behavior"
```

### Task 6: Package the Windows release

**Files:**
- Create: `scripts/package_windows_portable.ps1`
- Create: `dist/.gitkeep`

**Step 1: Assemble the release**

The script should:

- remove previous `dist/`
- copy `portable/` to a clean staging directory
- verify required files exist

**Step 2: Name the artifact**

Produce:

```text
dist/copaw-portable-win-x64.zip
```

**Step 3: Validate artifact contents**

Check that the zip contains:

- `runtime/`
- `app/`
- `config/.env.template`
- `start.bat`

**Step 4: Record build metadata**

Print:

- build date
- Python version
- artifact path

**Step 5: Commit**

```bash
git add scripts/package_windows_portable.ps1 dist/.gitkeep
git commit -m "build: package windows portable release"
```

### Task 7: Smoke test on a clean Windows machine

**Files:**
- Create: `docs/portable-windows-smoke-test.md`

**Step 1: Test with no host Python**

On a clean Windows x64 machine:

- unzip package to U drive or removable media
- double-click `start.bat`

Expected:

- `.env` gets created from template
- CoPaw starts
- browser opens automatically

**Step 2: Test removable-drive assumptions**

Repeat after changing drive letter.

Expected:

- still launches
- no absolute path breakage

**Step 3: Test writable state**

Verify runtime writes only to:

- `config/`
- `data/`
- `logs/`

**Step 4: Capture failures**

Document:

- missing DLLs
- blocked execution
- antivirus false positives

**Step 5: Commit**

```bash
git add docs/portable-windows-smoke-test.md
git commit -m "test: add windows portable smoke test checklist"
```

### Task 8: Prepare macOS follow-up, but do not build it yet

**Files:**
- Create: `docs/portable-macos-followup.md`

**Step 1: List platform deltas**

Document required differences for macOS:

- Python runtime packaging
- `.command` launcher
- executable permissions
- Gatekeeper behavior
- Intel vs Apple Silicon split

**Step 2: Define non-goals for v1**

State explicitly:

- no universal binary in v1
- no signed app bundle in v1
- no local model packaging in v1

**Step 3: Define release strategy**

Plan separate artifacts:

- `copaw-portable-macos-intel.zip`
- `copaw-portable-macos-arm64.zip`

**Step 4: Gate macOS work on Windows validation**

Do not start macOS packaging until Task 7 is stable.

**Step 5: Commit**

```bash
git add docs/portable-macos-followup.md
git commit -m "docs: outline macos portable follow-up"
```

### Task 9: Final acceptance checklist

**Files:**
- Create: `docs/portable-release-checklist.md`

**Step 1: Functional checks**

Must pass:

- launches from removable storage
- no host Python dependency
- browser opens successfully
- cloud API flow works

**Step 2: Packaging checks**

Must pass:

- artifact unzips cleanly
- relative paths only
- runtime starts offline up to API call boundary

**Step 3: Operational checks**

Must pass:

- logs written locally
- config editable by user
- rebuild process reproducible

**Step 4: Support checks**

Must state clearly:

- supported OS
- unsupported scenarios
- known limitations

**Step 5: Commit**

```bash
git add docs/portable-release-checklist.md
git commit -m "docs: add portable release acceptance checklist"
```
