# User stories & specs fonctionnelles — Lumen

## Epic 1 — Onboarding

### US-1.1 — Découverte
**En tant que** nouvel utilisateur,
**je veux** comprendre en 30 s ce que fait Lumen,
**afin de** décider si je l'installe vraiment.

**Critères d'acceptation**
- 3 écrans illustrés (problème → solution → preuve).
- Bouton "Commencer" dès l'écran 1 (skip possible).
- Tracking : `onboarding_step_viewed`, `onboarding_completed`.

### US-1.2 — Permission Family Controls
**En tant que** utilisateur,
**je veux** comprendre pourquoi Lumen demande l'accès au temps d'écran,
**afin de** l'accorder en confiance.

**CA**
- Écran explicatif AVANT le prompt système.
- Si refus : écran "Accès limité" avec CTA pour réessayer dans Réglages.

## Epic 2 — Quick Session

### US-2.1 — Démarrer une session en 1 tap
- Bouton central "Start Focus" sur Home.
- Choix durée : 15 / 30 / 60 / 90 min ou custom.
- Choix preset de blocage (par défaut : "Réseaux sociaux").
- Compte à rebours plein écran avec animation.

### US-2.2 — Mode strict
- Toggle dans les réglages session.
- Si actif : impossible d'arrêter avant la fin (ou friction : taper 100 fois "JE VEUX VRAIMENT ARRÊTER").

### US-2.3 — Fin de session
- Animation de victoire.
- Gems gagnées proportionnelles à la durée.
- Suggestion : "Continuer 15 min ?" / "Voir mes stats".

## Epic 3 — Schedules

### US-3.1 — Créer un schedule
- Nom, jours de la semaine, plage horaire, blocklist associée.
- Activation/désactivation par toggle.

### US-3.2 — Conflits
- Si chevauchement, fusion automatique des blocklists.

## Epic 4 — Stats & Gamification

### US-4.1 — Dashboard quotidien
- Temps focus du jour.
- Streak (jours consécutifs avec ≥ 1 session).
- Total gems.
- Graph 7 derniers jours.

### US-4.2 — Achievements
- 10 sessions, 100 sessions, 1ère semaine pleine, etc.
- Notification de déblocage + carte partageable.

## Epic 5 — Premium

### US-5.1 — Paywall
- Présenté après 3 sessions OU à l'activation du mode strict.
- Comparatif Free vs Pro.
- Trial 7 jours.

## Definition of Done (par story)

- [ ] Code reviewé.
- [ ] Tests unitaires sur la logique métier (≥ 70 % de couverture).
- [ ] Snapshot tests sur les écrans critiques.
- [ ] Accessibilité : VoiceOver, Dynamic Type ≥ XXL.
- [ ] Tracking événements posé.
- [ ] Localisé FR + EN.
