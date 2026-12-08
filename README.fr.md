# AntiAgentWorkerCrash · Français

[English](README.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh-CN.md) · [Русский](README.ru.md) · [Guide interactif](https://dankezo.github.io/antiagentworkercrash/)

## Démarrage : une commande à copier

> [!TIP]
> **Copiez la commande → collez-la dans Windows PowerShell → appuyez sur Entrée.** Ni Git ni droits admin. La commande affiche les vérifications pour le profil Edge actuel, sans le modifier.

```powershell
& { $p = Join-Path ([IO.Path]::GetTempPath()) ('aawc-'+[guid]::NewGuid().ToString('N')+'.ps1'); try { Invoke-WebRequest 'https://raw.githubusercontent.com/dankezo/antiagentworkercrash/29864367fdbc1efc204f1835e3237dc5cebc6267/antiagent.ps1' -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -OutFile $p -ErrorAction Stop; if ((Get-FileHash -LiteralPath $p -Algorithm SHA256 -ErrorAction Stop).Hash -ne 'E295C2E1258DBEA66EC09E5AFFD1F5641D697205D55D56B1561ED7F5F5E21CC3') { throw 'Download checksum mismatch; nothing was run.' }; & $p -Action CurrentProfile -Browser Edge } finally { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p } } }
```

Utilisez le [sélecteur de commandes](https://dankezo.github.io/antiagentworkercrash/?lang=fr#run) pour un autre navigateur ou pour lancer, installer ou annuler.

Outil de diagnostic pour Windows, pas un correctif du navigateur. Les options suivantes conservent votre profil existant.

1. **Dans la fenêtre ouverte :** `CurrentProfile` affiche les adresses des pages de réglage et des extensions. Si une extension ordinaire vous semble en cause, désactivez uniquement celle-ci, réessayez, puis réactivez-la. Ne désactivez pas une extension de sécurité ou gérée par votre organisation. Un paramètre de démarrage ne s’applique pas à un processus déjà ouvert.
2. **Pour un seul lancement :** relevez la dernière partie de **Profile Path** sur `edge://version`, `chrome://version` ou `brave://version`. Enregistrez votre travail, quittez normalement le navigateur, puis exécutez `Session` avec le nom de dossier exact. L’option sans accélération GPU ne vaut que pour ce lancement. Relancez la commande seulement si nécessaire. Pas de commande `Session` pour Firefox.
3. **Pour les lancements suivants :** notez le réglage d’accélération graphique d’origine, désactivez-le, puis redémarrez une fois. Plus besoin de script. Dans Firefox, décochez d’abord les paramètres de performance recommandés pour afficher l’option. Ce réglage peut affecter plusieurs profils Chromium et ne cible que les problèmes liés au GPU. Pour revenir en arrière, restaurez le réglage d’origine et redémarrez. Ne contournez pas les réglages gérés par votre organisation.

```powershell
powershell -NoProfile -File .\antiagent.ps1 -Action CurrentProfile -Browser Edge
powershell -NoProfile -File .\antiagent.ps1 -Action Session -Browser Edge -ProfileDirectory "Profile 2"
```

Pour un profil isolé, voir [installation, lancement et retour arrière](README.md#optional-isolated-profile--install--launch--revert). `Revert` retire uniquement le raccourci créé par l’outil. Aucun changement du registre ni des alertes de fuite de mots de passe.
