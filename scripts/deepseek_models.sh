#!/bin/bash

curl -sS 'https://api.deepseek.com/models' \
    -H "Authorization: Bearer ${DEEPSEEK_API_KEY}" |
    jq -C .
