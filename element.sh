nano element.sh

#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# 1) No argument
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit 0
fi

ARG="$1"


# 2) Query: match by atomic_number OR symbol OR name (case-insensitive)
RESULT=$($PSQL "
SELECT e.atomic_number,
       e.name,
       e.symbol,
       t.type,
       p.atomic_mass,
       p.melting_point_celsius,
       p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE e.atomic_number::text = '$ARG'
   OR LOWER(e.symbol) = LOWER('$ARG')
   OR LOWER(e.name) = LOWER('$ARG')
LIMIT 1;
")

# 3) Not found
if [[ -z $RESULT ]]
then
  echo "I could not find that element in the database."
  exit 0
fi

# 4) Format output exactly
IFS="|" read -r ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MP BP <<< "$RESULT"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MP celsius and a boiling point of $BP celsius."


# Manual tests:
# ./element.sh
# ./element.sh 1
# ./element.sh H
# ./element.sh Hydrogen
