# 🌆 Neon State

Jeu GTA-like en 3D (Three.js) fait avec Mistral AI — un seul fichier HTML, jouable directement dans le navigateur.

## ▶️ Jouer en ligne

Une fois GitHub Pages activé (*Settings → Pages → Branch `main`, dossier `/ (root)`*), le jeu se lance directement dans le navigateur à l'adresse `https://frixuuu.github.io/neon-state/`, sans rien télécharger.

`index.html` = **branche de travail 2.0** (maintenue par une autre IA, avec autosave) — jouable directement en ligne. Les versions stables restent les fichiers `neon-state v1.X` ci-dessus ; la dernière est **v1.7**.

## 📥 Versions (la plus récente en haut)

| Version | Fichier | Contenu |
|---|---|---|
| **v1.7 (actuelle)** | [`neon-state v1.7`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.7) | v1.6 + les 10 idées 2.0 : garage (ranger/sortir/réparer X·G), dégâts véhicules, commerces (E), livraisons chronométrées, poursuites 4-5 étoiles, réputations faction avec réductions, PNJ de nuit + IA allégée, intérieur de planque, menu pause/options (Échap, preset Mac), multijoueur durci |
| v1.6 | [`neon-state v1.6`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.6) | v1.5 + sauvegardes schéma v2 validées (ChatGPT) + autosave silencieux avec anti double-save |
| v1.5 | [`neon-state v1.5`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.5) | v1.4 + policiers avec vrai corps et vraie voiture de police (gyro rouge/bleu), tirs de police raisonnables, voitures moins rapides |
| v1.4 | [`neon-state v1.4`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.4) | v1.3 + bâtiments réalistes (palettes par quartier, podiums, tours à retrait, fenêtres par teinte), passages piétons aux sorties d'intersection + lignes d'arrêt, vitesses PNJ réalistes, voiture toujours retrouvable (marqueur minimap + retour à la planque) |
| v1.3 | [`neon-state v1.3`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.3) | v1.2 + visée épaule (viseur centre, perso à gauche), cheveux longs Lucia, routes plus larges, bâtiments plus grands, PNJ plus nombreux, police renforcée |
| v1.2 | [`neon-state v1.2`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.2) | Multijoueur in-game 🌐 + histoire 5 actes (Jason « Le Fauve » & Lucia « Le Fantôme ») + fix conduite |
| v1.1 (archive) | [`neon-state v1.1`](https://github.com/Frixuuu/neon-state/blob/main/neon-state%20v1.1) | Multijoueur in-game 🌐 (avant l'histoire) |
| v1 (archive) | [`Neon state v1`](https://github.com/Frixuuu/neon-state/blob/main/Neon%20state%20v1) | Première version solo |

## 🤖 Version Godot 4 (nouveau !)

Le jeu existe maintenant en **vrai projet Godot** (dossier `godot/`) — plus puissant, plus fluide, et exportable en app native.

**v0.3 « ×15 réalisme »** : ~5 000 fenêtres individuelles allumées/éteintes (MultiMesh), étoiles dans le ciel de crépuscule, feux tricolores qui cyclent aux carrefours, néons qui clignotent, 14 voitures garées avec collisions, piétons humanoïdes (torse/tête/bras/jambes) avec vraie animation de marche, joueur humanoïde animé, peinture métallisée + pare-brises + enjoliveurs sur les voitures, trafic recentré sur la voie et piétons déplacés sur les trottoirs.

### Comment l'ouvrir
1. Sur GitHub : bouton vert **Code → Download ZIP** → extrais le ZIP
2. Ouvre **Godot 4** → **Importer** → sélectionne le dossier `godot` (celui qui contient `project.godot`)
3. Une fois le projet ouvert : appuie sur **▶️** (ou F5)

### Contrôles Godot
- **ZQSD / WASD** : bouger (à pied et en voiture) — **Maj** : sprinter
- **Souris** : caméra — **Clic gauche** : tirer — **F** : entrer/sortir du véhicule
- **Échap** : libérer/capturer la souris

## 🎮 Comment jouer

1. Télécharge le fichier de la dernière version (bouton *Raw* ou ⬇️)
2. Renomme-le en `neon-state v1.6.html` (l'extension `.html` est nécessaire)
3. Double-clique : ça s'ouvre dans le navigateur (connexion internet requise)

## 🕹️ Contrôles

- **ZQSD / WASD** : se déplacer — **Maj** : sprinter
- **Souris** : regarder — **A ou Clic droit** : viser — **Clic gauche** : tirer
- **1-4** : changer d'arme — **Tab** : switcher entre Jason et Lucia
- **F** : entrer/sortir/voler une voiture — **E** : interagir
- **K** : sauvegarder — **M** : météo — **🌐** : multijoueur (héberger/rejoindre)
- **Échap** : pause + options (volume, sensibilité, qualité « Mac modeste »)
- **X / G** : ranger / sortir ou réparer au garage (plateforme bleue) — **E** : acheter en boutique, entrer dans la planque, lancer une livraison (pastille orange)
