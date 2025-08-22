#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RANDOM_NUMBER=$(( RANDOM % 1000 + 1 ))

echo -e "\nEnter your username:\n"

read USERNAME

# find user id
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
# if not found, create new
if [[ -z $USER_ID ]]
then 
  # create new user
  INSERT_USER=$($PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME', 0)") 
  echo Welcome, $USERNAME! It looks like this is your first time here.
  # get new user id
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
else
  # if found, get information
  USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE user_id = '$USER_ID'")
  USER_INFO_FORMATTED=$(echo $USER_INFO | sed 's/|/ /g')
  echo $USER_INFO_FORMATTED | while read GAMES_PLAYED BEST_GAME
  do 
    echo Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.
  done 
fi


GUESS_NUMBER=0
# function to create output from guess
GUESS_OUTPUT() {
  read GUESS
  (( GUESS_NUMBER++ ))
  echo $GUESS_NUMBER
  # if guess is an integer
  if [[ $GUESS =~ ^[0-9]+$ ]]
  then 
  # if guess is too high
    if [[ $GUESS -gt $RANDOM_NUMBER ]]
    then
      echo -e "\nIt's lower than that, guess again:"
      GUESS_OUTPUT
    # if guess is too low
    elif [[ $GUESS -lt $RANDOM_NUMBER ]]
    then
      echo -e "\nIt's higher than that, guess again:"
      GUESS_OUTPUT
    # if guess is right
    elif [[ $GUESS -eq $RANDOM_NUMBER ]]
    then
      echo -e "\nYou guessed it in $GUESS_NUMBER tries. The secret number was $RANDOM_NUMBER. Nice job!"
      # get best game
      BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username = '$USERNAME'")
      # if current game is first game or better than previous best game
      if [[ -z $BEST_GAME || $GUESS_NUMBER -lt $BEST_GAME ]]
      then
        INSERT_GUESS_NUMBER=$($PSQL "UPDATE users SET best_game = $GUESS_NUMBER WHERE username = '$USERNAME'")
      fi
    fi
  # if guess is not an integer
  else
    echo That is not an integer, guess again:
    GUESS_OUTPUT
  fi    
}

echo -e "\nGuess the secret number between 1 and 1000:\n"

# increase game number
(( GAMES_PLAYED++ ))
UPDATE_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED WHERE username = '$USERNAME'")

# play guessing game
GUESS_OUTPUT