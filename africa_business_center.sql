-- AFRICA BUSINESS CENTER — scripts MySQL
-- Remplacer les mots de passe marqueurs avant toute création des comptes.
-- Exécuter les sections 1 à 5 dans l'ordre; les sections 4 et 5 nécessitent un compte administrateur.

-- 1. Création de la base et des tables (objectifs 7 et 8)
CREATE DATABASE IF NOT EXISTS africa_business_center
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE africa_business_center;

CREATE TABLE employe (
    id_employe INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(80) NOT NULL,
    prenom VARCHAR(80) NOT NULL,
    adresse VARCHAR(180) NOT NULL,
    telephone VARCHAR(25) NOT NULL,
    fonction VARCHAR(60) NOT NULL,
    login VARCHAR(60) NOT NULL UNIQUE,
    mot_de_passe_hash VARCHAR(255) NOT NULL,
    actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE client (
    id_client INT AUTO_INCREMENT PRIMARY KEY,
    nom_raison_sociale VARCHAR(140) NOT NULL,
    adresse VARCHAR(180) NOT NULL,
    telephone VARCHAR(25) NOT NULL,
    email VARCHAR(120),
    actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE fournisseur (
    id_fournisseur INT AUTO_INCREMENT PRIMARY KEY,
    nom_raison_sociale VARCHAR(140) NOT NULL,
    adresse VARCHAR(180) NOT NULL,
    telephone VARCHAR(25) NOT NULL,
    email VARCHAR(120),
    actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE produit (
    id_produit INT AUTO_INCREMENT PRIMARY KEY,
    designation VARCHAR(140) NOT NULL,
    description TEXT,
    prix_unitaire DECIMAL(12,2) NOT NULL CHECK (prix_unitaire >= 0),
    quantite_stock INT NOT NULL DEFAULT 0 CHECK (quantite_stock >= 0),
    seuil_alerte INT NOT NULL DEFAULT 5 CHECK (seuil_alerte >= 0),
    actif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE vente (
    id_vente INT AUTO_INCREMENT PRIMARY KEY,
    reference_vente VARCHAR(40) NOT NULL UNIQUE,
    date_vente DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montant_total DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (montant_total >= 0),
    statut ENUM('EN_COURS', 'VALIDEE', 'ANNULEE') NOT NULL DEFAULT 'VALIDEE',
    id_client INT NOT NULL,
    id_employe INT NOT NULL,
    CONSTRAINT fk_vente_client FOREIGN KEY (id_client) REFERENCES client(id_client),
    CONSTRAINT fk_vente_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE ligne_vente (
    id_vente INT NOT NULL,
    id_produit INT NOT NULL,
    quantite_vendue INT NOT NULL CHECK (quantite_vendue > 0),
    prix_unitaire_applique DECIMAL(12,2) NOT NULL CHECK (prix_unitaire_applique >= 0),
    sous_total DECIMAL(12,2) NOT NULL CHECK (sous_total >= 0),
    PRIMARY KEY (id_vente, id_produit),
    CONSTRAINT fk_lv_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente) ON DELETE CASCADE,
    CONSTRAINT fk_lv_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit)
) ENGINE=InnoDB;

CREATE TABLE facture (
    id_facture INT AUTO_INCREMENT PRIMARY KEY,
    reference_facture VARCHAR(40) NOT NULL UNIQUE,
    date_emission DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montant_total DECIMAL(12,2) NOT NULL CHECK (montant_total >= 0),
    montant_paye DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (montant_paye >= 0),
    reste_a_payer DECIMAL(12,2) NOT NULL CHECK (reste_a_payer >= 0),
    statut_paiement ENUM('IMPAYEE', 'PARTIELLEMENT_PAYEE', 'PAYEE') NOT NULL DEFAULT 'IMPAYEE',
    id_vente INT NOT NULL UNIQUE,
    CONSTRAINT fk_facture_vente FOREIGN KEY (id_vente) REFERENCES vente(id_vente)
) ENGINE=InnoDB;

CREATE TABLE paiement (
    id_paiement INT AUTO_INCREMENT PRIMARY KEY,
    reference_paiement VARCHAR(40) NOT NULL UNIQUE,
    date_paiement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    montant_verse DECIMAL(12,2) NOT NULL CHECK (montant_verse > 0),
    mode_paiement ENUM('ESPECES', 'VIREMENT', 'MOBILE_MONEY', 'CHEQUE') NOT NULL DEFAULT 'ESPECES',
    id_facture INT NOT NULL,
    id_employe INT NOT NULL,
    CONSTRAINT fk_paiement_facture FOREIGN KEY (id_facture) REFERENCES facture(id_facture),
    CONSTRAINT fk_paiement_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE approvisionnement (
    id_appro INT AUTO_INCREMENT PRIMARY KEY,
    reference_appro VARCHAR(40) NOT NULL UNIQUE,
    date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_reception DATETIME NULL,
    statut ENUM('COMMANDE', 'RECEPTIONNE', 'ANNULE') NOT NULL DEFAULT 'COMMANDE',
    id_fournisseur INT NOT NULL,
    id_employe INT NOT NULL,
    CONSTRAINT fk_appro_fournisseur FOREIGN KEY (id_fournisseur) REFERENCES fournisseur(id_fournisseur),
    CONSTRAINT fk_appro_employe FOREIGN KEY (id_employe) REFERENCES employe(id_employe)
) ENGINE=InnoDB;

CREATE TABLE ligne_approvisionnement (
    id_appro INT NOT NULL,
    id_produit INT NOT NULL,
    quantite_commandee INT NOT NULL CHECK (quantite_commandee > 0),
    quantite_recue INT NOT NULL DEFAULT 0 CHECK (quantite_recue >= 0),
    prix_achat_unitaire DECIMAL(12,2) NOT NULL CHECK (prix_achat_unitaire >= 0),
    PRIMARY KEY (id_appro, id_produit),
    CONSTRAINT fk_la_appro FOREIGN KEY (id_appro) REFERENCES approvisionnement(id_appro) ON DELETE CASCADE,
    CONSTRAINT fk_la_produit FOREIGN KEY (id_produit) REFERENCES produit(id_produit)
) ENGINE=InnoDB;

-- 2. Exemples de manipulation des données CRUD (objectif 9)
-- 1. INSERTION (Create) : Ajout de produits et d'un client
INSERT INTO produit (designation, description, prix_unitaire, quantite_stock, seuil_alerte)
VALUES ('Ordinateur portable HP ProBook', 'Core i5, 16 Go RAM, 512 Go SSD', 450000.00, 15, 3),
       ('Souris optique sans fil', 'Souris ergonomique USB 2.4 GHz', 6500.00, 40, 10);

INSERT INTO client (nom_raison_sociale, adresse, telephone, email)
VALUES ('Société KoraTech SARL', 'Abomey-Calavi, Bénin', '+229 01 97 00 11 22', 'contact@koratech.bj');

-- 2. CONSULTATION (Read) : Liste des produits actifs en stock
SELECT id_produit, designation, prix_unitaire, quantite_stock
FROM produit
WHERE actif = TRUE;

-- 3. MODIFICATION (Update) : Déduction du stock après vente de 2 ordinateurs
UPDATE produit
SET quantite_stock = quantite_stock - 2
WHERE id_produit = 1 AND quantite_stock >= 2;

-- 4. SUPPRESSION (Delete) : Suppression d'un enregistrement sans historique lié
DELETE FROM client
WHERE id_client = 99 AND actif = FALSE;

-- 3. Requêtes de production des états de gestion (objectif 10)
-- 1. Afficher les cinq produits les plus vendus
SELECT p.id_produit, p.designation, SUM(lv.quantite_vendue) AS quantite_totale_vendue
FROM produit p
JOIN ligne_vente lv ON p.id_produit = lv.id_produit
JOIN vente v ON lv.id_vente = v.id_vente
WHERE v.statut = 'VALIDEE'
GROUP BY p.id_produit, p.designation
ORDER BY quantite_totale_vendue DESC
LIMIT 5;

-- 2. Afficher les clients ayant effectué moins de trois achats
SELECT c.id_client, c.nom_raison_sociale, c.telephone, COUNT(v.id_vente) AS nombre_achats
FROM client c
LEFT JOIN vente v ON c.id_client = v.id_client AND v.statut = 'VALIDEE'
GROUP BY c.id_client, c.nom_raison_sociale, c.telephone
HAVING COUNT(v.id_vente) < 3;

-- 3. Afficher le montant total des ventes par commercial
SELECT e.id_employe, e.nom, e.prenom, COALESCE(SUM(v.montant_total), 0.00) AS montant_total_ventes
FROM employe e
LEFT JOIN vente v ON e.id_employe = v.id_employe AND v.statut = 'VALIDEE'
WHERE e.fonction = 'Commercial'
GROUP BY e.id_employe, e.nom, e.prenom
ORDER BY montant_total_ventes DESC;

-- 4. Afficher les fournisseurs de l'entreprise
SELECT id_fournisseur, nom_raison_sociale, adresse, telephone, email
FROM fournisseur
WHERE actif = TRUE
ORDER BY nom_raison_sociale ASC;

-- 5. Identifier les produits qui n'ont jamais été vendus
SELECT p.id_produit, p.designation, p.quantite_stock
FROM produit p
LEFT JOIN ligne_vente lv ON p.id_produit = lv.id_produit
WHERE lv.id_produit IS NULL;

-- 6. Afficher les factures impayées ou partiellement payées
SELECT f.reference_facture, f.date_emission, c.nom_raison_sociale,
       f.montant_total, f.montant_paye, f.reste_a_payer, f.statut_paiement
FROM facture f
JOIN vente v ON f.id_vente = v.id_vente
JOIN client c ON v.id_client = c.id_client
WHERE f.statut_paiement IN ('IMPAYEE', 'PARTIELLEMENT_PAYEE')
ORDER BY f.date_emission DESC;

-- 7. Calculer le montant total d'un paiement reçu (par facture)
SELECT f.reference_facture, COALESCE(SUM(p.montant_verse), 0.00) AS total_paiement_recu, f.reste_a_payer
FROM facture f
LEFT JOIN paiement p ON f.id_facture = p.id_facture
GROUP BY f.id_facture, f.reference_facture, f.reste_a_payer;

-- 8. Afficher les ventes réalisées entre deux dates
SELECT v.reference_vente, v.date_vente, c.nom_raison_sociale,
       CONCAT(e.prenom, ' ', e.nom) AS commercial, v.montant_total
FROM vente v
JOIN client c ON v.id_client = c.id_client
JOIN employe e ON v.id_employe = e.id_employe
WHERE v.statut = 'VALIDEE'
  AND v.date_vente BETWEEN '2026-11-01 00:00:00' AND '2026-12-31 23:59:59'
ORDER BY v.date_vente DESC;

-- 9. Identifier le meilleur client selon le montant total de ses achats
SELECT c.id_client, c.nom_raison_sociale, SUM(v.montant_total) AS total_achats
FROM client c
JOIN vente v ON c.id_client = v.id_client
WHERE v.statut = 'VALIDEE'
GROUP BY c.id_client, c.nom_raison_sociale
ORDER BY total_achats DESC
LIMIT 1;

-- 10. Afficher le chiffre d'affaires de chaque commercial sur une période donnée
SELECT e.id_employe, e.nom, e.prenom, COALESCE(SUM(v.montant_total), 0.00) AS chiffre_affaires
FROM employe e
LEFT JOIN vente v ON e.id_employe = v.id_employe
  AND v.statut = 'VALIDEE'
  AND v.date_vente BETWEEN '2026-01-01 00:00:00' AND '2026-12-31 23:59:59'
WHERE e.fonction = 'Commercial'
GROUP BY e.id_employe, e.nom, e.prenom
ORDER BY chiffre_affaires DESC;

-- 4. Création des comptes et attribution des privilèges (objectif 11)
-- Création des comptes utilisateurs avec restriction d'hôte (réseau local)
-- Remplacer chaque <MOT_DE_PASSE_...> par un mot de passe fort propre au déploiement
CREATE USER 'abc_dg'@'192.168.1.%' IDENTIFIED BY '<MOT_DE_PASSE_DG>';
CREATE USER 'abc_commercial'@'192.168.1.%' IDENTIFIED BY '<MOT_DE_PASSE_COMMERCIAL>';
CREATE USER 'abc_achat'@'192.168.1.%' IDENTIFIED BY '<MOT_DE_PASSE_ACHAT>';
CREATE USER 'abc_magasin'@'192.168.1.%' IDENTIFIED BY '<MOT_DE_PASSE_MAGASIN>';
CREATE USER 'abc_comptable'@'192.168.1.%' IDENTIFIED BY '<MOT_DE_PASSE_COMPTABLE>';
CREATE USER 'abc_rh'@'192.168.1.%' IDENTIFIED BY '<MOT_DE_PASSE_RH>';

-- Attribution des privilèges par service
GRANT SELECT ON africa_business_center.* TO 'abc_dg'@'192.168.1.%';

GRANT SELECT, INSERT, UPDATE ON africa_business_center.client TO 'abc_commercial'@'192.168.1.%';
GRANT SELECT, INSERT, UPDATE ON africa_business_center.vente TO 'abc_commercial'@'192.168.1.%';
GRANT SELECT, INSERT, UPDATE ON africa_business_center.ligne_vente TO 'abc_commercial'@'192.168.1.%';
GRANT SELECT ON africa_business_center.produit TO 'abc_commercial'@'192.168.1.%';
GRANT SELECT ON africa_business_center.facture TO 'abc_commercial'@'192.168.1.%';

GRANT SELECT, INSERT, UPDATE ON africa_business_center.fournisseur TO 'abc_achat'@'192.168.1.%';
GRANT SELECT, INSERT, UPDATE ON africa_business_center.approvisionnement TO 'abc_achat'@'192.168.1.%';
GRANT SELECT, INSERT, UPDATE ON africa_business_center.ligne_approvisionnement TO 'abc_achat'@'192.168.1.%';
GRANT SELECT ON africa_business_center.produit TO 'abc_achat'@'192.168.1.%';

GRANT SELECT, INSERT, UPDATE ON africa_business_center.produit TO 'abc_magasin'@'192.168.1.%';
GRANT SELECT, UPDATE ON africa_business_center.approvisionnement TO 'abc_magasin'@'192.168.1.%';
GRANT SELECT, UPDATE ON africa_business_center.ligne_approvisionnement TO 'abc_magasin'@'192.168.1.%';

GRANT SELECT, INSERT, UPDATE ON africa_business_center.facture TO 'abc_comptable'@'192.168.1.%';
GRANT SELECT, INSERT, UPDATE ON africa_business_center.paiement TO 'abc_comptable'@'192.168.1.%';
GRANT SELECT ON africa_business_center.vente TO 'abc_comptable'@'192.168.1.%';
GRANT SELECT ON africa_business_center.client TO 'abc_comptable'@'192.168.1.%';

GRANT SELECT, INSERT, UPDATE ON africa_business_center.employe TO 'abc_rh'@'192.168.1.%';

FLUSH PRIVILEGES;

-- 5. Durcissement des comptes (MySQL 8.0+)
-- Durcissement de la politique de connexion des comptes métiers (MySQL 8.0+)
ALTER USER 'abc_commercial'@'192.168.1.%'
  REQUIRE SSL
  FAILED_LOGIN_ATTEMPTS 3
  PASSWORD_LOCK_TIME 1;

-- Révocation préventive de tout privilège de suppression
REVOKE DELETE ON africa_business_center.* FROM 'abc_commercial'@'192.168.1.%';
FLUSH PRIVILEGES;