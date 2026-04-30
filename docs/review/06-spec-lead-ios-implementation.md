# SPEC - Lead Dev iOS (implémentation complète)

## Objectif

Implémenter une version iOS claire, lisible et robuste de Lumen (Opal-like), alignée sur les fonctionnalités attendues:

- blocage réel apps/sites/catégories
- sessions focus fiables (strict/non strict)
- blocklists utilisables
- schedules récurrents robustes
- limites quotidiennes exactes
- stats actionnables
- permission funnel solide
- anti-contournement réaliste dans les limites Apple

## Règles d'exécution pour l'agent Lead iOS

- Ne pas modifier les fichiers de plan dans `.cursor/plans`.
- Travailler par lots petits et vérifiables (build OK à chaque lot).
- Prioriser P0 avant P1/P2.
- Garder la UI en français, cohérente.
- Ajouter tests unitaires ciblés sur la logique critique.
- Vérifier à la fois simulateur et device réel pour les flows Screen Time.

## Périmètre fonctionnel à livrer

### P0 (obligatoire)

1. Permission funnel complet (accept/refus/récupération via Settings).
2. Session orchestration idempotente (aucun double crédit, aucun état zombie).
3. Strict mode cohérent (flow de sortie à friction intentionnelle).
4. Schedules fiables (jours respectés + activation/rétraction effectives).
5. Daily limits sans faux positifs (reset minuit correct + consommation unique).
6. Home lisible avec état système actionnable.

### P1 (important)

1. Blocklists guidées (moins technique).
2. Automations plus claires (blocklists/schedules/limits dans un hub).
3. Stats actionnables (pas seulement descriptives).
4. Microcopy FR harmonisée sur les écrans critiques.

### P2 (si temps)

1. Insights avancés.
2. Accountability/social friction.
3. Paywall contextuel.

## Architecture produit cible

### Navigation

- `Focus`
- `Automations` (Blocklists + Schedules + Limits)
- `Stats`
- `Réglages`

### Flux principal attendu

`Onboarding -> Permission -> Création blocklist -> Démarrage session -> Session active -> Fin session -> Stats/Automations`

## Exigences techniques (par domaine)

### 1) Permission & autorisation FamilyControls

#### À implémenter

- Supprimer les prompts automatiques non contextualisés.
- Demander l'autorisation au bon moment (onboarding / action explicite).
- Gérer l'état refusé avec CTA “Ouvrir Réglages iOS”.
- Empêcher le démarrage d'une session bloquante si permission absente.

#### Fichiers

- `ios/Lumen/App/LumenApp.swift`
- `ios/Lumen/Services/BlockingService.swift`
- `ios/Lumen/Features/Onboarding/OnboardingFlow.swift`
- `ios/Lumen/Features/Settings/SettingsView.swift`

#### Acceptance criteria

- Aucun prompt au lancement “à froid” sans contexte.
- En cas de refus, user guidé vers recovery.
- Démarrage session impossible sans permission, avec message clair.

---

### 2) Session Orchestrator (idempotence + recovery)

#### À implémenter

- Une session `running` doit passer une seule fois en état terminal.
- Empêcher tout double crédit gems/stats.
- Recovery après kill/relaunch sans dépendre uniquement de mémoire.
- Réconciliation robuste avec flags extension App Group.

#### Fichiers

- `ios/Lumen/Services/SessionOrchestrator.swift`
- `ios/Lumen/Services/SessionStore.swift`
- `ios/Lumen/Core/Persistence/Models.swift`
- `ios/DeviceActivityMonitorExtension/Monitor.swift`

#### Acceptance criteria

- Aucune session zombie `running` au relaunch.
- Aucune double finalisation observable.
- Cohérence état UI/DB/monitor après interruption.

---

### 3) Strict mode anti-contournement

#### À implémenter

- Flow de sortie strict explicite:
  - action “Demander l'arrêt”
  - délai visible
  - confirmation finale
  - cooldown anti-spam
- Journaliser les tentatives de sortie stricte.

#### Fichiers

- `ios/Lumen/Features/Session/ActiveSessionView.swift`
- `ios/Lumen/Services/SessionOrchestrator.swift`

#### Acceptance criteria

- Impossible de sortir strict mode en un seul tap.
- Flow clair pour l'utilisateur.
- Aucun chemin caché contournant le flow.

---

### 4) Schedules récurrents fiables

#### À implémenter

- Respect strict des weekdays sélectionnés.
- Début de plage => application du shield.
- Fin de plage => retrait du shield sans casser une session manuelle active.
- Gestion minimale des overlaps (règle de priorité documentée).

#### Fichiers

- `ios/Lumen/Services/ScheduleEngine.swift`
- `ios/DeviceActivityMonitorExtension/Monitor.swift`
- `ios/Lumen/Features/Schedules/SchedulesView.swift`
- `ios/Lumen/Core/Persistence/Models.swift`

#### Acceptance criteria

- Les plages se déclenchent uniquement les jours choisis.
- Blocage effectif visible sur device en début de plage.
- Retrait propre en fin de plage.

---

### 5) Limites quotidiennes exactes

#### À implémenter

- Reset journalier avant calcul du budget restant.
- Consommation ajoutée une seule fois par session finalisée.
- UX claire si budget atteint ou session réduite.

#### Fichiers

- `ios/Lumen/Services/DailyLimitEngine.swift`
- `ios/Lumen/Services/SessionOrchestrator.swift`
- `ios/Lumen/Features/Limits/LimitsView.swift`
- `ios/Lumen/Core/Persistence/Models.swift`

#### Acceptance criteria

- Pas de faux “limite atteinte” après minuit.
- Budgets et consommation cohérents sur plusieurs jours.

---

### 6) Clarté écran par écran (UX/UI)

#### À implémenter

- Hiérarchie lisible sur chaque écran.
- Un CTA primaire max par écran.
- États `empty/loading/error/success` explicites.
- Microcopy FR homogène.

#### Écrans

- `ios/Lumen/Features/Home/HomeView.swift`
- `ios/Lumen/Features/Session/StartSessionSheet.swift`
- `ios/Lumen/Features/Session/ActiveSessionView.swift`
- `ios/Lumen/Features/Blocklists/BlocklistsView.swift`
- `ios/Lumen/Features/Schedules/SchedulesView.swift`
- `ios/Lumen/Features/Limits/LimitsView.swift`
- `ios/Lumen/Features/Stats/StatsView.swift`
- `ios/Lumen/Features/Settings/SettingsView.swift`
- `ios/Lumen/Features/Home/RootTabView.swift`

#### Acceptance criteria

- Navigation compréhensible en moins de 30s par un nouveau user.
- Écrans critiques lisibles sans ambiguïté.
- Chaque erreur importante propose une action de résolution.

## Data model & persistence (obligatoire)

- Statuts de session explicites (`running/completed/cancelled/interrupted`).
- Historisation minimale des événements critiques de session.
- Profil utilisateur persistant (gems/streak) synchronisé de façon idempotente.
- Données de limites journalières robustes au reset.

## Stratégie d'implémentation recommandée

### Lot 1 - Core reliability

- Permission funnel + orchestrator idempotent + recovery.
- Build + tests unitaires logiques.

### Lot 2 - Blocking integrity

- Strict mode + schedules + extension sync.
- Validation device de bout en bout.

### Lot 3 - Limits & stats correctness

- Daily limits + stats cohérentes + copies d'erreur.

### Lot 4 - UX clarity pass

- Navigation 4 onglets + lisibilité globale + états vides.

## Plan de tests

### Unit tests (minimum)

- `SessionOrchestrator`:
  - finalisation unique
  - recovery session expirée
  - pas de double crédit
- `DailyLimitEngine`:
  - reset journalier
  - consommation unique
- `ScheduleEngine`:
  - mapping weekdays
  - naming unique des activités

### Device tests (obligatoire)

- Fresh install -> onboarding -> permission accept/refus.
- Session non strict + strict.
- Kill app pendant session puis relaunch.
- Background long.
- Passage minuit.
- Revocation permission en cours d'usage.
- 2 schedules avec overlap.

## Definition of Done globale

- Build simulateur: OK.
- Flows P0 validés sur device réel.
- Aucun bug bloquant sur session/blocage/limits.
- UI lisible et cohérente sur tous les écrans principaux.
- Rapport final d'implémentation fourni:
  - changements par fichier
  - risques résiduels
  - checks passés

## KPI de suivi après implémentation

- Taux activation FamilyControls.
- Taux session démarrée -> session terminée.
- Nb sessions zombies détectées.
- Taux erreurs schedule/limits en QA.
- Rétention J7 utilisateurs actifs.
