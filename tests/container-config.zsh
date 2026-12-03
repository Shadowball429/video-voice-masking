#!/bin/zsh -ef
cd "${0:A:h:h}"
grep -Fxq '.env' .dockerignore
if grep -q '"torchcodec"' pyproject.toml uv.lock; then
  print -u2 'torchcodec が依存関係に残っています'
  exit 1
fi
