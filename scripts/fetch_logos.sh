#!/usr/bin/env bash
# Downloads official technology logos (Devicon, MIT license) into src/data/logos.
set -e
cd "$(dirname "$0")/.."
OUT=src/data/logos
mkdir -p "$OUT"
BASE=https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons
for spec in \
  python/python-original \
  java/java-original \
  javascript/javascript-original \
  html5/html5-original \
  css3/css3-original \
  c/c-original \
  cplusplus/cplusplus-original \
  mysql/mysql-original \
  postgresql/postgresql-original \
  jupyter/jupyter-original \
  pandas/pandas-original \
  numpy/numpy-original \
  matplotlib/matplotlib-original \
  scikitlearn/scikitlearn-original \
  apacheairflow/apacheairflow-original \
  apachekafka/apachekafka-original \
  docker/docker-original \

  bash/bash-original \
  kalilinux/kalilinux-original \
  git/git-original \
  react/react-original \
  vscode/vscode-original
do
  name="${spec#*/}"; name="${name%-original}"
  curl -fsSL "$BASE/$spec.svg" -o "$OUT/$name.svg" && echo "ok $name" || echo "FAILED $name"
done
