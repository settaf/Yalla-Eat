-- ajouter des plats à un restaurant.

INSERT INTO plats(nom ,categorie ,prix ,temps_preparation ,nombre_commandes ,date_ajout,restaurant_id)
VALUES
('Couscous djaj','Couscous', 60.00 , 2 , 3 ,'10/08/2012',4),
('Couscous lhem','Couscous', 60.00 , 2 , 3 ,'10/08/2012',4);

SELECT * FROM plats;

--ugmenter le nombre de commandes d'un plat de 1.

UPDATE plats 
SET nombre_commandes = nombre_commandes+1
WHERE nom = 'Couscous djaj';


SELECT * FROM plats;


--retirer un plat de la carte.

DELETE FROM plats 
WHERE nom = 'Couscous djaj';


SELECT * FROM plats;
