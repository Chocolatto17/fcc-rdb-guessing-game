#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Setup player info
echo "Enter your username:"
read USER_NAME
USER_RES=$($PSQL "SELECT * FROM users WHERE name='$USER_NAME'")
if [[ -z $USER_RES ]]
then
	INSERT_RES=$($PSQL "INSERT INTO users(name) VALUES('$USER_NAME') RETURNING user_id")
	echo "Welcome, $USER_NAME! It looks like this is your first time here."

	# get user id from the RETURNING in SQL command
	# USER_ID=$(echo $INSERT_RES | sed 's/ INSERT 0 1$//')
else
	USER_RES=$($PSQL "SELECT * FROM users WHERE name='$USER_NAME'")
	echo $USER_RES | while IFS='|' read USER_ID NAME BEST_GAME GAME_COUNT
	do
		echo "Welcome back, $USER_NAME! You have played $GAME_COUNT games, and your best game took $BEST_GAME guesses."
	done
fi

# Guessing gameplay
RAND_NUM=$((RANDOM % 1000 + 1))
# echo $RAND_NUM
echo "Guess the secret number between 1 and 1000:"

GUESS_COUNT=0
while [[ $CHOSEN_NUM -ne $RAND_NUM ]]
do
	GUESS_COUNT=$((GUESS_COUNT + 1))
	read CHOSEN_NUM
	if [[ "$CHOSEN_NUM" =~ ^[0-9]+$ ]]
	then
		if [[ $CHOSEN_NUM -gt $RAND_NUM ]]
		then
			echo "It's lower than that, guess again:"
		elif [[ $CHOSEN_NUM -lt $RAND_NUM ]]
		then
			echo "It's higher than that, guess again:"
		else
			echo "You guessed it in $GUESS_COUNT tries. The secret number was $RAND_NUM. Nice job!"
		fi
	else
		echo "That is not an integer, guess again:"
	fi
done

# update db
USER_RES=$($PSQL "SELECT * FROM users WHERE name='$USER_NAME'")
echo $USER_RES | while IFS='|' read USER_ID NAME BEST_GAME GAME_COUNT
do
	if [[ -z $BEST_GAME || $GUESS_COUNT -lt $BEST_GAME ]]
	then
		BEST_GAME=$GUESS_COUNT
	fi
	UPDATE_RES=$($PSQL "UPDATE users SET best_game=$BEST_GAME, GAME_COUNT=$((GAME_COUNT+1)) WHERE name='$USER_NAME'")
done
