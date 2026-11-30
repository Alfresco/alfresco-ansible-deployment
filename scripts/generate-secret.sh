#!/bin/bash
set -e
set -o pipefail

usage() {
    echo "Usage: $0 -s SECRET_KEY -m (plaintext|plugin|encrypt_string)" 1>&2
}
exit_abnormal() {
    usage
    exit 1
}

while getopts ":m:s:" options; do
    case $options in
    m) MODE=$OPTARG ;;
    s) SECRET_KEY=$OPTARG ;;
    *) exit_abnormal ;;
    esac
done

if [ -z "${SECRET_KEY}" ]; then
    echo SECRET_KEY must be provided
    exit_abnormal
fi

while true; do
    RANDOM_STRING=$(
        python3 -c 'import secrets, string; c = string.ascii_letters + string.digits + "+./#@^()[_"; print("".join(secrets.choice(c) for _ in range(33)))'
    )
    # Ensure that the generated password meet simple complexity requirements
    if [[ $RANDOM_STRING =~ [A-Z] && $RANDOM_STRING =~ [a-z] && $RANDOM_STRING =~ [0-9] && $RANDOM_STRING =~ [^A-Za-z0-9] ]]; then
        break
    fi
done

if [ "$MODE" == 'plaintext' ]; then
    echo "${SECRET_KEY}: \"$RANDOM_STRING\""
elif [ "$MODE" == 'plugin' ]; then
    echo "${SECRET_KEY}: \"{{ lookup('') }}\""
elif [ "$MODE" == 'encrypt_string' ]; then
    ansible-vault encrypt_string "$RANDOM_STRING" --name "${SECRET_KEY}" | grep -v 'Encryption successful'
else
    echo MODE "$MODE" is not supported
    exit_abnormal
fi
