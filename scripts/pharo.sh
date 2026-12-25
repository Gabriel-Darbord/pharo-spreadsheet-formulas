#!/bin/sh
# Evaluate Smalltalk code in the image of the checks, from the root of the
# repository: scripts/pharo.sh "SFChecks new writeRandomSheets"
# PHARO is the command: a virtual machine and an image. By default it is the
# image that smalltalkCI made in GitHub Actions.
set -eu
cd "$(dirname "$0")/.."

builds="$HOME/.smalltalkCI/_builds"
exec ${PHARO:-"$builds/vm" "$builds/TravisCI.image"} eval "$1"
