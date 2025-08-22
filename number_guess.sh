#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo $(( RANDOM % 1000 + 1 ))

echo -e "\nEnter your username:\n"

read USERNAME