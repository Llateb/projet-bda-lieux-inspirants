-- Projet BD : les lieux inspirants de l'enseignement supérieur
-- Lilou LATEB et Marthe, M1 D3S, Nanterre
-- Toutes nos requêtes, numérotées de 1 à 53, à lancer après la création et le remplissage des tables.
-- Requêtes 1 à 25 : Marthe (partie IV et agrégats). Requêtes 26 à 53 : Lilou (requêtes avancées).
-- Rappel : `usage` est un mot réservé, et `type` / `source de financement` ont besoin de backquotes.

SET NAMES utf8mb4;
USE projet_bda;


-- PARTIE IV : REQUÊTES SIMPLES, JOINTURES ET SOUS-REQUÊTES

-- 1. Tous les établissements
-- Résultat attendu : 69 lignes.
SELECT *
FROM Etablissement;

-- 2. Les bâtiments d'une région, ici l'Île-de-France
-- Résultat attendu : 15 bâtiments.
SELECT nom_batiment, ville
FROM Batiment
WHERE region = 'Île-de-France';

-- 3. Les espaces ouverts après 2020
-- Résultat attendu : 75 espaces, ouverts entre 2021 et 2024.
SELECT nom_espace, `année_ouverture`
FROM Espace
WHERE `année_ouverture` > 2020;

-- 4. Les espaces d'un bâtiment donné (BAT001, le Bâtiment F du campus Valrose à Nice)
-- Résultat attendu : 1 espace, Pédago lab - Salle Le Saint.
SELECT nom_espace
FROM Espace
WHERE ref_batiment = 'BAT001';

-- 5. Chaque espace avec son bâtiment
-- Résultat attendu : 308 lignes, une par espace.
SELECT e.nom_espace,
       b.nom_batiment
FROM Espace e
JOIN Batiment b
ON e.ref_batiment = b.id_batiment;

-- 6. Chaque espace avec son établissement (on passe par Batiment, qui fait le lien)
-- Résultat attendu : 308 lignes.
SELECT e.nom_espace,
       et.nom
FROM Espace e
JOIN Batiment b
ON e.ref_batiment = b.id_batiment
JOIN Etablissement et
ON b.ref_etablissement = et.id_etablissement;

-- 7. Surface et capacité de chaque espace
-- Résultat attendu : 308 lignes.
SELECT e.nom_espace,
       c.surface_total,
       c.capacite_accueil
FROM Espace e
JOIN Caracteristiques c
ON e.id_espace = c.ref_espace;

-- 8. Les sources de financement de chaque espace, via la table de liaison
-- Résultat attendu : 467 lignes (un espace revient une fois par source).
SELECT e.nom_espace,
       f.`source de financement`
FROM Espace e
JOIN espace_financement ef
ON e.id_espace = ef.ref_espace
JOIN Financement f
ON ef.ref_financement = f.id_financement;

-- 9. Les espaces qui accueillent plus de monde que la moyenne (environ 82,5 places)
-- Résultat attendu : 65 espaces.
SELECT nom_espace
FROM Espace e
JOIN Caracteristiques c
ON e.id_espace = c.ref_espace
WHERE c.capacite_accueil >
(
SELECT AVG(capacite_accueil)
FROM Caracteristiques
);

-- 10. Les espaces qui ont plus d'une source de financement
-- Résultat attendu : 123 espaces.
SELECT nom_espace
FROM Espace
WHERE id_espace IN
(
SELECT ref_espace
FROM espace_financement
GROUP BY ref_espace
HAVING COUNT(*) > 1
);

-- 11. Les établissements qui ont plus de 5 espaces
-- Résultat attendu : 18 établissements.
SELECT nom
FROM Etablissement
WHERE id_etablissement IN
(
SELECT b.ref_etablissement
FROM Batiment b
JOIN Espace e
ON b.id_batiment = e.ref_batiment
GROUP BY b.ref_etablissement
HAVING COUNT(*) > 5
);

-- 12. Les espaces qui ont reçu au moins une distinction
-- La table Distinction garde aussi les espaces non distingués (« Non ») : sans le filtre,
-- on récupérait les 308 espaces.
-- Résultat attendu : 152 espaces.
SELECT nom_espace
FROM Espace
WHERE id_espace IN
(
SELECT ref_espace
FROM Distinction
WHERE distinction_recue = 'Oui'
);


-- PARTIE IV (suite) : AJOUTS ET MISES À JOUR
-- Les requêtes 13 à 15 sont faites dans une transaction annulée à la fin (ROLLBACK) :
-- on voit les changements, puis la base revient à son état de départ, donc la suite
-- du script porte sur les vraies données et on peut le relancer sans erreur.

-- 13. Ajout d'un nouvel usage, « Innovation », et rattachement à l'espace 54icP
-- L'usage doit exister avant d'être rattaché : c'est la clé étrangère qui l'impose.
-- Résultat attendu : 1 ligne ajoutée dans usage, 1 dans usage_espace.
START TRANSACTION;

INSERT INTO `usage`
VALUES ('USG999','Innovation');

INSERT INTO usage_espace (ref_espace, ref_usage)
VALUES ('54icP', 'USG999');

-- 14. Modification d'une capacité : l'espace 54icP passe de 20 à 120 places
-- (au départ on visait 'ESP001', mais cet identifiant n'existe pas : 0 ligne modifiée)
-- Résultat attendu : 1 ligne modifiée.
UPDATE Caracteristiques
SET capacite_accueil = 120
WHERE ref_espace = '54icP';

-- 15. Changement de région du bâtiment BAT001, puis vérification et annulation de 13 à 15
-- Résultat attendu : 1 ligne modifiée ; le premier SELECT montre 120 places, la Normandie
-- et l'usage Innovation ; après le ROLLBACK, on retrouve 20 places, Provence-Alpes-Côte d'Azur
-- et plus d'usage Innovation (0 ligne).
UPDATE Batiment
SET region = 'Normandie'
WHERE id_batiment = 'BAT001';

SELECT c.capacite_accueil, b.region,
       (SELECT COUNT(*) FROM `usage` WHERE id_usage = 'USG999') AS usage_innovation
FROM Caracteristiques c
JOIN Espace e   ON e.id_espace = c.ref_espace
JOIN Batiment b ON b.id_batiment = e.ref_batiment
WHERE c.ref_espace = '54icP';

ROLLBACK;

SELECT c.capacite_accueil, b.region,
       (SELECT COUNT(*) FROM `usage` WHERE id_usage = 'USG999') AS usage_innovation
FROM Caracteristiques c
JOIN Espace e   ON e.id_espace = c.ref_espace
JOIN Batiment b ON b.id_batiment = e.ref_batiment
WHERE c.ref_espace = '54icP';


-- PARTIE V : REQUÊTES D'AGRÉGATION

-- 16. Nombre d'espaces
-- Résultat attendu : 308.
SELECT COUNT(*)
FROM Espace;

-- 17. Nombre de bâtiments
-- Résultat attendu : 150.
SELECT COUNT(*)
FROM Batiment;

-- 18. Surface moyenne d'un espace
-- Résultat attendu : environ 416,7 m² (tirée vers le haut par quelques très grands espaces).
SELECT AVG(surface_total)
FROM Caracteristiques;

-- 19. Capacité d'accueil moyenne
-- Résultat attendu : environ 82,5 places.
SELECT AVG(capacite_accueil)
FROM Caracteristiques;

-- 20. Nombre de bâtiments par région
-- Résultat attendu : 14 régions, le Grand Est en tête avec 25 bâtiments.
SELECT region, COUNT(*)
FROM Batiment
GROUP BY region;

-- 21. Nombre d'espaces par bâtiment
-- Résultat attendu : 150 lignes ; BAT016 contient le plus d'espaces (15).
SELECT ref_batiment, COUNT(*)
FROM Espace
GROUP BY ref_batiment;

-- 22. Nombre d'espaces financés par chaque source
-- Résultat attendu : 9 sources, les ressources propres très loin devant (169 espaces).
SELECT f.`source de financement`,
       COUNT(*)
FROM Financement f
JOIN espace_financement ef
ON f.id_financement = ef.ref_financement
GROUP BY f.`source de financement`;

-- 23. Nombre d'espaces par usage
-- Résultat attendu : 21 usages, « Collaborer » en tête (166 espaces).
SELECT u.nom_usage,
       COUNT(*)
FROM `usage` u
JOIN usage_espace ue
ON u.id_usage = ue.ref_usage
GROUP BY u.nom_usage;

-- 24. Capacité moyenne des espaces par région
-- Résultat attendu : 14 régions ; la Nouvelle-Aquitaine a la moyenne la plus haute
-- (513,6 places) à cause de deux espaces énormes.
SELECT b.region,
       AVG(c.capacite_accueil)
FROM Batiment b
JOIN Espace e
ON b.id_batiment = e.ref_batiment
JOIN Caracteristiques c
ON e.id_espace = c.ref_espace
GROUP BY b.region;

-- 25. Nombre de bâtiments par ville
-- Résultat attendu : 70 villes, Strasbourg en tête avec 7 bâtiments.
SELECT b.ville,
       COUNT(*)
FROM Batiment b
GROUP BY b.ville;


-- REQUÊTES AVANCÉES (26 à 53) : requêtes composées, vues, CTE, jointures externes,
-- fonctions de domaines, optimisation et droits d'accès.
-- INTERSECT et EXCEPT (n°27 et 28) demandent MySQL 8.0.31 ou plus.
-- Les index de la requête 49 sont supprimés à la fin, pour pouvoir relancer le script.

-- 26. Les villes qui ont un Fablab ou un espace labellisé (UNION enlève les doublons)
-- Résultat attendu : 30 villes.
SELECT b.ville
FROM Espace e
JOIN Batiment b ON e.ref_batiment = b.id_batiment
WHERE e.`type` = 'Espace d''un Fablab'
UNION
SELECT b.ville
FROM Distinction d
JOIN Espace e   ON d.ref_espace = e.id_espace
JOIN Batiment b ON e.ref_batiment = b.id_batiment
WHERE d.nom_distinction = 'label'
ORDER BY ville;

-- 27. Les espaces financés à la fois par l'État et par l'Europe (INTERSECT)
-- Résultat attendu : 12 espaces.
SELECT ef.ref_espace
FROM espace_financement ef
JOIN Financement f ON ef.ref_financement = f.id_financement
WHERE f.`source de financement` = 'Financement État'
INTERSECT
SELECT ef.ref_espace
FROM espace_financement ef
JOIN Financement f ON ef.ref_financement = f.id_financement
WHERE f.`source de financement` = 'Financement européen';

-- 28. Les établissements qui ont des espaces informels mais aucun formel (EXCEPT)
-- Résultat attendu : 14 établissements, dont le CROUS de l'Académie de Nantes.
SELECT et.nom
FROM Espace e
JOIN Batiment b       ON e.ref_batiment = b.id_batiment
JOIN Etablissement et ON b.ref_etablissement = et.id_etablissement
WHERE e.categorie = 'Espace d''apprentissage informel'
EXCEPT
SELECT et.nom
FROM Espace e
JOIN Batiment b       ON e.ref_batiment = b.id_batiment
JOIN Etablissement et ON b.ref_etablissement = et.id_etablissement
WHERE e.categorie = 'Espace d''apprentissage formel';

-- 29. Les espaces plus grands que tous ceux d'Île-de-France (> ALL)
-- Le plus grand espace francilien fait 350 places.
-- Résultat attendu : 9 espaces.
SELECT e.nom_espace, c.capacite_accueil
FROM Espace e
JOIN Caracteristiques c ON c.ref_espace = e.id_espace
WHERE c.capacite_accueil > ALL (
        SELECT c2.capacite_accueil
        FROM Caracteristiques c2
        JOIN Espace e2   ON c2.ref_espace = e2.id_espace
        JOIN Batiment b2 ON e2.ref_batiment = b2.id_batiment
        WHERE b2.region = 'Île-de-France')
ORDER BY c.capacite_accueil DESC;

-- 30. Les établissements qui ont au moins un Fablab (EXISTS, sous-requête corrélée)
-- Résultat attendu : 17 établissements.
SELECT et.nom, et.academie
FROM Etablissement et
WHERE EXISTS (SELECT 1
              FROM Espace e
              JOIN Batiment b ON e.ref_batiment = b.id_batiment
              WHERE b.ref_etablissement = et.id_etablissement
                AND e.`type` = 'Espace d''un Fablab')
ORDER BY et.nom;


-- PARTIE VI : REQUÊTES AVANCÉES (vues, CTE, jointures externes, fonctions)

-- 31. Vue v_espace_complet : tout ce qu'on sait d'un espace, sans refaire 4 jointures à chaque fois
-- Les alias simplifient les noms avec accent ou backquotes. LEFT JOIN sur Couts
-- pour garder les espaces sans coût.
-- Résultat attendu : la vue est créée et contient 308 lignes.
CREATE OR REPLACE VIEW v_espace_complet AS
SELECT e.id_espace, e.nom_espace, e.categorie,
       e.`type` AS type_espace, e.année_ouverture AS annee_ouverture,
       e.origine_batiment,
       c.surface_total, c.capacite_accueil, c.nb_heures_ouverture,
       b.nom_batiment, b.ville, b.region,
       et.nom AS etablissement, et.academie,
       co.cout_amenagement, co.creation_recette
FROM Espace e
JOIN Caracteristiques c ON c.ref_espace = e.id_espace
JOIN Batiment b         ON e.ref_batiment = b.id_batiment
JOIN Etablissement et   ON b.ref_etablissement = et.id_etablissement
LEFT JOIN Couts co      ON co.ref_espace = e.id_espace;

SELECT COUNT(*) AS nb_lignes_vue FROM v_espace_complet;

-- 32. Les 10 aménagements les plus chers, en interrogeant la vue comme une table
-- Résultat attendu : 10 lignes, avec (S)pace' Campus à Pessac (15 M€) puis BU La Ruche à Poitiers (12,9 M€).
SELECT nom_espace, ville, region, cout_amenagement
FROM v_espace_complet
WHERE cout_amenagement IS NOT NULL
ORDER BY cout_amenagement DESC
LIMIT 10;

-- 33. Une vue de synthèse par établissement, puis ceux qui dépassent la capacité moyenne
-- Résultat attendu : 18 établissements, l'Université de Pau en tête (2 546 places).
CREATE OR REPLACE VIEW v_stats_etablissement AS
SELECT etablissement,
       COUNT(*)              AS nb_espaces,
       SUM(capacite_accueil) AS capacite_totale,
       SUM(surface_total)    AS surface_totale_m2
FROM v_espace_complet
GROUP BY etablissement;

SELECT etablissement, nb_espaces, capacite_totale
FROM v_stats_etablissement
WHERE capacite_totale > (SELECT AVG(capacite_totale) FROM v_stats_etablissement)
ORDER BY capacite_totale DESC;

-- 34. Les régions au-dessus de la capacité moyenne des régions
-- La CTE sert deux fois : pour calculer la moyenne, puis pour comparer (comme l'exemple du cours 4).
-- Résultat attendu : 6 régions, la Nouvelle-Aquitaine en tête (5 136 places).
WITH CapaciteParRegion AS (
    SELECT region, SUM(capacite_accueil) AS capacite_totale
    FROM v_espace_complet
    GROUP BY region
)
SELECT region, capacite_totale
FROM CapaciteParRegion
WHERE capacite_totale > (SELECT AVG(capacite_totale) FROM CapaciteParRegion)
ORDER BY capacite_totale DESC;

-- 35. Dans chaque région, la part des espaces financés (au moins en partie) sur ressources propres
-- Deux CTE à la suite : une compte tous les espaces, l'autre ceux en ressources propres.
-- Résultat attendu : 14 régions ; la Polynésie est à 100 % mais avec un seul espace,
-- et parmi les grandes régions c'est le Grand Est qui mène (76,3 %).
WITH EspacesParRegion AS (
    SELECT region, COUNT(*) AS nb_espaces
    FROM v_espace_complet
    GROUP BY region
),
RessourcesPropres AS (
    SELECT v.region, COUNT(*) AS nb_ressources_propres
    FROM v_espace_complet v
    JOIN espace_financement ef ON v.id_espace = ef.ref_espace
    JOIN Financement f         ON ef.ref_financement = f.id_financement
    WHERE f.`source de financement` = 'Ressources propres'
    GROUP BY v.region
)
SELECT ep.region, ep.nb_espaces,
       IFNULL(rp.nb_ressources_propres, 0) AS nb_ressources_propres,
       ROUND(IFNULL(rp.nb_ressources_propres, 0) * 100 / ep.nb_espaces, 1) AS part_pct
FROM EspacesParRegion ep
LEFT JOIN RessourcesPropres rp ON ep.region = rp.region
ORDER BY part_pct DESC;

-- 36. Les ouvertures de 2004 à 2024, y compris les années où rien n'a ouvert, avec le cumul
-- La CTE récursive fabrique la liste des années, le LEFT JOIN compte les espaces.
-- Résultat attendu : 21 lignes, rien en 2005, 2006 et 2010, un pic en 2018 (59), cumul final 308.
WITH RECURSIVE Annees AS (
    SELECT 2004 AS annee
    UNION ALL
    SELECT annee + 1 FROM Annees WHERE annee < 2024
)
SELECT a.annee,
       COUNT(e.id_espace) AS nb_ouvertures,
       (SELECT COUNT(*) FROM Espace e2
        WHERE e2.année_ouverture <= a.annee) AS cumul_espaces
FROM Annees a
LEFT JOIN Espace e ON e.année_ouverture = a.annee
GROUP BY a.annee
ORDER BY a.annee;

-- 37. Les espaces sans aucune source de financement renseignée (LEFT JOIN + IS NULL)
-- Avec un JOIN normal, ils disparaîtraient du résultat.
-- Résultat attendu : 83 espaces.
SELECT e.id_espace, e.nom_espace, e.categorie
FROM Espace e
LEFT JOIN espace_financement ef ON ef.ref_espace = e.id_espace
WHERE ef.ref_espace IS NULL
ORDER BY e.nom_espace;

-- 38. La part d'espaces distingués, chez les formels et chez les informels
-- Le filtre 'Oui' est dans le ON et pas dans le WHERE, pour garder tous les espaces.
-- Résultat attendu : 54,5 % des formels (115 sur 211) contre 38,1 % des informels (37 sur 97).
SELECT e.categorie,
       COUNT(DISTINCT e.id_espace)  AS nb_espaces,
       COUNT(DISTINCT d.ref_espace) AS nb_espaces_distingues,
       ROUND(COUNT(DISTINCT d.ref_espace) * 100 / COUNT(DISTINCT e.id_espace), 1) AS part_pct
FROM Espace e
LEFT JOIN Distinction d ON d.ref_espace = e.id_espace AND d.distinction_recue = 'Oui'
GROUP BY e.categorie;

-- 39. Tous les établissements avec leur nombre de bâtiments (RIGHT JOIN)
-- Résultat attendu : 69 lignes, l'Université de Strasbourg en tête (11 bâtiments).
-- Aucun établissement n'est à 0 : le RIGHT JOIN nous le confirme.
SELECT et.nom, et.academie, COUNT(b.id_batiment) AS nb_batiments
FROM Batiment b
RIGHT JOIN Etablissement et ON b.ref_etablissement = et.id_etablissement
GROUP BY et.id_etablissement, et.nom, et.academie
ORDER BY nb_batiments DESC, et.nom;

-- 40. Une petite phrase pour chaque espace ouvert depuis au moins 10 ans
-- CONCAT pour la phrase, UPPER pour la ville, YEAR(CURDATE()) pour calculer l'âge.
-- Résultat attendu : 87 espaces en 2026 (ce nombre bouge avec la date du jour).
SELECT CONCAT('L''espace « ', nom_espace, ' » (', UPPER(ville),
              ') a ouvert en ', annee_ouverture) AS fiche,
       YEAR(CURDATE()) - annee_ouverture AS anciennete_ans
FROM v_espace_complet
WHERE annee_ouverture <= YEAR(CURDATE()) - 10
ORDER BY anciennete_ans DESC;

-- 41. La modalité d'accueil principale de chaque espace
-- Certaines cases contiennent deux valeurs séparées par une virgule : LEFT + LOCATE gardent la première.
-- Résultat attendu : Sur réservation (137), En libre accès (129), NULL (24), Sur inscription (18).
SELECT IF(LOCATE(',', modalite_accueil) > 0,
          LEFT(modalite_accueil, LOCATE(',', modalite_accueil) - 1),
          modalite_accueil) AS premiere_modalite,
       COUNT(*) AS nb_espaces
FROM Caracteristiques
GROUP BY premiere_modalite
ORDER BY nb_espaces DESC;

-- 42. Petits, moyens et grands espaces (CASE), avec la surface par place (ROUND)
-- Résultat attendu : 124 petits, 128 moyens, 56 grands, environ 5 m² par place partout.
SELECT CASE
           WHEN capacite_accueil < 30  THEN '1. petit (< 30 places)'
           WHEN capacite_accueil < 100 THEN '2. moyen (30 à 99 places)'
           ELSE '3. grand (100 places et plus)'
       END AS taille,
       COUNT(*) AS nb_espaces,
       ROUND(SUM(surface_total) / SUM(capacite_accueil), 1) AS m2_par_place
FROM Caracteristiques
GROUP BY taille
ORDER BY taille;

-- 43. Le plus grand espace de chaque région
-- RANK() OVER n'est pas dans le cours : il classe les espaces par région sans les regrouper.
-- Résultat attendu : 14 lignes, la « Zone entrepreunariale » des Hauts-de-France en tête (2 000 places).
WITH Classement AS (
    SELECT region, nom_espace, capacite_accueil,
           RANK() OVER (PARTITION BY region ORDER BY capacite_accueil DESC) AS rang
    FROM v_espace_complet
)
SELECT region, nom_espace, capacite_accueil
FROM Classement
WHERE rang = 1
ORDER BY capacite_accueil DESC;


-- PARTIE VII : OPTIMISATION (cours 6)
-- Dans EXPLAIN on regarde surtout type (ALL = toute la table est lue), key et rows.
-- La base est petite, donc les temps comptent moins que le plan d'exécution.

-- 44. Le plan de la requête 24 (capacité moyenne par région), avec un tri en plus
-- Résultat attendu : Batiment lue en entier (ALL, 150 lignes), Espace via sa clé
-- étrangère (ref), Caracteristiques via sa clé primaire (eq_ref). Le tri sur la moyenne
-- donne « Using temporary; Using filesort », on ne peut pas l'éviter. Rien à optimiser.
EXPLAIN
SELECT b.region,
       ROUND(AVG(c.capacite_accueil), 1) AS capacite_moyenne
FROM Batiment b
JOIN Espace e
ON b.id_batiment = e.ref_batiment
JOIN Caracteristiques c
ON e.id_espace = c.ref_espace
GROUP BY b.region
ORDER BY capacite_moyenne DESC;

-- 45. Le plan de la requête 30 (EXISTS)
-- Résultat attendu : la sous-requête est MATERIALIZED, donc calculée une seule fois.
-- Espace y est lue en entier (308 lignes) parce que `type` n'a pas d'index.
EXPLAIN
SELECT et.nom, et.academie
FROM Etablissement et
WHERE EXISTS (SELECT 1
              FROM Espace e
              JOIN Batiment b ON e.ref_batiment = b.id_batiment
              WHERE b.ref_etablissement = et.id_etablissement
                AND e.`type` = 'Espace d''un Fablab')
ORDER BY et.nom;

-- 46. Les espaces au-dessus de la moyenne de leur région, version sous-requête corrélée
-- La moyenne est recalculée pour chacun des 308 espaces (loops=308).
-- Résultat attendu : 90 espaces, environ 28 ms chez nous.
EXPLAIN ANALYZE
SELECT e.nom_espace, c.capacite_accueil
FROM Espace e
JOIN Caracteristiques c ON c.ref_espace = e.id_espace
JOIN Batiment b         ON e.ref_batiment = b.id_batiment
WHERE c.capacite_accueil > (
        SELECT AVG(c2.capacite_accueil)
        FROM Caracteristiques c2
        JOIN Espace e2   ON c2.ref_espace = e2.id_espace
        JOIN Batiment b2 ON e2.ref_batiment = b2.id_batiment
        WHERE b2.region = b.region);

-- 47. La même chose réécrite avec une CTE : chaque moyenne n'est calculée qu'une fois
-- C'est la réécriture « sous-requête corrélée vers jointure » de l'énoncé.
-- Résultat attendu : les mêmes 90 espaces, environ 1,8 ms.
EXPLAIN ANALYZE
WITH MoyenneRegion AS (
    SELECT b.region, AVG(c.capacite_accueil) AS capacite_moyenne
    FROM Caracteristiques c
    JOIN Espace e   ON c.ref_espace = e.id_espace
    JOIN Batiment b ON e.ref_batiment = b.id_batiment
    GROUP BY b.region
)
SELECT e.nom_espace, c.capacite_accueil
FROM Espace e
JOIN Caracteristiques c ON c.ref_espace = e.id_espace
JOIN Batiment b         ON e.ref_batiment = b.id_batiment
JOIN MoyenneRegion m    ON m.region = b.region
WHERE c.capacite_accueil > m.capacite_moyenne;

-- 48. Deux recherches sur des colonnes sans index, avant optimisation
-- Résultat attendu : (a) Espace en ALL, 308 lignes lues ; (b) Batiment en ALL, 150 lignes lues.
EXPLAIN
SELECT b.ville, COUNT(*) AS nb_espaces
FROM Espace e
JOIN Batiment b ON e.ref_batiment = b.id_batiment
WHERE e.année_ouverture >= 2021
GROUP BY b.ville;

EXPLAIN
SELECT b.nom_batiment, e.nom_espace
FROM Batiment b
JOIN Espace e ON e.ref_batiment = b.id_batiment
WHERE b.ville = 'Strasbourg';

-- 49. On crée les deux index
-- On a écrit >= 2021 et pas YEAR(...) : une fonction sur la colonne empêcherait d'utiliser l'index.
-- ANALYZE TABLE (pas vu en cours) met à jour les statistiques, sinon MySQL peut ignorer l'index.
-- Résultat attendu : 2 index créés.
CREATE INDEX idx_espace_annee   ON Espace (année_ouverture);
CREATE INDEX idx_batiment_ville ON Batiment (ville);
ANALYZE TABLE Espace, Batiment;

-- 50. Les mêmes recherches, après les index
-- Résultat attendu : (a) range sur idx_espace_annee, 75 lignes au lieu de 308 ;
-- (b) ref sur idx_batiment_ville, 7 lignes au lieu de 150.
EXPLAIN
SELECT b.ville, COUNT(*) AS nb_espaces
FROM Espace e
JOIN Batiment b ON e.ref_batiment = b.id_batiment
WHERE e.année_ouverture >= 2021
GROUP BY b.ville;

EXPLAIN
SELECT b.nom_batiment, e.nom_espace
FROM Batiment b
JOIN Espace e ON e.ref_batiment = b.id_batiment
WHERE b.ville = 'Strasbourg';

-- 51. Même requête que (a) mais pour 2016 à 2019
-- Résultat attendu : ALL malgré l'index. Le filtre garde 159 espaces sur 308 (52 %),
-- donc MySQL préfère tout lire : un index n'aide que si on écarte la plupart des lignes.
EXPLAIN
SELECT b.ville, COUNT(*) AS nb_espaces
FROM Espace e
JOIN Batiment b ON e.ref_batiment = b.id_batiment
WHERE e.année_ouverture BETWEEN 2016 AND 2019
GROUP BY b.ville;


-- PARTIE VIII : CONTRÔLE DES ACCÈS (cours 5), à lancer en root
-- Les mots de passe sont des exemples.

-- 52. Un rôle en lecture seule et un compte analyste qui le reçoit (moindre privilège)
-- Résultat attendu : SHOW GRANTS affiche USAGE et le rôle lecteur_bda.
DROP USER IF EXISTS 'analyste_bda'@'localhost';
DROP ROLE IF EXISTS 'lecteur_bda';
CREATE ROLE 'lecteur_bda';
GRANT SELECT ON projet_bda.* TO 'lecteur_bda';
CREATE USER 'analyste_bda'@'localhost' IDENTIFIED BY 'Mdp_Analyste_1';
GRANT 'lecteur_bda' TO 'analyste_bda'@'localhost';
SET DEFAULT ROLE 'lecteur_bda' TO 'analyste_bda'@'localhost';
SHOW GRANTS FOR 'analyste_bda'@'localhost';

-- 53. Un compte stagiaire qui peut lire la vue de synthèse, puis on lui retire ce droit
-- Résultat attendu : après le REVOKE, il ne reste plus que USAGE.
DROP USER IF EXISTS 'stagiaire_bda'@'localhost';
CREATE USER 'stagiaire_bda'@'localhost' IDENTIFIED BY 'Mdp_Stagiaire_1';
GRANT SELECT ON projet_bda.v_stats_etablissement TO 'stagiaire_bda'@'localhost';
SHOW GRANTS FOR 'stagiaire_bda'@'localhost';
REVOKE SELECT ON projet_bda.v_stats_etablissement FROM 'stagiaire_bda'@'localhost';
SHOW GRANTS FOR 'stagiaire_bda'@'localhost';

-- Nettoyage : on supprime les deux index de la requête 49,
-- sinon une deuxième exécution du script s'arrête sur « Duplicate key name ».
DROP INDEX idx_espace_annee   ON Espace;
DROP INDEX idx_batiment_ville ON Batiment;
