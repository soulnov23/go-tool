#!/bin/bash

curl -sS 'https://api.deepseek.com/user/balance' \
    -H 'Authorization: Bearer ' |
    jq -C .
