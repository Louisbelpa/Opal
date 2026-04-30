# Audit priorise P0/P1/P2

## P0 - Critique avant beta terrain

1. **Schedules sans blocage effectif au demarrage**
   - Probleme: `Monitor` retire le shield en fin d'intervalle mais n'applique pas de shield en debut.
   - Impact: plages recurrentes peu fiables vs promesse produit.
   - Owner: iOS
   - Fichiers: `ios/DeviceActivityMonitorExtension/Monitor.swift`, `ios/Lumen/Services/ScheduleEngine.swift`

2. **Weekdays de schedules ignores**
   - Probleme: `Schedule.weekdays` non exploite par l'engine.
   - Impact: executions hors jours attendus.
   - Owner: iOS
   - Fichiers: `ios/Lumen/Core/Persistence/Models.swift`, `ios/Lumen/Services/ScheduleEngine.swift`

3. **Daily limits: risque de faux depassement**
   - Probleme: consommation obsolete potentiellement prise en compte avant reset journalier.
   - Impact: sessions refusees a tort.
   - Owner: iOS
   - Fichier: `ios/Lumen/Services/DailyLimitEngine.swift`

4. **Recovery session expiree non idempotent**
   - Probleme: finalisation depend de `sessionStore.active`, pouvant laisser des sessions "running" zombies.
   - Impact: divergence UI, stats, blocage.
   - Owner: iOS
   - Fichier: `ios/Lumen/Services/SessionOrchestrator.swift`

5. **Permission funnel insuffisant**
   - Probleme: pre-prompt faible, fallback refus incomplet, redondance des demandes.
   - Impact: conversion permission et confiance utilisateur degradees.
   - Owner: PM + Design + iOS
   - Fichiers: `ios/Lumen/App/LumenApp.swift`, `ios/Lumen/Features/Onboarding/OnboardingFlow.swift`, `ios/Lumen/Features/Settings/SettingsView.swift`

6. **Mode strict encore contournable**
   - Probleme: friction inegale et logique cooldown partiellement exploitee.
   - Impact: proposition de valeur anti-distraction pas au niveau Opal.
   - Owner: PM + Design + iOS
   - Fichiers: `ios/Lumen/Features/Session/ActiveSessionView.swift`, `ios/Lumen/Services/SessionOrchestrator.swift`

## P1 - Important pour qualite best-in-class

1. **Onboarding skip incoherent**
   - Owner: iOS
   - Fichier: `ios/Lumen/Features/Onboarding/OnboardingFlow.swift`

2. **Conflits de schedules non geres**
   - Owner: PM + iOS
   - Fichiers: `ios/Lumen/Features/Schedules/SchedulesView.swift`, `ios/Lumen/Services/ScheduleEngine.swift`

3. **Stats peu actionnables**
   - Owner: PM + Design + iOS
   - Fichier: `ios/Lumen/Features/Stats/StatsView.swift`

4. **Creation blocklist trop technique**
   - Owner: Design + iOS
   - Fichier: `ios/Lumen/Features/Blocklists/BlocklistsView.swift`

5. **Gestion erreur silencieuse (`try?`)**
   - Owner: iOS
   - Fichiers: `ios/Lumen/Services/*`, `ios/Lumen/Features/*`

6. **Coverage de tests insuffisante**
   - Owner: iOS
   - Fichiers: `ios/Lumen/Tests/*`

## P2 - Differenciation produit

1. **Insights coaching (habitudes, prediction)**
   - Owner: PM + Design + iOS

2. **Friction anti-contournement sociale (accountability mode)**
   - Owner: PM + Design

3. **Paywall contextuel base sur valeur**
   - Owner: PM + Design
   - Fichier: `ios/Lumen/Features/Settings/SettingsView.swift`

## Recommandations principales

- Faire passer la fiabilite technique (schedules/limits/recovery/idempotence) avant le polish.
- Standardiser le language produit (FR coherent) et les etats d'erreur actionnables.
- Ajouter une strategie de test device imposee pour every P0 (kill app, background, permission revoke, crossing midnight).
