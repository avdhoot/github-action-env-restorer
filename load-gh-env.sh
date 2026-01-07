#!/bin/bash
# Usage: source load-gh-env.sh

# 1. Define the command folder path
COMMAND_FOLDER="$HOME/_work/_temp/_runner_file_commands"

if [ ! -d "$COMMAND_FOLDER" ]; then
    echo "Error: Command folder not found at $COMMAND_FOLDER"
    return 1 2>/dev/null || exit 1
fi

echo "--- Loading GitHub Actions Environment ---"

# 2. Process PATH updates
for FILE in "$COMMAND_FOLDER"/add_path_*; do
    [ -e "$FILE" ] || continue
    while IFS= read -r line; do
        if [[ ":$PATH:" != *":$line:"* ]]; then
            export PATH="$line:$PATH"
            echo "Added to PATH: $line"
        fi
    done < "$FILE"
done

# 3. Process Environment Variables (including multiline)
for FILE in "$COMMAND_FOLDER"/set_env_*; do
    [ -e "$FILE" ] || continue
    while IFS= read -r line; do
        # Handle the VAR<<DELIMITER syntax
        if [[ "$line" =~ ^([^<]+)\<\<(.*)$ ]]; then
            var_name="${BASH_REMATCH[1]}"
            delimiter="${BASH_REMATCH[2]}"
            value=""

            while IFS= read -r inner_line && [[ "$inner_line" != "$delimiter" ]]; do
                value+="${inner_line}"$'\n'
            done
            
            export "$var_name"="${value%$'\n'}"
            echo "Exported $var_name"
        # Handle standard VAR=VALUE syntax
        elif [[ "$line" =~ ^([^=]+)=(.*)$ ]]; then
            export "${BASH_REMATCH[1]}"="${BASH_REMATCH[2]}"
            echo "Exported ${BASH_REMATCH[1]}"
        fi
    done < "$FILE"
done