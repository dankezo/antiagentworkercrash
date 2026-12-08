# AntiAgentWorkerCrash · Русский

[English](README.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh-CN.md) · [Français](README.fr.md) · [Интерактивная инструкция](https://dankezo.github.io/antiagentworkercrash/)

## Быстрый старт: одна команда

> [!TIP]
> **Скопируйте команду → вставьте в Windows PowerShell → нажмите Enter.** Не нужны ни Git, ни права администратора. Команда показывает шаги проверки для текущего профиля Edge и не меняет настройки.

```powershell
& { $p = Join-Path ([IO.Path]::GetTempPath()) ('aawc-'+[guid]::NewGuid().ToString('N')+'.ps1'); try { Invoke-WebRequest 'https://raw.githubusercontent.com/dankezo/antiagentworkercrash/29864367fdbc1efc204f1835e3237dc5cebc6267/antiagent.ps1' -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -OutFile $p -ErrorAction Stop; if ((Get-FileHash -LiteralPath $p -Algorithm SHA256 -ErrorAction Stop).Hash -ne 'E295C2E1258DBEA66EC09E5AFFD1F5641D697205D55D56B1561ED7F5F5E21CC3') { throw 'Download checksum mismatch; nothing was run.' }; & $p -Action CurrentProfile -Browser Edge } finally { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p } } }
```

Для других браузеров, разового запуска, установки или отмены используйте [выбор команд](https://dankezo.github.io/antiagentworkercrash/?lang=ru#run).

Средство диагностики для Windows, а не исправление браузера. Эти способы сохраняют действующий профиль.

1. **В открытом окне:** `CurrentProfile` показывает адреса страниц настроек и расширений. Если сбой может вызывать обычное расширение, временно отключите только его, проверьте результат и включите обратно. Не отключайте защитные или управляемые организацией расширения. Параметры запуска не применяются к уже работающему процессу.
2. **На один запуск:** найдите последний компонент **Profile Path** на странице `edge://version`, `chrome://version` или `brave://version`. Сохраните работу, штатно завершите работу браузера и запустите `Session` с точным именем папки. Отключение GPU действует только до закрытия браузера. Повторяйте команду при необходимости. Для Firefox команда `Session` недоступна.
3. **Для последующих запусков:** запишите исходное состояние аппаратного ускорения, отключите его в настройках браузера и один раз перезапустите браузер. Повторять команду не нужно. В Firefox сначала отключите рекомендованные настройки производительности, чтобы увидеть переключатель. Изменение помогает диагностировать сбои, связанные с GPU, и может влиять на несколько профилей Chromium. Для отмены верните исходное состояние и перезапустите браузер. Не переопределяйте управляемые настройки.

```powershell
powershell -NoProfile -File .\antiagent.ps1 -Action CurrentProfile -Browser Edge
powershell -NoProfile -File .\antiagent.ps1 -Action Session -Browser Edge -ProfileDirectory "Profile 2"
```

Если нужен отдельный профиль, см. [установку, запуск и отмену](README.md#optional-isolated-profile--install--launch--revert). Команда `Revert` удаляет только созданный инструментом ярлык. Скрипт не меняет реестр и не отключает предупреждения об утечках паролей.
