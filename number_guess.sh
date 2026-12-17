#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read ENTERED_USERNAME

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$ENTERED_USERNAME'")

if [[ -z $USER_ID ]]
then
  echo "Welcome, $ENTERED_USERNAME! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$ENTERED_USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$ENTERED_USERNAME'")
else
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id = $USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses_count) FROM games WHERE user_id = $USER_ID")
  echo "Welcome back, $ENTERED_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"

while true
do
  read PROMPT_NUMBER
  ((GUESS_COUNT++))

  if [[ ! $PROMPT_NUMBER =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif (( PROMPT_NUMBER > SECRET_NUMBER ))
  then
    echo "It's lower than that, guess again:"
  elif (( PROMPT_NUMBER < SECRET_NUMBER ))
  then
    echo "It's higher than that, guess again:"
  else
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guesses_count, has_won) VALUES($USER_ID, $GUESS_COUNT, TRUE)")
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  fi
done
