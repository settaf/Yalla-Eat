CREATE TYPE type_cuisine AS ENUM ('marocaine','italienne','streetfood','healthy','dessert');


CREATE TABLE restaurants (id  SERIAL PRIMARY KEY,nom VARCHAR(50),pseudo_gerant VARCHAR(50),typecuisine type_cuisine,overt BOOLEAN,date_inscription DATE);

CREATE TYPE categorie AS ENUM ('Tajine','Couscous','Pastilla','Pizza','Burger','Salade','Dessert','Boisson','rfisa','djaj_hamer','lhrira');


CREATE TABLE plats (
        id  SERIAL PRIMARY KEY,
        nom VARCHAR(50) NOT NULL,
        categorie categorie NOT NULL,
        prix NUMERIC(8,2) NOT NULL,
        temps_preparation INT NOT NULL,
        calories VARCHAR(50),
        nombre_commandes INT DEFAULT 0,
        date_ajout DATE,
        restaurant_id INT,
        CHECK(temps_preparation >0),CHECK(nombre_commandes >=0),
        CONSTRAINT plats_restaurants_id
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(id) ON DELETE CASCADE NOT NULL
    );

