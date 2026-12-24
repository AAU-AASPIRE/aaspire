#!/usr/bin/env bash
# Clone every AASPIRE repository side by side, into the folder above this repository (AAU-AASPIRE):
#   workspace/clone.sh             # clone what is missing
#   workspace/clone.sh --install   # ... and pip install -e every Python part, with the packages they need
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
grep -v '^\s*#' "$here/repositories.txt" | awk 'NF {print $1}' | while read -r name; do
    if [ -d "$root/$name/.git" ]; then echo "$name: there"; else git clone "https://github.com/AAU-AASPIRE/$name.git" "$root/$name"; fi
done
# The MQTT message schemas aas-model reads when it is loaded: without them it asks the internet for them each time.
# (Not its other submodule: the paths of IDTA's templates are too long for Windows.)
if [ ! -f "$root/aas-model/MQTTSchemas/command.schema.json" ]; then git -C "$root/aas-model" submodule update --init MQTTSchemas; fi
if [ "${1:-}" = "--install" ]; then
    needs="$(mktemp)"
    python "$here/dependencies.py" > "$needs"
    python -m pip install -r "$needs"
    rm "$needs"
    for name in aas-model iec61499-mgmt-py aaspire-tools aaspire-mas; do
        python -m pip install --no-deps -e "$root/$name"
    done
fi
