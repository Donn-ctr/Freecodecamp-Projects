#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

#Check if user provide an argumentor not
if [[ -z $1 ]];then
  echo Please provide an element as an argument.
  else
  #Check if it is a number
  if [[ "$1" =~ ^[0-9]+$ ]];then
    ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM properties WHERE atomic_number = $1")  
  else
    NAME=$($PSQL "SELECT name FROM elements WHERE name='$1'")
    SYMBOL=$($PSQL "SELECT symbol FROM elements WHERE symbol='$1'")
  fi

if [[ -z $ATOMIC_NUMBER && -z $NAME && -z $SYMBOL ]];then
echo "I could not find that element in the database."
else
  if [[ $ATOMIC_NUMBER ]];then
  NAME=$($PSQL "SELECT name FROM elements WHERE atomic_number=$ATOMIC_NUMBER")
  SYMBOL=$($PSQL "SELECT symbol FROM elements WHERE atomic_number = $ATOMIC_NUMBER")
  elif [[ -z $ATOMIC_NUMBER && $NAME ]];then
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE name='$NAME'")  
  SYMBOL=$($PSQL "SELECT symbol FROM elements WHERE atomic_number = $ATOMIC_NUMBER")
  elif [[ $SYMBOL ]];then
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE symbol='$SYMBOL'")  
  NAME=$($PSQL "SELECT name FROM elements WHERE atomic_number=$ATOMIC_NUMBER")
  fi
  TYPE=$($PSQL "SELECT type FROM types JOIN PROPERTIES USING(type_id) WHERE atomic_number = $ATOMIC_NUMBER")
  ATOMIC_MASS=$($PSQL "SELECT atomic_mass FROM properties WHERE atomic_number = $ATOMIC_NUMBER")
  MELTING_POINT=$($PSQL "SELECT melting_point_celsius FROM properties WHERE atomic_number = $ATOMIC_NUMBER")
  BOILING_POINT=$($PSQL "SELECT boiling_point_celsius FROM properties WHERE atomic_number = $ATOMIC_NUMBER")
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  fi
fi