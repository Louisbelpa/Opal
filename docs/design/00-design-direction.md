# Direction artistique — Lumen

> Auteur : Lead Design
> Statut : v0.1

## 1. Concept

**"La lumière retrouvée."**
Lumen évoque l'aube : un moment calme, une lueur qui revient après le brouillard de la sur-stimulation numérique. L'app doit donner une sensation de **respiration, de chaleur, de progression douce** — l'opposé visuel des apps de social media (saturées, agressives).

## 2. Mots-clés

- Apaisant, organique, optimiste, sérieux mais joueur, premium accessible.
- Anti-mots : austère, médical, punitif, infantilisant.

## 3. Inspirations

- Opal, One Sec (clarté, gamification douce).
- Headspace, Calm (chaleur émotionnelle).
- Linear, Things 3 (rigueur typographique iOS native).
- Aurora, dégradés Vision Pro.

## 4. Logo

- Symbole : un cercle dégradé (du violet profond au pêche), évoquant un soleil levant ou une pleine lune chaude.
- Wordmark : "Lumen" en italique semi-bold, lettre `u` légèrement allongée comme une vague.

## 5. Palette couleurs

### Light mode

| Token | Hex | Usage |
|---|---|---|
| `accent/primary` | `#FF7A59` | CTA principal, gems |
| `accent/secondary` | `#7C5CFF` | Streak, achievements |
| `surface/base` | `#FFFBF6` | Background app |
| `surface/elevated` | `#FFFFFF` | Cards |
| `text/primary` | `#1A1430` | Titres |
| `text/secondary` | `#6B6580` | Sous-titres |
| `success` | `#3FB984` | Session terminée |
| `warning` | `#F4B740` | Mode strict |

### Dark mode

| Token | Hex |
|---|---|
| `accent/primary` | `#FF8E73` |
| `accent/secondary` | `#9D85FF` |
| `surface/base` | `#0E0B1A` |
| `surface/elevated` | `#1A1530` |
| `text/primary` | `#FFF8EC` |
| `text/secondary` | `#A8A2BD` |

### Dégradés signature
- `gradient/dawn` : `#FF7A59 → #7C5CFF` (45°) — utilisé sur les boutons hero, le timer.
- `gradient/dusk` : `#7C5CFF → #1A1430` — backgrounds immersifs.

## 6. Typographie

- **Display / Titres** : `SF Pro Rounded` — Bold, large tracking légèrement négatif.
- **Body** : `SF Pro Text` — Regular / Medium.
- **Numérique (timer, gems)** : `SF Pro Rounded` — Bold, tabular numbers.

Échelle (Dynamic Type compatible) :

| Token | Taille | Weight |
|---|---|---|
| `display/xl` | 56 | Bold |
| `display/l` | 34 | Bold |
| `title/m` | 22 | Semibold |
| `body/m` | 17 | Regular |
| `caption` | 13 | Medium |

## 7. Iconographie

- SF Symbols arrondis en priorité, pondération `medium`.
- Icônes custom (catégories de blocklist) : style "soft 3D", coins arrondis 30 %, ombre douce.

## 8. Motion

- Easing : `easeInOutCubic` par défaut, `spring(response: 0.45, damping: 0.75)` pour les interactions.
- Timer : pulse léger toutes les secondes, halo qui respire (4 s in / 4 s out).
- Fin de session : confetti subtil + transition radiale.
- Réduire le motion si `accessibilityReduceMotion` actif.

## 9. Voix & ton

- Tutoiement, chaleureux, jamais culpabilisant.
- "Tu as gagné 30 minutes de calme. Bravo." plutôt que "Tu as résisté à la tentation."
- Erreurs : factuelles + solution.

## 10. Accessibilité

- Contraste AA minimum, AAA sur les CTA.
- Tout texte responsive Dynamic Type jusqu'à `accessibility5`.
- VoiceOver : labels explicites, hints sur le bouton focus.
- Cibles tactiles ≥ 44 pt.
