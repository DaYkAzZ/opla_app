# Opla App

Application mobile realisee avec **Flutter** dans le cadre du cours.

## Objectif du projet

Ce projet a pour but de mettre en pratique les notions principales vues en cours Flutter:

- creation d'interfaces avec des widgets
- navigation entre ecrans
- gestion d'etat de base
- organisation d'un projet mobile

Plus concretement, je voulais apprendre a:

- comprendre la logique declarative de Flutter
- bien separer le code entre les differents dossiers
- manipuler les widgets de base pour construire une interface propre
- prendre l'habitude de tester regulierement l'application pendant le developpement

## Fonctionnalites

- interface mobile fluide et moderne
- ecrans organises par fonctionnalite
- navigation entre les pages
- base evolutive pour ajouter de nouvelles fonctionnalites
- lier avec l'api star wars
- animation lros du chargement

## Technologies utilisees

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- Material Design

## Prerequis

- Flutter SDK installe
- un editeur (Cursor, VS Code, Android Studio...)
- un emulateur Android/iOS ou un appareil physique

Verifier l'installation:

```bash
flutter doctor
```

## Installation

1. Cloner le depot:

```bash
git clone <url-du-repo>
cd opla_app
```

2. Installer les dependances:

```bash
flutter pub get
```

## Lancer l'application

```bash
flutter run
```

Pour compiler en mode release:

```bash
flutter build apk
```

## Structure du projet

```text
opla_app/
|- lib/               # Code source principal Flutter
|- assets/            # Images, icones, fonts (si utilise)
|- test/              # Tests unitaires/widget
|- pubspec.yaml       # Configuration du projet et dependances
```

### Detail des dossiers importants

- `lib/main.dart` : point d'entree de l'application
- `lib/` : contient les ecrans, widgets personnalises et la logique metier
- `assets/` : ressources statiques (images, icones, polices)
- `test/` : tests unitaires et tests de widgets
- `pubspec.yaml` : declaration des dependances et des assets

L'idee est de garder un projet lisible:

- separer les pages dans des fichiers differents
- eviter un `main.dart` trop long
- creer des widgets reutilisables quand un bloc d'interface revient souvent

## Retour d'experience (cours Flutter)

Pendant ce projet, j'ai rencontre quelques difficultes, surtout au debut:

- **Syntaxe Dart**: j'ai eu du mal avec certaines syntaxes (constructeurs, parametres nommes, `const`, fleches `=>`, et gestion des parenthese/accolades).
- **Organisation des dossiers**: comprendre ou placer chaque fichier n'etait pas immediat. J'ai appris a mieux structurer `lib/` pour separer les ecrans, les widgets et la logique.
- **Widgets**: la partie widgets allait globalement bien, mais il fallait quand meme du temps pour choisir le bon widget selon le besoin (`Column`, `Row`, `Expanded`, `ListView`, etc.).
- **Documentation et tutoriels**: j'ai consulte quelques tutoriels pour debloquer certains points techniques et confirmer les bonnes pratiques.

Au final, malgre ces difficultes, j'ai plutot bien aime travailler avec Flutter. Le framework est agreable a utiliser, et voir le resultat visuel rapidement motive beaucoup pendant le developpement.

## Commandes utiles

```bash
flutter clean
flutter pub get
flutter test
```

## Ameliorations possibles

- ajouter une gestion d'etat plus avancee (Provider, Riverpod, Bloc)
- ajouter des tests widget supplementaires
- connecter l'application a une API
- ameliorer l'accessibilite et les performances
