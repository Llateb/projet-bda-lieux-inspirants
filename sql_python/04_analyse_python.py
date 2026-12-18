"""
Projet BD - Bases de données avancées (M1 D3S, Nanterre)
Lilou LATEB et Marthe
Partie Python (optionnelle) : interroger la base projet_bda depuis Python,
analyser les résultats avec pandas et tracer les graphiques avec matplotlib.

Avant de lancer :
  1. La base projet_bda doit exister : lancer 01_script_tables.sql puis
     02_donnees.sql dans MySQL Workbench (et que le serveur MySQL tourne).
  2. Dans le terminal de VS Code, installer les bibliothèques une seule fois :
         pip3 install pandas matplotlib sqlalchemy pymysql cryptography
  3. Lancer le script : bouton ▶ en haut à droite de VS Code,
     ou dans le terminal :  python3 04_analyse_python.py
     Le mot de passe du compte root de MySQL est demandé dans le terminal.

Les résultats s'affichent dans le terminal et les graphiques sont enregistrés
en PNG dans un dossier « graphiques », à côté de ce fichier.
"""

from getpass import getpass
from pathlib import Path

import matplotlib
matplotlib.use("Agg")  # on enregistre les graphiques sans ouvrir de fenêtre
import matplotlib.pyplot as plt
import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

# --- Paramètres de connexion (les mêmes que dans Workbench) ------------------
HOTE = "localhost"
PORT = 3306
UTILISATEUR = "root"
BASE = "projet_bda"

DOSSIER_GRAPHIQUES = Path(__file__).parent / "graphiques"

# Couleurs des graphiques
BLEU = "#257de0"
BLEU_FONCE = "#0f4a96"
ORANGE = "#f47230"
GRIS = "#666666"


# =============================================================================
# Outils
# =============================================================================

def connexion():
    """Crée la connexion à MySQL. Le mot de passe n'est pas écrit dans le code."""
    mot_de_passe = getpass(f"Mot de passe MySQL du compte {UTILISATEUR} : ")
    url = URL.create(
        "mysql+pymysql",
        username=UTILISATEUR,
        password=mot_de_passe,
        host=HOTE,
        port=PORT,
        database=BASE,
        query={"charset": "utf8mb4"},  # pour les accents
    )
    return create_engine(url)


def lire(moteur, requete, **parametres):
    """Exécute une requête SQL et renvoie le résultat sous forme de tableau pandas."""
    with moteur.connect() as cnx:
        return pd.read_sql(text(requete), cnx, params=parametres)


def afficher(titre, tableau):
    print(f"\n=== {titre} ===")
    print(tableau.to_string(index=False))


def mettre_en_forme(ax, titre, axe_valeurs="y"):
    """Style commun : titre, grille discrète, pas de cadre."""
    ax.set_title(titre, loc="left", fontsize=12, fontweight="bold", color="#191919")
    for cote in ("top", "right", "left"):
        ax.spines[cote].set_visible(False)
    ax.spines["bottom"].set_color("#cccccc")
    ax.tick_params(colors=GRIS, length=0)
    ax.grid(axis=axe_valeurs, color="#e6e6e6", linewidth=0.8)
    ax.set_axisbelow(True)


def enregistrer(fig, nom_fichier):
    DOSSIER_GRAPHIQUES.mkdir(exist_ok=True)
    chemin = DOSSIER_GRAPHIQUES / nom_fichier
    fig.savefig(chemin, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"  -> graphique enregistré : {chemin.name}")


def barres_horizontales(tableau, colonne_nom, colonne_valeur, titre, legende_x, nom_fichier):
    """Barres horizontales triées, la plus grande en haut, valeur au bout de chaque barre."""
    tableau = tableau.sort_values(colonne_valeur)
    fig, ax = plt.subplots(figsize=(8, 0.45 * len(tableau) + 1.2))
    barres = ax.barh(tableau[colonne_nom], tableau[colonne_valeur], color=BLEU, height=0.65)
    ax.bar_label(barres, padding=4, color="#191919", fontsize=9)
    ax.set_xlabel(legende_x, color=GRIS)
    mettre_en_forme(ax, titre, axe_valeurs="x")
    enregistrer(fig, nom_fichier)


# =============================================================================
# Analyses
# =============================================================================

def verifier_la_base(moteur):
    """0. On vérifie que les 10 tables sont bien remplies (mêmes chiffres que le rapport)."""
    tableau = lire(moteur, """
        SELECT 'Etablissement' AS table_sql, COUNT(*) AS nb_lignes FROM Etablissement
        UNION ALL SELECT 'Batiment', COUNT(*) FROM Batiment
        UNION ALL SELECT 'Espace', COUNT(*) FROM Espace
        UNION ALL SELECT 'Caracteristiques', COUNT(*) FROM Caracteristiques
        UNION ALL SELECT 'usage', COUNT(*) FROM `usage`
        UNION ALL SELECT 'usage_espace', COUNT(*) FROM usage_espace
        UNION ALL SELECT 'Financement', COUNT(*) FROM Financement
        UNION ALL SELECT 'espace_financement', COUNT(*) FROM espace_financement
        UNION ALL SELECT 'Couts', COUNT(*) FROM Couts
        UNION ALL SELECT 'Distinction', COUNT(*) FROM Distinction
    """)
    afficher("0. Nombre de lignes par table", tableau)


def ouvertures_par_annee(moteur):
    """1. Ouvertures d'espaces par année, avec le cumul calculé par pandas."""
    tableau = lire(moteur, """
        SELECT `année_ouverture` AS annee, COUNT(*) AS nb_espaces
        FROM Espace
        WHERE `année_ouverture` IS NOT NULL
        GROUP BY `année_ouverture`
        ORDER BY annee
    """)
    tableau["annee"] = tableau["annee"].astype(int)
    tableau["cumul"] = tableau["nb_espaces"].cumsum()
    afficher("1. Ouvertures par année (avec cumul)", tableau)

    annee_record = tableau.loc[tableau["nb_espaces"].idxmax()]
    couleurs = [BLEU_FONCE if a == annee_record["annee"] else BLEU for a in tableau["annee"]]

    fig, ax = plt.subplots(figsize=(9, 4.5))
    ax.bar(tableau["annee"], tableau["nb_espaces"], color=couleurs, width=0.7)
    ax.annotate(f"{int(annee_record['nb_espaces'])} ouvertures en {int(annee_record['annee'])}",
                xy=(annee_record["annee"], annee_record["nb_espaces"]),
                xytext=(0, 6), textcoords="offset points", ha="center",
                fontsize=9, color="#191919")
    ax.set_xticks(range(1995, 2025, 5))
    ax.set_ylabel("Nombre d'espaces ouverts", color=GRIS)
    mettre_en_forme(ax, "Ouvertures d'espaces innovants par année")
    enregistrer(fig, "1_ouvertures_par_annee.png")


def financements(moteur):
    """2. Nombre d'espaces financés par chaque source (via la table de liaison)."""
    tableau = lire(moteur, """
        SELECT f.`source de financement` AS source, COUNT(*) AS nb_espaces
        FROM espace_financement ef
        JOIN Financement f ON f.id_financement = ef.ref_financement
        GROUP BY f.`source de financement`
        ORDER BY nb_espaces DESC
    """)
    afficher("2. Espaces par source de financement", tableau)
    barres_horizontales(tableau, "source", "nb_espaces",
                        "Sources de financement des espaces",
                        "Nombre d'espaces (un espace peut avoir plusieurs sources)",
                        "2_financements.png")


def usages(moteur):
    """3. Les 10 usages les plus proposés."""
    tableau = lire(moteur, """
        SELECT u.nom_usage AS usage_propose, COUNT(*) AS nb_espaces
        FROM usage_espace ue
        JOIN `usage` u ON u.id_usage = ue.ref_usage
        GROUP BY u.nom_usage
        ORDER BY nb_espaces DESC
        LIMIT 10
    """)
    afficher("3. Les 10 usages les plus proposés", tableau)
    barres_horizontales(tableau, "usage_propose", "nb_espaces",
                        "Les 10 usages les plus proposés",
                        "Nombre d'espaces", "3_usages.png")


def capacite_moyenne_et_mediane(moteur):
    """4. Capacité d'accueil par région : moyenne ET médiane.
    MySQL n'a pas de fonction MEDIAN : on récupère les capacités brutes
    et pandas calcule les deux. La médiane résiste aux valeurs extrêmes,
    qui sont une des limites citées dans le rapport."""
    capacites = lire(moteur, """
        SELECT b.region, c.capacite_accueil
        FROM Caracteristiques c
        JOIN Espace e ON e.id_espace = c.ref_espace
        JOIN Batiment b ON b.id_batiment = e.ref_batiment
        WHERE c.capacite_accueil IS NOT NULL
    """)
    print(f"\n=== 4. Capacité d'accueil ({len(capacites)} espaces renseignés) ===")
    print(f"Moyenne : {capacites['capacite_accueil'].mean():.1f} places")
    print(f"Médiane : {capacites['capacite_accueil'].median():.0f} places")

    par_region = (capacites.groupby("region")["capacite_accueil"]
                  .agg(nb_espaces="count", moyenne="mean", mediane="median")
                  .round(1)
                  .sort_values("moyenne")
                  .reset_index())
    afficher("4. Capacité moyenne et médiane par région", par_region.iloc[::-1])

    fig, ax = plt.subplots(figsize=(8.5, 6.5))
    positions = range(len(par_region))
    epaisseur = 0.38
    ax.barh([p + epaisseur / 2 for p in positions], par_region["moyenne"],
            height=epaisseur, color=BLEU, label="Moyenne")
    ax.barh([p - epaisseur / 2 for p in positions], par_region["mediane"],
            height=epaisseur, color=ORANGE, label="Médiane")
    ax.set_yticks(list(positions))
    ax.set_yticklabels(par_region["region"])
    ax.set_xlabel("Places d'accueil par espace", color=GRIS)
    ax.legend(frameon=False, loc="lower right")
    mettre_en_forme(ax, "Capacité d'accueil par région : la moyenne trompe", axe_valeurs="x")
    enregistrer(fig, "4_capacite_moyenne_mediane.png")


def distinctions(moteur):
    """5. Part d'espaces distingués chez les formels et chez les informels.
    Attention au piège du journal de bord : on filtre distinction_recue = 'Oui'."""
    tableau = lire(moteur, """
        SELECT e.categorie,
               COUNT(*) AS nb_espaces,
               SUM(EXISTS (SELECT 1 FROM Distinction d
                           WHERE d.ref_espace = e.id_espace
                             AND d.distinction_recue = 'Oui')) AS nb_distingues
        FROM Espace e
        GROUP BY e.categorie
        ORDER BY e.categorie
    """)
    tableau["nb_distingues"] = tableau["nb_distingues"].astype(int)
    tableau["part_distingues_%"] = (100 * tableau["nb_distingues"] / tableau["nb_espaces"]).round(1)
    afficher("5. Part d'espaces distingués", tableau)

    etiquettes = tableau["categorie"].str.replace("Espace d'apprentissage ", "Espaces ", regex=False) + "s"
    fig, ax = plt.subplots(figsize=(6, 4))
    barres = ax.bar(etiquettes, tableau["part_distingues_%"], color=BLEU, width=0.5)
    ax.bar_label(barres,
                 labels=[f"{p} %\n({d} sur {n})" for p, d, n in
                         zip(tableau["part_distingues_%"], tableau["nb_distingues"], tableau["nb_espaces"])],
                 padding=4, fontsize=9, color="#191919")
    ax.set_ylim(0, 70)
    ax.set_ylabel("Part d'espaces distingués (%)", color=GRIS)
    mettre_en_forme(ax, "Les espaces formels sont plus souvent distingués")
    enregistrer(fig, "5_distinctions.png")


def espaces_d_une_ville(moteur, ville):
    """6. Requête paramétrée : la ville est passée en paramètre (:ville),
    jamais collée dans le texte SQL. C'est ce qui protège contre l'injection SQL."""
    tableau = lire(moteur, """
        SELECT e.nom_espace, e.`type`, b.nom_batiment
        FROM Espace e
        JOIN Batiment b ON b.id_batiment = e.ref_batiment
        WHERE b.ville = :ville
        ORDER BY e.nom_espace
    """, ville=ville)
    afficher(f"6. Espaces de la ville de {ville} ({len(tableau)} espaces)", tableau)


# =============================================================================
# Programme principal
# =============================================================================

if __name__ == "__main__":
    moteur = connexion()
    verifier_la_base(moteur)
    ouvertures_par_annee(moteur)
    financements(moteur)
    usages(moteur)
    capacite_moyenne_et_mediane(moteur)
    distinctions(moteur)
    espaces_d_une_ville(moteur, "Strasbourg")
    print(f"\nTerminé. Les graphiques sont dans : {DOSSIER_GRAPHIQUES}")
