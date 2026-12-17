#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo -e "\nEnter your username:\n"
read ENTERED_USERNAME
USER=$($PSQL "SELECT * FROM users WHERE username = '$ENTERED_USERNAME'")

SECRET_NUMBER=$(echo "$((RANDOM % 1000 + 1))")

echo "SECRET_NUMBER: $SECRET_NUMBER"

GUESS_NUMBER() {
  # get user_id
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$ENTERED_USERNAME'")

  if [[ $1 ]]
  then
    echo -e "\nGuess the secret number between 1 and 1000:\n"

    # create game if new
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id) VALUES('$USER_ID')")
  else 
    # get game_id
    GAME_ID=$($PSQL "SELECT game_id FROM games WHERE user_id='$USER_ID' ORDER BY game_id DESC LIMIT 1")
    echo "GAME_ID: $GAME_ID"
    # update game if exists
    UPDATED_GAME_RESULT=$($PSQL "UPDATE games SET guesses_count = guesses_count + 1 WHERE game_id='$GAME_ID'")
  fi
  
  read PROMPT_NUMBER

  echo "SECRET_NUMBER: $SECRET_NUMBER"
  echo "PROMPT_NUMBER: $PROMPT_NUMBER"

  if [[ PROMPT_NUMBER -lt SECRET_NUMBER ]];
  then
    echo "It's lower than that, guess again:"
    GUESS_NUMBER
  elif [[ PROMPT_NUMBER -gt SECRET_NUMBER ]];
  then
    echo "It's higher than that, guess again:"
    GUESS_NUMBER
  elif [[ PROMPT_NUMBER -eq SECRET_NUMBER ]];
  then
    # get game_id
    GAME_ID=$($PSQL "SELECT game_id FROM games WHERE user_id='$USER_ID' ORDER BY game_id DESC LIMIT 1")
    echo "GAME_ID: $GAME_ID"
    # update game has_won
    UPDATED_GAME_WON=$($PSQL "UPDATE games SET has_won = TRUE WHERE game_id='$GAME_ID'")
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

  GUESS_NUMBER 'new'
else
  # user exists
  # get user_id
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$ENTERED_USERNAME'")
  # games_played
  GAMES_PLAYED=$($PSQL "SELECT count(*) FROM games WHERE user_id='$USER_ID'")
  # best game
  BEST_GAME=$($PSQL "SELECT MAX(guesses_count) FROM games WHERE user_id='$USER_ID' AND has_won=TRUE")

  echo -e "\nWelcome back, $ENTERED_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.\n"

  GUESS_NUMBER 'new'
fi



