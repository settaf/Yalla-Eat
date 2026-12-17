--Lire
SELECT * FROM plats;
SELECT (nom,prix) FROM plats;
SELECT (nom,typecuisine) FROM restaurants;
SELECT DISTINCT (categorie) FROM plats;


--filter
SELECT * FROM plats
WHERE categorie = 'Dessert';

SELECT * FROM plats
WHERE restaurant_id = 2;

SELECT * FROM plats
WHERE temps_preparation >=45;

SELECT * FROM plats
WHERE prix BETWEEN 30 AND 80;

SELECT * FROM plats
WHERE nom LIKE '%poulet%';

SELECT * FROM plats
WHERE categorie IN ('Tajine','Couscous','Pastilla');


SELECT * FROM restaurants
WHERE overt = FALSE AND typecuisine = 'healthy';



-- Trier et limiter
SELECT * FROM plats
ORDER BY date_ajout DESC;

SELECT * FROM plats
ORDER BY nombre_commandes DESC LIMIT 5;

SELECT * FROM plats
ORDER BY prix ASC LIMIT 3;

SELECT * FROM plats 
ORDER BY nom,categorie;


SELECT * FROM plats
ORDER BY id DESC LIMIT 10;


--Calculer

SELECT COUNT(*) FROM plats;

SELECT ROUND(AVG(prix),2) AS prix_moyen
from plats;

SELECT MIN(prix),MAX(prix)
FROM plats;


SELECT SUM(nombre_commandes)
FROM plats;

SELECT SUM(temps_preparation) AS préparation_total
FROM plats;


SELECT COUNT(*) 
FROM plats
WHERE restaurant_id =1;


--Regrouper
SELECT categorie,COUNT(*) AS totale FROM plats 
GROUP BY categorie;

SELECT categorie,SUM(nombre_commandes) AS totale FROM plats 
GROUP BY categorie
ORDER BY totale DESC;


SELECT categorie,COUNT(*) AS totale_plats FROM plats 
GROUP BY categorie
HAVING COUNT(*) >=3;

SELECT restaurant_id,COUNT(*) AS totale_plats_par_restaurnte FROM plats 
GROUP BY restaurant_id;


SELECT restaurant_id,COUNT(*) AS totale_plats_par_restaurnte FROM plats 
GROUP BY restaurant_id
HAVING COUNT(*) >=7;
