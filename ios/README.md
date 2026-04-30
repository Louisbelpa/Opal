# Lumen iOS — scaffold

Projet SwiftUI de référence pour l'app **Lumen** (clone Opal).

## Prérequis

- Xcode 16+
- iOS 17+ comme cible
- Compte Apple Developer + entitlement Family Controls (à demander à Apple : <https://developer.apple.com/contact/request/family-controls-distribution/>)

## Créer le projet Xcode

Ce dossier contient les sources Swift et les ressources, mais pas le `.xcodeproj` (il sera généré). Deux options :

### Option A — Nouveau projet Xcode
1. Xcode → New Project → iOS App → SwiftUI, Swift, iOS 17.
2. Nommer le produit `Lumen`, bundle id `com.yourorg.lumen`.
3. Glisser dans le projet le contenu de `ios/Lumen/`.
4. Ajouter une App Extension *Device Activity Monitor* nommée `LumenMonitor` et coller `DeviceActivityMonitorExtension/Monitor.swift`.
5. Activer les capabilities :
   - Family Controls
   - App Groups : `group.com.yourorg.lumen`
   - Push Notifications (optionnel pour v1)
6. Build & run sur device physique iOS 17 (les API Family Controls ne marchent pas sur simulateur pour le blocage réel, mais l'app se lance).

### Option B — XcodeGen
Un `project.yml` est fourni. Si vous avez `xcodegen` :
```bash
cd ios && xcodegen generate
open Lumen.xcodeproj
```

## Structure

Voir `docs/architecture.md` à la racine du repo.
