#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"
echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MENU_SERVICE(){
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  LIST_SERVICES=$($PSQL "SELECT * FROM services")
  echo "$LIST_SERVICES" | while read SERVICE_ID BAR SERVICE
  do
  ID=$SERVICE_ID
  NAME=$SERVICE
  echo "$ID) $NAME"
  done
  AMOUNT=$($PSQL "SELECT COUNT(*) FROM services")
  RANGE="[1-$AMOUNT]"
  read SERVICE_ID_SELECTED
  if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]] && (( $SERVICE_ID_SELECTED >=1 && $SERVICE_ID_SELECTED <= $AMOUNT ));then
  NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  SERVICE_NAME=$(echo $NAME | sed 's/ //g')
  INPUT_INFO 
  else
  echo -e "\nI could not find that service. What would you like today?"
  MENU_SERVICE
  fi

}
INPUT_INFO(){
  echo -e "\n What's your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  if [[ -z $CUSTOMER_NAME ]];then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  FIX_CUSTOMER_NAME=$(echo $CUSTOMER_NAME | sed 's/ //g')
  INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$FIX_CUSTOMER_NAME')")
  fi
  echo -e "\nWhat time would you like your $SERVICE_NAME, $FIX_CUSTOMER_NAME?"
  read SERVICE_TIME
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $FIX_CUSTOMER_NAME"
}
MENU_SERVICE

