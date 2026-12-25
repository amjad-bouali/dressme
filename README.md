# DressMe

Application Android pour gérer son dressing et générer des tenues adaptées à la météo.

Projet universitaire réalisé en équipe de quatre à l'UCLouvain (LEPL1509, printemps 2026).

## Fonctionnalités

- **Dressing** : ajout de vêtements avec photo, catégorie, couleur et conditions météo.
- **Saisie assistée** : catégorie et couleur proposées à partir du nom ou de la photo.
- **Filtres** par catégorie, couleur et météo.
- **Panier à linge** : les vêtements sales sont mis de côté et exclus des tenues proposées.
- **Générateur de tenues** : une tenue est proposée, puis évaluée par l'API Gemini. Après trois refus, un algorithme local choisit des couleurs compatibles.
- **Stockage local** : les vêtements et les photos sont enregistrés sur le téléphone.

## Ma contribution (Amjad Bouali)

- Stockage local des vêtements (JSON) et copie des photos dans l'espace de l'application.
- Gestion des vêtements sales : modèle de données, page de détail et page « Panier à linge ».

## Technologies

Flutter, Dart, Provider, SharedPreferences, API Gemini, API remove.bg, GitLab CI.

## Lancer le projet

Prérequis : Flutter 3.41.5 (version utilisée par l'intégration continue) et Android Studio.

```bash
cd dressing_app
flutter pub get
flutter run
```

L'application fonctionne sans clé, mais les fonctions d'IA et de détourage sont alors désactivées. Pour les activer :

```bash
flutter run --dart-define=GEMINI_API_KEY=votre_cle --dart-define=REMOVE_BG_API_KEY=votre_cle
```

## Limites connues

- Si l'API Gemini n'est pas disponible, la première tenue tirée au hasard est proposée sans vérification des couleurs.
- Les tests automatisés vérifient seulement que le projet compile.

## Note de sécurité

La première version contenait des clés API écrites dans le code. Elles ont été retirées de cette version et sont maintenant fournies au lancement.

Limite connue : une clé passée avec `--dart-define` reste présente dans l'APK et peut en être extraite. Pour une vraie mise en production, les appels aux API devraient passer par un serveur.

## Auteurs

Amjad Bouali, Ramy Mansri, Benoit Marchant et Adrien Mouchart.

## Licence

[MIT](LICENSE)
