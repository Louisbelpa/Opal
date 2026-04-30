# Brief produit — Lumen (clone d'Opal)

> Auteur : Chef de projet
> Statut : v0.1 — MVP scoping

## 1. Vision

**Lumen aide les gens à reprendre le contrôle de leur attention.**
Une app iOS qui bloque les distractions (réseaux sociaux, jeux, sites web) sur des plages horaires choisies par l'utilisateur, avec une approche bienveillante, gamifiée et sociale, à la manière d'Opal.

## 2. Problème

- Le temps d'écran moyen dépasse 4 h/jour, en grande partie sur des apps non choisies consciemment.
- Les solutions natives d'Apple (Temps d'écran, Limites d'app) sont peu engageantes, faciles à contourner et n'apportent ni feedback ni motivation.
- Les utilisateurs veulent **moins** d'écran mais **plus** de sens dans leurs usages.

## 3. Cible

| Persona | Description | Besoin principal |
|---|---|---|
| **Léa, 24 ans, étudiante** | Procrastine sur TikTok pendant ses révisions | Sessions de focus courtes et motivantes |
| **Marc, 36 ans, dev freelance** | Distrait par Slack, Twitter, news | Blocage par catégorie sur des créneaux récurrents |
| **Sophie, 41 ans, parent** | Veut donner l'exemple à ses enfants | Routines familiales, statistiques hebdo |

## 4. Promesse de valeur

> "Allume ta concentration. En un tap, mets sur pause les apps qui te volent ton attention — sans culpabilité, avec des résultats visibles."

## 5. Périmètre MVP (v1.0)

### Must have
- Onboarding 3 écrans + permission Family Controls (Screen Time API).
- **Quick Session** : démarrer une session de focus en 1 tap (15 / 30 / 60 / 90 min).
- **Schedules** : créer des plages récurrentes (ex. "Travail : Lun–Ven 9h-12h").
- **Liste de blocage** par catégorie (Réseaux sociaux, Jeux, News) + apps custom.
- **Mode strict** : impossible d'arrêter une session avant la fin (ou friction forte).
- **Tableau de bord quotidien** : temps gagné, sessions, streak.
- **Achievements / Gem** : monnaie virtuelle gagnée à chaque session.
- Notifications locales (début/fin/encouragement).

### Should have (v1.1)
- Widgets iOS (Quick Session, streak).
- **Group sessions** : focus partagé avec un ami.
- iCloud sync.

### Could have (v1.2+)
- Apple Watch companion.
- Live Activities pendant la session.
- Mode "Deep Focus" avec son ambiant.
- Programme 7 jours / 30 jours.

### Won't (v1)
- Android, Web, Mac.
- Coaching IA.
- Intégrations calendrier tierces.

## 6. KPI

| Métrique | Cible 3 mois |
|---|---|
| D1 retention | ≥ 45 % |
| D7 retention | ≥ 25 % |
| Sessions / WAU | ≥ 5 |
| Conversion freemium → premium | ≥ 4 % |
| App Store rating | ≥ 4.6 |

## 7. Modèle économique

- **Freemium**.
- Gratuit : 1 schedule, 3 sessions/jour, statistiques 7 jours.
- **Lumen Pro** (4,99 €/mois ou 29,99 €/an) : schedules illimités, mode strict, group sessions, statistiques illimitées, thèmes.

## 8. Hypothèses critiques à valider

1. Les utilisateurs accordent la permission Family Controls (taux ≥ 70 %).
2. La gamification (gems, streak) augmente la rétention vs. version sans.
3. Le mode strict est perçu comme rassurant et non punitif.

## 9. Risques

| Risque | Mitigation |
|---|---|
| Refus permission Screen Time | Onboarding pédagogique, screenshots, fallback "soft block" |
| Rejet App Store (Family Controls réservé) | Demander l'entitlement tôt, justification claire |
| Contournement (suppression app) | Pairing avec un ami, "Charlie" (gardien) |

## 10. Équipe & livrables

| Rôle | Livrables v1 |
|---|---|
| Chef de projet | Ce brief, specs, roadmap, backlog |
| Lead Design | Design system, maquettes, prototype |
| Lead Dev iOS | Architecture SwiftUI, intégration Family Controls, App Store build |
