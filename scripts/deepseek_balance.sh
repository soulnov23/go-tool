#!/bin/bash

curl -sS 'https://api.deepseek.com/user/balance' \
    -H "Authorization: Bearer ${DEEPSEEK_API_KEY}" |
    jq -C .
