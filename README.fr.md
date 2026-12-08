# AntiAgentWorkerCrash · Français

[English](README.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh-CN.md) · [Русский](README.ru.md) · [Guide interactif](https://dankezo.github.io/antiagentworkercrash/)

Outil de diagnostic pour Windows, pas un correctif du navigateur. Les options suivantes conservent votre profil existant.

1. **Dans la fenêtre ouverte :** `CurrentProfile` affiche les adresses des pages de réglage et des extensions. Si une extension ordinaire vous semble en cause, désactivez uniquement celle-ci, réessayez, puis réactivez-la. Ne désactivez pas une extension de sécurité ou gérée par votre organisation. Un paramètre de démarrage ne s’applique pas à un processus déjà ouvert.
2. **Pour un seul lancement :** relevez la dernière partie de **Profile Path** sur `edge://version`, `chrome://version` ou `brave://version`. Enregistrez votre travail, quittez normalement le navigateur, puis exécutez `Session` avec le nom de dossier exact. L’option sans accélération GPU ne vaut que pour ce lancement. Relancez la commande seulement si nécessaire. Pas de commande `Session` pour Firefox.
3. **Pour les lancements suivants :** notez le réglage d’accélération graphique d’origine, désactivez-le, puis redémarrez une fois. Plus besoin de script. Dans Firefox, décochez d’abord les paramètres de performance recommandés pour afficher l’option. Ce réglage peut affecter plusieurs profils Chromium et ne cible que les problèmes liés au GPU. Pour revenir en arrière, restaurez le réglage d’origine et redémarrez. Ne contournez pas les réglages gérés par votre organisation.

```powershell
powershell -NoProfile -File .\antiagent.ps1 -Action CurrentProfile -Browser Edge
powershell -NoProfile -File .\antiagent.ps1 -Action Session -Browser Edge -ProfileDirectory "Profile 2"
```

Pour un profil isolé, voir [installation, lancement et retour arrière](README.md#optional-isolated-profile--install--launch--revert). `Revert` retire uniquement le raccourci créé par l’outil. Aucun changement du registre ni des alertes de fuite de mots de passe.
