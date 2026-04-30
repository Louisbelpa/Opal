# Roadmap execution 6 semaines

## Vision

Atteindre un niveau best-in-class "Opal-like" pour usage perso: fiable, difficile a contourner, simple a operer.

## Semaine 1 - Stabilisation coeur session (P0)

- Corriger idempotence de finalisation et recovery session expiree.
- Ajouter event journal robuste pour eviter double-credit stats/gems.
- Remplacer `try?` critiques par erreurs explicites + surfaces UX.
- Livrable:
  - session finalizee une seule fois meme en echec persistance
  - reprise app stable apres kill/relaunch
- Owners:
  - iOS (lead)
  - PM (definition acceptance)

## Semaine 2 - Permissions + strict mode robuste (P0)

- Refaire le permission funnel (pre-prompt, fallback refus, CTA vers settings).
- Aligner mode strict: contrat clair + friction intentionnelle exploitable.
- Unifier copy FR sur flows critiques.
- Livrable:
  - conversion permission amelioree
  - sorties strict mode tracees et limitees
- Owners:
  - Design (lead UX)
  - iOS (implementation)
  - PM (priorisation)

## Semaine 3 - Schedules fiables (P0/P1)

- Exploiter `weekdays` reellement.
- Appliquer/retirer shields correctement sur debut/fin d'intervalle schedule.
- Gerer conflits de plages simples (overlap detect + regles de precedence).
- Livrable:
  - schedules predictibles, testables, conformes UI.
- Owners:
  - iOS (lead)
  - PM (regles produit)

## Semaine 4 - Limites quotidiennes justes (P1)

- Fix reset journalier et consommation.
- Ajouter visualisation "consomme/restant" dans limites.
- Connecter enforcement aux etats UX (messages non bloquants et clairs).
- Livrable:
  - pas de faux positifs limite atteinte
  - comprehension budget instantanee.
- Owners:
  - iOS (moteur)
  - Design (visualisation)

## Semaine 5 - Stats et loops motivation (P1)

- Enrichir stats (historique coherent, progression hebdo, insights simples).
- Repenser fin de session (reward moment + next action).
- Validation de coherence streak/gems avec scenarios edge.
- Livrable:
  - stats actionnables
  - meilleure retention post-session.
- Owners:
  - Design + PM + iOS

## Semaine 6 - Hardening et Go/No-Go (P0/P1)

- Passe complete QA device:
  - kill/relaunch
  - revoke permission
  - background long
  - passage minuit
  - overlap schedules
- Stabilisation release candidate + checklist operations.
- Livrable:
  - Go/No-Go documente
  - scope Sprint 1 post-review fige.
- Owners:
  - iOS (validation)
  - PM (go/no-go)
  - Design (signoff UX)

## Dependencies

- S1 avant S3/S4 (fiabilite orchestrateur prerequisite).
- S2 avant rollout strict mode complet.
- S3 avant "promesse planning auto" marketing.
- S4 avant assertions "limites quotidiennes" dans onboarding.

## KPIs de pilotage

- Taux d'activation permission FamilyControls.
- Taux de completion sessions strict vs non strict.
- Taux d'echec schedule (telemetrie locale debug).
- Incidents de divergence etat session/blocage.
- Retention J7 sur utilisateurs actifs.
