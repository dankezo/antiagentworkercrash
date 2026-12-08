# AntiAgentWorkerCrash

**Troubleshoot AI-agent browser crashes on Windows, with your existing profile or an isolated one.**

English · [Tiếng Việt](README.vi.md) · [简体中文](README.zh-CN.md) · [Français](README.fr.md) · [Русский](README.ru.md)

[Quickstart & copy buttons](https://dankezo.github.io/antiagentworkercrash/)

Use the current browser profile for a quick check, or use a dedicated profile for comparison. The script does not write browser policies. This is a troubleshooting tool, **not** a browser patch, a security sandbox, or a guarantee that a crash will stop.

## Quick start: copy one line

> [!TIP]
> **Copy this → paste into Windows PowerShell → press Enter.** No Git or admin rights needed. The command prints first checks for your existing Microsoft Edge profile; it does not change it.

```powershell
& { $p = Join-Path ([IO.Path]::GetTempPath()) ('aawc-'+[guid]::NewGuid().ToString('N')+'.ps1'); try { Invoke-WebRequest 'https://raw.githubusercontent.com/dankezo/antiagentworkercrash/29864367fdbc1efc204f1835e3237dc5cebc6267/antiagent.ps1' -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -OutFile $p -ErrorAction Stop; if ((Get-FileHash -LiteralPath $p -Algorithm SHA256 -ErrorAction Stop).Hash -ne 'E295C2E1258DBEA66EC09E5AFFD1F5641D697205D55D56B1561ED7F5F5E21CC3') { throw 'Download checksum mismatch; nothing was run.' }; & $p -Action CurrentProfile -Browser Edge } finally { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p } } }
```

For Chrome, Firefox, Brave, or the optional one-session/install/revert commands, use the [command picker](https://dankezo.github.io/antiagentworkercrash/#run). The line downloads a pinned script, checks SHA-256 and deletes its temporary file. It does not bypass PowerShell policy.

## Keep your existing profile

- **While it’s open:** start with the command above. If a non-security extension looks responsible, temporarily turn off only that extension and restore it after testing. No live patch or restart is attempted.
- **One launch, same profile:** use the **One launch** command on the [guide](https://dankezo.github.io/antiagentworkercrash/#current). Save your work and exit Edge, Chrome or Brave normally first. When prompted, enter the last folder in **Profile Path** on the browser’s version page, e.g. Default or Profile 2. Firefox does not support this command.
- **Keep a setting across restarts:** use the browser’s own graphics acceleration setting. Note its original state, turn it off, then relaunch once. Restore the original value and relaunch to revert. This helps diagnose graphics-related crashes, not all crashes. Do not override a managed setting.

[Edge reference](https://learn.microsoft.com/en-us/troubleshoot/microsoft-edge/performance/edge-crashes-fails-to-launch) · [Chrome reference](https://support.google.com/chrome/answer/142063) · [Firefox reference](https://support.mozilla.org/en-US/kb/performance-settings).

## Optional isolated profile · Install · Launch · Revert

Prerequisites: Windows, built-in Windows PowerShell 5.1 or PowerShell 7, and a browser installed in its standard vendor location. Use a normal, non-admin session. Git is needed only for the clone step; GitHub's **Code → Download ZIP** also works. Read the script before running it.

```powershell
git clone https://github.com/dankezo/antiagentworkercrash.git
Set-Location antiagentworkercrash
```

| Do this | Paste in PowerShell |
|:--|:--|
| Install a local shortcut | `powershell -NoProfile -File .\antiagent.ps1 -Action Install -Browser Edge` |
| Open the isolated window | `powershell -NoProfile -File .\antiagent.ps1 -Action Launch -Browser Edge` |
| Revert the shortcut | `powershell -NoProfile -File .\antiagent.ps1 -Action Revert -Browser Edge` |

The shortcut is stored in `%LOCALAPPDATA%\AntiAgentWorkerCrash-v1\launchers`. Open it from Explorer or use **Launch** directly; no install is needed for Launch. Windows still needs to keep the new profile on disk. Revert does not remove that profile or close any window. If you copied a shortcut elsewhere, remove that copy yourself. If your execution policy blocks the script, follow your organization policy; the tool does not bypass it.

## Variants

```powershell
# Read-only: find a standard installation and print its version and launcher path
powershell -NoProfile -File .\antiagent.ps1 -Action Doctor -Browser Chrome

# Preview the exact installation target without writing anything
powershell -NoProfile -File .\antiagent.ps1 -Action Install -Browser Firefox -WhatIf

# Try a separate graphics test profile, with no shortcut installation
powershell -NoProfile -File .\antiagent.ps1 -Action Launch -Browser Brave -SoftwareRendering
```

| Browser | How it is isolated | Validation |
|:--|:--|:--|
| Edge | Dedicated Chromium user-data directory | Windows shortcut fixture; real headless startup on Edge 158 |
| Chrome | Dedicated Chromium user-data directory | Windows shortcut fixture; real headless startup on Chrome 158 |
| Firefox | Dedicated Firefox profile, with `-no-remote` | Windows shortcut fixture; real browser startup not yet tested |
| Brave | Dedicated Chromium user-data directory | Windows shortcut fixture; real browser startup not yet tested |
| Safari | No Windows launcher | [Apple's macOS troubleshooting guide](https://support.apple.com/en-us/102564) |

Use `-Browser Edge`, `Chrome`, `Firefox` or `Brave` for the isolated actions. For a graphics A/B test on Edge, Chrome or Brave only, add `-SoftwareRendering` to Install or Launch. It tries the Chromium `--disable-gpu` switch in a **separate** profile; effects vary by build. Revert the old shortcut before installing a different variant. There is no equivalent flag for Firefox here; use the [official Troubleshoot Mode guide](https://support.mozilla.org/en-US/kb/diagnose-firefox-issues-using-troubleshoot-mode) if you need a separate diagnostic.

## What changed from the original Edge ZIP

The original notes recorded an Edge 158 access violation (`0xC0000005`) around password UI. That is an unverified report, not a diagnosed browser vulnerability. This project does not reproduce that crash or claim to fix it. The original ZIP's password-policy edits, broad shortcut rewrites, forced restart, and unbounded watchdog are intentionally not included. Use the browser vendor's update channel for known browser fixes.

- No changes to policies, password protections, sandbox, extensions or the default browser.
- No admin elevation, background service, remote debugging port, or network downloads by the script.
- No import or automatic sign-in to the main profile. Signing into the isolated window can still sync data if you enable it. An isolated profile does not sandbox an agent from the OS or prove that an external tool is using the right window.
- Revert affects only the matching launcher in this app's directory. It does **not** reset registry settings or shortcuts modified by the older ZIP. Restore those from known backups or ask the administrator who owns the policy; do not delete values to guess their previous state.

## Tests & reporting

```powershell
powershell -NoProfile -File .\tests\test.ps1
```

The Windows suite uses temporary paths and an inert shortcut target to test install, idempotence, dry runs, scope checks and revert. It also checks the one-session guard and exact launch arguments with fixtures, but does not run a crashing workload on an existing profile. If the problem persists, update the browser, compare the default and isolated sessions under the same normal workload, and note the browser version and symptom. Do not include dumps, cookies, tokens, profiles or credentials in a public issue.

[Security reporting](SECURITY.md) · [MIT license](LICENSE)

**VI:** Bản này tạo hồ sơ trình duyệt riêng trên Windows. Dùng **Install** để tạo lối tắt, **Launch** để mở, **Revert** để chỉ gỡ lối tắt. Không tắt bảo vệ mật khẩu, không sửa hồ sơ đang dùng.
