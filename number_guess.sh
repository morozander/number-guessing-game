#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo -e "\nEnter your username:\n"
read ENTERED_USERNAME
USER=$($PSQL "SELECT * FROM users WHERE username='$ENTERED_USERNAME'")

SECRET_NUMBER=$(echo "$((RANDOM % 1000 + 1))")

if [[ -z $ELEMENT_DATA ]]
then
  # new user
  echo -e "\nWelcome, <username>! It looks like this is your first time here\n"
else
  # user exists
  echo -e "\nWelcome back, <username>! You have played <games_played> games, and your best game took <best_game> guesses.\n"
fi



