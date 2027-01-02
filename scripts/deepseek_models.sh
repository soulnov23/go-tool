#!/bin/bash

curl -sS 'https://api.deepseek.com/models' \
    -H 'Authorization: Bearer ' |
    jq -C .
