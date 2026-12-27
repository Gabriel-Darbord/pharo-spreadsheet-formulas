#!/bin/sh
# Let LibreOffice compute the random sheets, and turn the result into the plain
# form. SFChecks>>writeRandomSheets writes the sheets first.
# It needs Docker. The Dockerfile names the version of LibreOffice.
set -eu
cd "$(dirname "$0")/../.."

folder=data/random
rm -rf "$folder/computed" data/plain/random
mkdir -p "$folder/computed/sheets"
docker build --quiet --tag formulas-libreoffice scripts/libreoffice >/dev/null

set --
for file in "$folder"/source/sheets/*.fods; do
    set -- "$@" "/work/source/sheets/$(basename "$file")"
done
docker run --rm --user "$(id -u):$(id -g)" --volume "$PWD/$folder:/work" formulas-libreoffice \
    --convert-to fods --outdir /work/computed/sheets "$@" >"$folder/computed/log.txt" 2>&1 || true

written=$(ls "$folder/computed/sheets" | wc -l)
if [ "$written" -ne "$#" ]; then
    cat "$folder/computed/log.txt"
    echo "LibreOffice computed $written files of $#."
    exit 1
fi
python3 -I scripts/fods_to_plain.py "$folder/computed" data/plain/random
