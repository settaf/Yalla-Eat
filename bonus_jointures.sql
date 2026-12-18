--[] Afficher les plats avec le nom et le type de cuisine de leur restaurant.
SELECT plats.nom , restaurants.typecuisine , restaurants.nom 
FROM plats 
INNER join restaurants ON plats.restaurant_id =restaurants.id;


--[] Calculer le prix moyen des plats par restaurant avec son nom.
SELECT AVG(plats.prix) AS moyenne_Prices ,restaurants.nom
FROM plats 
INNER JOIN restaurants ON plats.restaurant_id =restaurants.id
GROUP BY restaurants.nom;


--[] Afficher les restaurants sans aucun plat.
SELECT restaurants.nom
from restaurants
JOIN plats ON plats.restaurant_id =restaurants.id
WHERE plats.nombre_commandes = NULL;


--[] Compter les plats par type de cuisine.
SELECT count(*) AS nombre_plats , r.typecuisine 
FROM plats  AS p
INNER JOIN restaurants AS r 
ON p.restaurant_id =r.id
GROUP BY r.typecuisine;











