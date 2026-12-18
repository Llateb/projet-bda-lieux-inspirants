-- =====================================================================
-- Projet BD, Bases de données avancées (M1 D3S, Nanterre)
-- Lilou LATEB et Marthe
-- Script 1 sur 3 : création de la base projet_bda et de ses 10 tables
-- =====================================================================
-- Version corrigée de notre premier script. Ce qui a changé :
--   * la base s'appelle projet_bda (le nom utilisé dans Workbench) ;
--   * UNIQUE retiré devant PRIMARY KEY : une clé primaire est déjà unique ;
--   * les ALTER TABLE qui agrandissaient les noms sont intégrés au CREATE ;
--   * la table Couts n'est plus supprimée juste après sa création ;
--   * les clés étrangères citent les tables avec la même casse que leur
--     CREATE TABLE (sinon le script échoue sous Linux).
-- Ordre de création : les tables « pères » d'abord, puis les « fils ».
-- =====================================================================

SET NAMES utf8mb4;
DROP DATABASE IF EXISTS projet_bda;
CREATE DATABASE projet_bda
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
USE projet_bda;

CREATE TABLE Etablissement (
    id_etablissement VARCHAR(10) PRIMARY KEY,
    id_de_reference VARCHAR(10),
    nom VARCHAR(255),
    academie VARCHAR(100)
);

CREATE TABLE Batiment (
    id_batiment VARCHAR(10) PRIMARY KEY,
    nom_batiment VARCHAR(500),
    campus VARCHAR(100),
    ville VARCHAR(100),
    region VARCHAR(100),
    ref_etablissement VARCHAR(10),
    CONSTRAINT fk1 FOREIGN KEY (ref_etablissement) REFERENCES Etablissement(id_etablissement)
);

CREATE TABLE Espace (
    id_espace VARCHAR(10) PRIMARY KEY,
    nom_espace VARCHAR(500),
    categorie VARCHAR(100),
    `type` VARCHAR(100),
    année_ouverture YEAR,
    origine_batiment VARCHAR(100),
    ref_batiment VARCHAR(10),
    CONSTRAINT fk2 FOREIGN KEY (ref_batiment) REFERENCES Batiment(id_batiment)
);

-- Lien 1-1 avec Espace : la clé primaire est aussi la clé étrangère.
CREATE TABLE Caracteristiques (
    ref_espace VARCHAR(10) PRIMARY KEY,
    surface_total INT,
    capacite_accueil INT,
    frequentation TEXT,
    pret_monde_exterieur CHAR(3),
    modalite_accueil VARCHAR(100),
    jour_ouverture VARCHAR(100),
    nb_heures_ouverture VARCHAR(100),
    CONSTRAINT fk3 FOREIGN KEY (ref_espace) REFERENCES Espace(id_espace)
);

-- usage est un mot réservé de MySQL : il faut l'écrire entre backquotes.
CREATE TABLE `usage` (
    id_usage VARCHAR(10) PRIMARY KEY,
    nom_usage VARCHAR(100)
);

-- Table de liaison (n,m) : la clé primaire combine les deux clés étrangères.
CREATE TABLE usage_espace (
    ref_espace VARCHAR(10),
    ref_usage VARCHAR(10),
    PRIMARY KEY (ref_espace, ref_usage),
    CONSTRAINT fk4 FOREIGN KEY (ref_espace) REFERENCES Espace(id_espace),
    CONSTRAINT fk5 FOREIGN KEY (ref_usage) REFERENCES `usage`(id_usage)
);

CREATE TABLE Financement (
    id_financement VARCHAR(10) PRIMARY KEY,
    `source de financement` VARCHAR(100)
);

CREATE TABLE espace_financement (
    ref_espace VARCHAR(10),
    ref_financement VARCHAR(10),
    PRIMARY KEY (ref_espace, ref_financement),
    CONSTRAINT fk6 FOREIGN KEY (ref_espace) REFERENCES Espace(id_espace),
    CONSTRAINT fk7 FOREIGN KEY (ref_financement) REFERENCES Financement(id_financement)
);

CREATE TABLE Couts (
    ref_espace VARCHAR(10) PRIMARY KEY,
    cout_amenagement INT NULL,
    creation_recette CHAR(3),
    CONSTRAINT fk8 FOREIGN KEY (ref_espace) REFERENCES Espace(id_espace)
);

CREATE TABLE Distinction (
    id_distinction VARCHAR(10) PRIMARY KEY,
    ref_espace VARCHAR(10),
    nom_distinction VARCHAR(100),
    distinction_recue VARCHAR(100),
    CONSTRAINT fk9 FOREIGN KEY (ref_espace) REFERENCES Espace(id_espace)
);
