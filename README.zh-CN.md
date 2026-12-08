# AntiAgentWorkerCrash · 简体中文

[English](README.md) · [Tiếng Việt](README.vi.md) · [Français](README.fr.md) · [Русский](README.ru.md) · [操作指南](https://dankezo.github.io/antiagentworkercrash/)

## 快速开始：复制一行

> [!TIP]
> **复制命令 → 粘贴到 Windows PowerShell → 按 Enter。** 无需 Git 或管理员权限。命令仅显示当前 Edge 配置的排查步骤，不更改设置。

```powershell
& { $p = Join-Path ([IO.Path]::GetTempPath()) ('aawc-'+[guid]::NewGuid().ToString('N')+'.ps1'); try { Invoke-WebRequest 'https://raw.githubusercontent.com/dankezo/antiagentworkercrash/29864367fdbc1efc204f1835e3237dc5cebc6267/antiagent.ps1' -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -OutFile $p -ErrorAction Stop; if ((Get-FileHash -LiteralPath $p -Algorithm SHA256 -ErrorAction Stop).Hash -ne 'E295C2E1258DBEA66EC09E5AFFD1F5641D697205D55D56B1561ED7F5F5E21CC3') { throw 'Download checksum mismatch; nothing was run.' }; & $p -Action CurrentProfile -Browser Edge } finally { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p } } }
```

如需 Chrome、Firefox、Brave 或单次启动、安装和撤销，请使用[命令选择页](https://dankezo.github.io/antiagentworkercrash/?lang=zh-CN#run)。

这是 Windows 上的崩溃排查工具，不是浏览器补丁。以下方式均可保留现有浏览器个人资料。

1. **在已打开的窗口中：** 运行 `CurrentProfile` 查看设置页和扩展页地址。如果怀疑某个普通扩展，暂时只停用那个扩展，重试后再恢复。请勿停用安全扩展或由组织管理的扩展。启动参数无法应用到已经运行的进程。
2. **用原有资料启动一次：** 先打开 `edge://version`、`chrome://version` 或 `brave://version`，查看 **Profile Path** 的最后一段。保存工作，通过浏览器菜单正常退出，再用该目录名运行 `Session`。关闭 GPU 的启动参数仅在这次运行中有效，日后需要时可再运行。Firefox 不支持此命令。
3. **保留到以后：** 记下浏览器图形加速设置的原状态，将其关闭并正常重启一次。以后无需再运行脚本。Firefox 需在“性能”中先取消“使用推荐的性能设置”。该方法只适用于排查 GPU 相关问题；Chromium 的设置可能影响多个资料。恢复时改回原状态，再重启。请勿覆盖组织管理的设置。

```powershell
powershell -NoProfile -File .\antiagent.ps1 -Action CurrentProfile -Browser Edge
powershell -NoProfile -File .\antiagent.ps1 -Action Session -Browser Edge -ProfileDirectory "Profile 2"
```

若想测试隔离资料，参见 [安装、启动和还原](README.md#optional-isolated-profile--install--launch--revert)。`Revert` 只移除工具创建的快捷方式。脚本不修改注册表，也不关闭密码泄露警告。
