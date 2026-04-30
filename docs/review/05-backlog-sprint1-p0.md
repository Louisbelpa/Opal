# Backlog Sprint 1 - P0 prêt à implémenter

## Format ticket

- Outcome mesurable
- Portée technique
- Critères d'acceptation
- Plan de validation device
- Owner principal

## TICKET P0-01 - Finalisation session idempotente

- Outcome:
  - Une session ne peut jamais être finalisée deux fois (gems/stats/streak).
- Portée:
  - Durcir `SessionOrchestrator` avec garde d'idempotence sur `FocusSession.status`.
  - Journaliser un événement terminal unique.
- Fichiers:
  - `ios/Lumen/Services/SessionOrchestrator.swift`
  - `ios/Lumen/Core/Persistence/Models.swift`
- Critères d'acceptation:
  - Une session `running` passe vers un seul statut terminal (`completed|cancelled|interrupted`).
  - Aucun double crédit gems/streak, même en erreur de persistance.
- QA device:
  - Lancer session, forcer erreurs (background/kill), vérifier unicité de fin.
- Owner:
  - Lead iOS

## TICKET P0-02 - Recovery fiable après kill/relaunch

- Outcome:
  - Au relaunch, l'état session UI et l'état blocage sont cohérents.
- Portée:
  - Corriger `recoverIfNeeded` pour finaliser une session expirée sans dépendre d'un `active` mémoire.
  - Réconcilier proprement flags App Group.
- Fichiers:
  - `ios/Lumen/Services/SessionOrchestrator.swift`
  - `ios/DeviceActivityMonitorExtension/Monitor.swift`
- Critères d'acceptation:
  - Aucune session zombie `running` après relaunch.
  - Si session expirée, statut terminal persistant cohérent.
- QA device:
  - Kill app pendant session, relaunch avant/après fin.
- Owner:
  - Lead iOS

## TICKET P0-03 - Permission funnel complet

- Outcome:
  - Taux d'activation FamilyControls augmente et le flow refus est récupérable.
- Portée:
  - Introduire un pré-prompt clair avant demande système.
  - Ajouter fallback refus avec CTA vers réglages système.
  - Éviter les prompts redondants au lancement.
- Fichiers:
  - `ios/Lumen/App/LumenApp.swift`
  - `ios/Lumen/Features/Onboarding/OnboardingFlow.swift`
  - `ios/Lumen/Features/Settings/SettingsView.swift`
- Critères d'acceptation:
  - Flux accepte/refuse couvert de bout en bout.
  - Aucun prompt automatique non contextualisé.
- QA device:
  - Fresh install, deny, puis re-enable via Settings.
- Owner:
  - PM + Lead Design + iOS

## TICKET P0-04 - Schedules fiables (jours + début/fin effectifs)

- Outcome:
  - Les plages récurrentes s'exécutent uniquement aux jours choisis et appliquent un blocage effectif.
- Portée:
  - Utiliser `weekdays` dans l'engine de schedule.
  - Appliquer le shield sur début d'intervalle et le retirer proprement en fin.
  - Eviter l'impact sur sessions manuelles concurrentes.
- Fichiers:
  - `ios/Lumen/Services/ScheduleEngine.swift`
  - `ios/DeviceActivityMonitorExtension/Monitor.swift`
  - `ios/Lumen/Core/Persistence/Models.swift`
- Critères d'acceptation:
  - Jours respectés.
  - Blocage visible au début de plage, retrait en fin.
- QA device:
  - 2 plages, jours différents, overlap simple.
- Owner:
  - Lead iOS

## TICKET P0-05 - Daily limits sans faux positifs

- Outcome:
  - Aucune session bloquée à tort par une consommation d'un jour précédent.
- Portée:
  - Corriger l'ordre reset journalier / calcul budget restant.
  - Garantir consommation idempotente à la clôture.
- Fichiers:
  - `ios/Lumen/Services/DailyLimitEngine.swift`
  - `ios/Lumen/Services/SessionOrchestrator.swift`
- Critères d'acceptation:
  - Budget restant juste après passage minuit.
  - Un seul incrément de consommation par session finalisée.
- QA device:
  - Session avant minuit puis nouvelle session après minuit.
- Owner:
  - Lead iOS

## TICKET P0-06 - Strict mode anti-contournement cohérent

- Outcome:
  - Le mode strict est compréhensible, cohérent et plus difficile à contourner.
- Portée:
  - Aligner UX strict avec logique cooldown réelle.
  - Ajouter friction intentionnelle (double confirmation + délai).
  - Clarifier limites Apple dans copy de flow.
- Fichiers:
  - `ios/Lumen/Features/Session/ActiveSessionView.swift`
  - `ios/Lumen/Services/SessionOrchestrator.swift`
- Critères d'acceptation:
  - Sortie stricte suit un flow explicite et journalisé.
  - Aucun raccourci de sortie non prévu.
- QA device:
  - Essais répétés de sortie en strict pendant session active.
- Owner:
  - Lead Design + iOS + PM

## KPI Sprint 1

- Activation permission FamilyControls (% install -> autorisé)
- Taux sessions finalisées sans divergence état
- Nombre de sessions zombies détectées
- Erreurs schedule/limits remontées en QA
