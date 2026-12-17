#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo -e "\nEnter your username:\n"
read ENTERED_USERNAME
USER=$($PSQL "SELECT * FROM users WHERE username = '$ENTERED_USERNAME'")

SECRET_NUMBER=$(echo "$((RANDOM % 1000 + 1))")

echo "SECRET_NUMBER: $SECRET_NUMBER"

GUESS_NUMBER() {
  if [[ $1 ]]
  then
    echo -e "\nGuess the secret number between 1 and 1000:\n"
  fi
  
  read GUESS_NUMBER

  echo "SECRET_NUMBER: $SECRET_NUMBER"
  echo "GUESS_NUMBER: $GUESS_NUMBER"

  if [[ GUESS_NUMBER -lt SECRET_NUMBER ]];
  then
    echo "It's lower than that, guess again:"
    GUESS_NUMBER
  elif [[ GUESS_NUMBER -gt SECRET_NUMBER ]];
  then
    echo "It's higher than that, guess again:"
    GUESS_NUMBER
  elif [[ GUESS_NUMBER -eq SECRET_NUMBER ]];
  then
    echo "equal"
  else
    echo "else"
  fi
}

if [[ -z $USER ]]
then
  # new user
  echo -e "\nWelcome, $ENTERED_USERNAME! It looks like this is your first time here\n"

  # insert new user
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$ENTERED_USERNAME')")

  GUESS_NUMBER
else
  # user exists
  echo -e "\nWelcome back, $ENTERED_USERNAME! You have played <games_played> games, and your best game took <best_game> guesses.\n"

  GUESS_NUMBER
fi



