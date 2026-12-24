#!/bin/bash -u
if [[ -n ${TESTVAR-} ]]; then
    printf 'value of TESTVAR as defined in ./exeapp3 is %s\n' "$TESTVAR"
else
    printf '%s\n' 'TESTVAR is not defined, you should run this script with ./exeapp3'
fi
