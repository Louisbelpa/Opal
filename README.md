# Lumen — clone d'Opal (focus & blocage d'apps iOS)

Repo monorepo contenant la documentation produit/design et le scaffold iOS pour **Lumen**, une app inspirée d'Opal.

## Équipe simulée

| Rôle | Livrables |
|---|---|
| **Chef de projet** | `docs/product/` — brief, roadmap, user stories |
| **Lead Design** | `docs/design/` — direction artistique, design system, wireframes |
| **Lead Dev iOS** | `docs/architecture.md` + `ios/` — scaffold SwiftUI complet, intégration Family Controls |

## Arborescence

```
.
├── docs/
│   ├── product/        # Brief, roadmap, user stories
│   ├── design/         # DA, design system
│   └── architecture.md # ADR, stack, modèle de données
└── ios/
    ├── Lumen/                          # App principale SwiftUI
    │   ├── App/
    │   ├── Core/
    │   │   ├── DesignSystem/
    │   │   └── Persistence/
    │   ├── Features/
    │   │   ├── Onboarding/
    │   │   ├── Home/
    │   │   ├── Session/
    │   │   ├── Schedules/
    │   │   ├── Stats/
    │   │   └── Settings/
    │   ├── Services/
    │   ├── Resources/
    │   └── Tests/
    ├── DeviceActivityMonitorExtension/ # Extension Family Controls
    └── project.yml                     # XcodeGen
```

## Démarrer

Voir `ios/README.md` pour générer le projet Xcode et builder sur device.

## Roadmap rapide

1. **MVP** : onboarding, Quick Session, blocage réel, stats, gems, streak.
2. **v1.1** : widgets, group sessions, iCloud sync.
3. **v1.2+** : Apple Watch, Live Activities, sons ambiants.
