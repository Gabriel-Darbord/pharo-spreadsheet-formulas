#!/bin/sh
# Get the function tests of LibreOffice at one commit, and turn them into the
# plain form. The files stay below data/, which Git ignores.
# Their licence is the MPL-2.0: they are fetched, not copied into this repository.
set -eu
cd "$(dirname "$0")/../.."

commit=3522c0c1d1b0d1ef3ab59d1e3b5622731611688c
tests=sc/qa/unit/data/functions
source=data/libreoffice

if [ "$(git -C "$source" rev-parse --verify --quiet HEAD 2>/dev/null || true)" != "$commit" ]; then
    rm -rf "$source"
    git init --quiet "$source"
    git -C "$source" remote add origin https://github.com/LibreOffice/core.git
    git -C "$source" sparse-checkout set "$tests"
    git -C "$source" fetch --quiet --depth 1 --filter=blob:none origin "$commit"
    git -C "$source" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
fi
rm -rf data/plain/libreoffice
python3 -I scripts/fods_to_plain.py "$source/$tests" data/plain/libreoffice
