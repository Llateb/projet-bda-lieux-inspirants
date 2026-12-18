# Les lieux inspirants de l'enseignement supérieur

Projet du cours « Bases de données avancées », Master 1 D3S, Université Paris Nanterre (décembre 2026).

## La question

Comment les établissements d'enseignement supérieur développent-ils leurs espaces innovants (Fablabs, Learning Labs, coworking, salles de pédagogie active), selon leurs usages, leurs capacités d'accueil et leurs modes de financement ?

## Les données

Le jeu de données public « Les lieux inspirants de l'Enseignement supérieur », publié sur [data.gouv.fr](https://www.data.gouv.fr/).

En chiffres : 308 espaces innovants, 25 395 places d'accueil, 10 tables MySQL, 53 requêtes SQL.

## Ce qu'on a fait

1. Nettoyage des données et construction d'un modèle relationnel.
2. Création de la base `projet_bda` sous MySQL 8.0 (MySQL Workbench).
3. 53 requêtes SQL commentées : jointures, agrégations, sous-requêtes, CTE, vues…
4. Une partie Python (pandas, matplotlib, SQLAlchemy) pour interroger la base et tracer des graphiques.

## Fichiers

| Fichier | Contenu |
|---|---|
| `Rapport.pdf` | Le rapport du projet |
| `Presentation_journal_de_bord.pptx` | La présentation : étapes, difficultés et enseignements |
| `sql_python/01_script_tables.sql` | Création des tables |
| `sql_python/02_donnees.sql` | Insertion des données |
| `sql_python/03_requetes.sql` | Les 53 requêtes |
| `sql_python/04_analyse_python.py` | Analyse et graphiques en Python |


## Lancer le projet

1. Dans MySQL Workbench, exécuter `01_script_tables.sql` puis `02_donnees.sql`.
2. Exécuter les requêtes de `03_requetes.sql`.
3. Pour la partie Python :

```bash
pip3 install pandas matplotlib sqlalchemy pymysql cryptography
python3 sql_python/04_analyse_python.py
```

Le mot de passe MySQL est demandé dans le terminal (il n'est pas écrit dans le code).

## L'équipe

Projet réalisé en binôme avec Marthe.
