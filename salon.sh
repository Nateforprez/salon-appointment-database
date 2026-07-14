#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

MAIN_MENU() {
  if [[ $1 ]] 
  then 
    echo -e "\n$1"
  fi  
  echo -e "\n~~ Welcome to Cute Hair Salon ~~\n"
  echo "Please select which service you would like: "
  echo -e "\n1) Hair \n2) Skin \n3) Nails"
  read SERVICE_ID_SELECTED 

  case $SERVICE_ID_SELECTED in 
    1) HANDLE_SERVICE 1;; 
    2) HANDLE_SERVICE 2;; 
    3) HANDLE_SERVICE 3;; 
    *) MAIN_MENU "Please pick a valid option." ;; 
  esac 
}

HANDLE_SERVICE() {
  SERVICE_ID_SELECTED=$1
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED" | sed 's/^ //')
  echo "You have selected the: $SERVICE_NAME service." 
  echo "Please enter your phone number: "
  read CUSTOMER_PHONE
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'" | sed 's/^ //')
  #check if phone num exists in the data base 
  if [[ -z $CUSTOMER_NAME ]] 
  then 
    echo "I don't have a record for that phone number, what's your name? "
    read CUSTOMER_NAME
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")   
  fi 
  echo "What time would you like your $SERVICE_NAME care, $CUSTOMER_NAME?"
  read SERVICE_TIME 
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}


MAIN_MENU 
