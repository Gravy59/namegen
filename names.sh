#!/bin/zsh
die () {
    echo >&2 "$@"
    exit 1
}

heading() {
	gum style --foreground 212 --border double --padding "0 1" "$@"
}

if ! command -v gum &> /dev/null; then
	die "missing gum"
fi

SYLLABLES=({b,c,d,f,g,h,j,k,l,m,n,p,r,s,t,v,w,y,z}{a,e,i,o,u})
TYPE=$(gum choose "cryptonym" "phonemic" "prefix-id")

if [[ $TYPE = 'cryptonym' ]]; then
	heading "Cryptonym"
	DIGRAPH=$(gum input --char-limit 2 --prompt "Input a 2-letter digraph ")
	COUNT=$(gum input --prompt "How many? " --placeholder "Type a number...")
	repeat ${COUNT:-1} do
		WORD=$(grep '^.\{6,8\}$' /usr/share/dict/words | shuf -n 1)
		echo "${DIGRAPH:u}${WORD:u}"
	done
elif [[ $TYPE = 'phonemic' ]]; then
	heading "Phonemic"
	COUNT=$(gum input --prompt "How many? " --placeholder "Type a number...")
	repeat ${COUNT:-1} do
		SYLLABLE_COUNT=$(( (RANDOM % 2) + 3 ))
		NAME=""
		repeat $SYLLABLE_COUNT; do
			SYL=$SYLLABLES[$(( RANDOM % ${#SYLLABLES[@]} + 1 ))]
			NAME+=$SYL
		done
		echo "~$NAME"
	done
elif [[ $TYPE = 'prefix-id' ]]; then
	heading "Prefix & ID"
	PREFIX=$(gum choose "untitled" "yabba" "random" "custom")
	if [[ $PREFIX = 'random' ]]; then
		SYLLABLE_COUNT=$(( (RANDOM % 2) + 3 ))
		PREFIX=""
		repeat $SYLLABLE_COUNT; do
			SYL=$SYLLABLES[$(( RANDOM % ${#SYLLABLES[@]} + 1 ))]
			PREFIX+=$SYL
		done
	elif [[ $PREFIX = 'custom' ]]; then
		PREFIX=$(gum input --prompt "Custom prefix ")
	fi
	echo $PREFIX-$(head -c 4 /dev/urandom | xxd -p)
fi
