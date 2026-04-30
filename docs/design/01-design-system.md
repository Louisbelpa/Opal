# Design system — Lumen

## Tokens (mappés dans `Theme.swift`)

### Espacement (4-pt grid)
`xs:4 · sm:8 · md:16 · lg:24 · xl:32 · xxl:48`

### Rayons
`sm:8 · md:16 · lg:24 · pill:999`

### Élévations
- `card` : shadow y=4, blur=16, opacity 0.06
- `floating` : shadow y=12, blur=32, opacity 0.10

## Composants

### Buttons
- **Primary** : fond `gradient/dawn`, text blanc, radius `lg`, height 56, font `title/m`.
- **Secondary** : fond `surface/elevated`, border 1pt `text/secondary` 20 %, text `text/primary`.
- **Ghost** : pas de fond, text `accent/primary`.
- **Destructive** : text `#E5484D`.

### Cards
- `surface/elevated`, radius `lg`, padding `lg`, shadow `card`.

### Timer ring
- Cercle 280 pt, stroke 14 pt, dégradé `dawn`, fond track `text/secondary` 12 %.
- Centre : durée restante `display/xl` + label "restantes".

### App tag (catégorie blocklist)
- Pill `surface/elevated`, icône 20 pt + label `caption`, gap `sm`.

### Bottom sheet
- Coins haut radius `xl` (28).
- Drag handle 36×4 `text/secondary` 30 %.

## Écrans clés (wireframe ASCII)

### Home
```
┌──────────────────────────┐
│  Bonjour, Léa  ☀️        │
│  Streak : 4 jours        │
│                          │
│   ╭──────────────╮       │
│   │   ⏱  00:00   │  ← Quick Session
│   │  [START]     │       │
│   ╰──────────────╯       │
│                          │
│  Mes schedules           │
│  ┌─────┐ ┌─────┐         │
│  │Work │ │Soir │         │
│  └─────┘ └─────┘         │
│                          │
│  Gems 💎 240             │
└──────────────────────────┘
```

### Session active
```
┌──────────────────────────┐
│        (halo radial)     │
│                          │
│         24:13            │
│       restantes          │
│                          │
│   Apps bloquées : 12     │
│                          │
│   [  Rester focus  ]     │
└──────────────────────────┘
```

### Stats
```
┌──────────────────────────┐
│  Cette semaine           │
│  ▓▓ ▓▓▓ ▓ ▓▓▓▓ ▓▓ ▓▓▓ ▓▓ │
│  L  M  M  J  V  S  D     │
│                          │
│  Total : 6h 42           │
│  Sessions : 18           │
│  Streak record : 12 j    │
└──────────────────────────┘
```

## Prototype Figma (livrable)

À produire :
- `Lumen-DS.fig` : tokens, composants, variants light/dark.
- `Lumen-Flow.fig` : 22 écrans, 3 user flows (onboarding, session, schedule).
- Prototype interactif TestFlight-ready.
