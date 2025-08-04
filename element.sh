#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Si aucun argument
if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit
fi

# Récupérer les infos
if [[ $1 =~ ^[0-9]+$ ]]; then
  ELEMENT_DATA=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
                        FROM elements e
                        JOIN properties p USING(atomic_number)
                        JOIN types t USING(type_id)
                        WHERE e.atomic_number = $1")
else
  ELEMENT_DATA=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
                        FROM elements e
                        JOIN properties p USING(atomic_number)
                        JOIN types t USING(type_id)
                        WHERE e.symbol = INITCAP('$1') OR e.name = INITCAP('$1')")
fi

# Si rien trouvé
if [[ -z $ELEMENT_DATA ]]; then
  echo "I could not find that element in the database."
  exit
fi

# Extraire les champs
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$ELEMENT_DATA"

# Affichage
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
