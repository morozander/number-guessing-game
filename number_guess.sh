#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read ENTERED_USERNAME
USER=$($PSQL "SELECT * FROM users WHERE username = '$ENTERED_USERNAME'")

SECRET_NUMBER=$(echo "$((RANDOM % 1000 + 1))")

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

    # update game if exists
    UPDATED_GAME_RESULT=$($PSQL "UPDATE games SET guesses_count = guesses_count + 1 WHERE game_id='$GAME_ID'")
  fi
  
  read PROMPT_NUMBER

  # if input is not a number
  if [[ ! $PROMPT_NUMBER =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    GUESS_NUMBER
  fi

  if [[ $PROMPT_NUMBER -lt $SECRET_NUMBER ]];
  then
    echo "It's higher than that, guess again:"
    GUESS_NUMBER
  elif [[ $PROMPT_NUMBER -gt $SECRET_NUMBER ]];
  then
    echo "It's lower than that, guess again:"
    GUESS_NUMBER
  elif [[ $PROMPT_NUMBER -eq $SECRET_NUMBER ]];
  then
    # get game_id
    GAME_ID=$($PSQL "SELECT game_id FROM games WHERE user_id='$USER_ID' ORDER BY game_id DESC LIMIT 1")

    # update game has_won
    UPDATED_GAME_WON=$($PSQL "UPDATE games SET has_won = TRUE WHERE game_id='$GAME_ID'")

    # number of guess
    NUMBER_OF_GUESSES=$($PSQL "SELECT guesses_count from games WHERE game_id='$GAME_ID'")

    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
  fi
}

if [[ -z $USER ]]
then
  # new user
  echo -e "\nWelcome, $ENTERED_USERNAME! It looks like this is your first time here.\n"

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
  BEST_GAME=$($PSQL "SELECT MIN(guesses_count) FROM games WHERE user_id='$USER_ID' AND has_won=TRUE")

  echo -e "\nWelcome back, $ENTERED_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.\n"

  GUESS_NUMBER 'new'
fi



