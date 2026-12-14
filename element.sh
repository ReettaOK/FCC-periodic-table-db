
#!/bin/bash

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

if [[ $# -gt 1 ]]
then
  echo "Please provide only one element as an argument."
  exit
fi

PSQL="psql -X --username=freecodecamp --dbname=periodic_table --tuples-only --no-align -c"
SYMBOL=$1

DISPLAY_DATA(){
  if [[ -z "$1" ]]
  then 
    echo "I could not find that element in the database."
  else
    echo "$1" | while IFS='|' read NUMBER SYMBOL NAME TYPE WEIGHT MELTING BOILING
    do
      echo "The element with atomic number $NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $WEIGHT amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    done
  fi
}

# determine search condition
if [[ $SYMBOL =~ ^[0-9]+$ ]]
then
  CONDITION="atomic_number=$SYMBOL"
elif [[ ${#SYMBOL} -gt 2 ]]
then
  CONDITION="LOWER(name)=LOWER('$SYMBOL')"
else
  CONDITION="symbol='$SYMBOL'"
fi

# query database
DATA=$($PSQL "
SELECT atomic_number, symbol, name, type, atomic_mass,
melting_point_celsius, boiling_point_celsius
FROM elements
INNER JOIN properties USING(atomic_number)
INNER JOIN types USING(type_id)
WHERE $CONDITION;
")
DISPLAY_DATA "$DATA"
