#!/bin/zsh -ef
cd "${0:A:h:h}"
grep -Fxq '.env' .dockerignore
