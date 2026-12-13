# MINDORA

Application Flutter d'organisation des études, réalisée dans le cadre du cours **Développement d'applications** (2e année, Techniques des systèmes informatiques).

**Étudiante :** Salma Baali

## Objectif

MINDORA aide un étudiant à organiser ses cours, ses travaux, ses sessions d'étude et ses objectifs de la semaine, au même endroit. L'application est basée sur le prototype Figma réalisé à l'atelier 3.

## Fonctionnalités

- Connexion et inscription
- Accueil : tâches du jour, progression de la semaine, prochain cours
- Cours : liste, recherche, ajout, modification, suppression, détail
- Travaux : liste avec filtres, ajout, modification, suppression, marquer terminé
- Calendrier : vue du mois et sessions d'étude planifiées
- Planifier une session : formulaire (cours, date, heure, durée, objectif)
- Mode étude : minuteur de 25 minutes (méthode Pomodoro)
- Objectifs : ajout, cocher, suppression, progression calculée
- Profil : statistiques, modification du profil, déconnexion

## Interfaces

| # | Écran | Fichier |
|---|-------|---------|
| 1 | Accueil | `ecran_accueil.dart` |
| 2 | Mes cours | `ecran_cours.dart` |
| 3 | Calendrier | `ecran_calendrier.dart` |
| 4 | Profil | `ecran_profil.dart` |
| 5 | Détail du cours | `ecran_detail_cours.dart` |
| 6 | Planifier une session | `ecran_planifier_session.dart` |
| 7 | Mode étude | `ecran_mode_etude.dart` |
| 8 | Mes objectifs | `ecran_objectifs.dart` |
| 9 | Mes travaux | `ecran_travaux.dart` |
| 10 | Détail du travail | `ecran_detail_travail.dart` |

Écrans supplémentaires : connexion, inscription, formulaire de cours, formulaire de travail, modification du profil.

## Structure du projet

```text
lib/
├── main.dart                 # Point d'entrée de l'application
├── models/                   # Classes : Cours, Travail, Session, Objectif, Utilisateur
├── services/
│   └── stockage_service.dart # Sauvegarde et chargement des données
├── screens/                  # Écrans de l'application
├── widgets/                  # Widgets réutilisables (Carte, BarreProgression)
└── theme/                    # Couleurs et thème de l'application
```

## Gestion des données

Les données sont enregistrées localement avec le paquet **shared_preferences**. Chaque liste (cours, travaux, sessions, objectifs) est transformée en JSON avec `toMap()` et `jsonEncode`, puis relue avec `jsonDecode` et `fromMap()`. Des données d'exemple sont créées au premier lancement.

## Lancer le projet

```bash
flutter pub get
flutter run -d chrome
```

Plateforme testée : **Web (Chrome)**.