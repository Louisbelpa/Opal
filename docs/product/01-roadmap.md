# Roadmap — Lumen

> Note : durées exprimées en sprints (1 sprint ≈ 2 semaines), pas en dates calendaires.

## Phase 0 — Cadrage (S0)
- Validation du brief, accès au programme Family Controls d'Apple.
- Recrutement d'un panel beta (20 testeurs).

## Phase 1 — Foundations (S1–S2) — MVP technique
- Setup Xcode project (SwiftUI, Swift 6, iOS 17+).
- Architecture MVVM-C + SwiftData.
- Design system de base (tokens, composants atomiques).
- Onboarding + permission Family Controls.
- Écran Home + Quick Session (timer in-memory, sans blocage réel).

## Phase 2 — Blocage (S3–S4)
- Intégration `ManagedSettings`, `DeviceActivity`, `FamilyActivityPicker`.
- Sélection d'apps/sites/catégories.
- Persistence des blocklists (SwiftData).
- Sessions actives avec blocage effectif.
- Mode strict (impossible d'annuler).

## Phase 3 — Schedules + Gamification (S5–S6)
- Planificateur de sessions récurrentes (DeviceActivitySchedule).
- Système de gems & streak.
- Tableau de bord (Charts).
- Notifications locales.

## Phase 4 — Polish & Beta (S7)
- TestFlight beta privée.
- Bug bash, accessibilité, dark mode.
- Localisation FR/EN.

## Phase 5 — Launch (S8)
- Soumission App Store.
- Page d'app, screenshots, vidéo preview.
- Lancement Product Hunt.

## Phase 6 — v1.1 (S9–S10)
- Widgets, Group Sessions, iCloud sync.

## Jalons

| Jalon | Sprint |
|---|---|
| Permission Family Controls accordée par Apple | S0 |
| Première session de focus fonctionnelle (interne) | S2 |
| Blocage réel d'apps | S4 |
| Beta TestFlight | S7 |
| Soumission App Store | S8 |
