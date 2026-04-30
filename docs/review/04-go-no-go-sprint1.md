# Go/No-Go Sprint 1

## Decision

- **Statut:** GO conditionnel
- **Condition:** tous les criteres P0 ci-dessous doivent etre verifies sur device reel.

## Criteres de sortie P0 (obligatoires)

1. Session finalisee idempotente
   - Une session ne peut pas crediter twice (gems/streak/stats).
   - Fichier cible: `ios/Lumen/Services/SessionOrchestrator.swift`

2. Recovery fiable apres kill/relaunch
   - Pas de session zombie `running`.
   - Etat UI et blocage alignes au relaunch.

3. Permission funnel complet
   - Parcours refuse -> reactivation via settings.
   - Pas de boucle de prompts non contextualisee.

4. Schedules predictibles
   - Respect des jours selectionnes.
   - Debut/fin de plage appliquent/retires blocage comme attendu.

5. Limites quotidiennes justes
   - Reset journalier valide.
   - Pas de faux "budget atteint".

## Scenarios de validation device

- Fresh install -> onboarding -> permission acceptee/refusee.
- Session non-strict puis strict, fin manuelle et fin auto.
- Kill app pendant session, relaunch.
- App en background longue duree.
- Passage minuit pendant session.
- Deux schedules chevauchants.
- Revocation permission pendant usage.

## Owners de validation

- PM: valide acceptance criteria produit.
- Lead Design: valide comprehension utilisateur + friction intentionnelle.
- Lead iOS: valide robustesse technique + logs de diagnostic.

## Risques residuels acceptes (Sprint 1)

- Anti-contournement social/guardian non inclus.
- Insights stats avances non inclus.
- Paywall contextuel non inclus.

## Scope fige Sprint 1

- Fiabilite session/blocage/recovery.
- Permission UX complete.
- Schedules et daily limits robustes.
- Telemetrie debug minimale pour diagnostiquer les regressions.
