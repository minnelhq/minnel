#!/bin/sh
# Mutation check for the plugin's scripts: the runner is mutate.py beside this file, which says
# what it does and how to use it. This name stays so the docs that cite mutate.sh hold.
# Usage: plugin/scripts/tests/mutate.sh FILE OLD NEW [OLD NEW]...
#        plugin/scripts/tests/mutate.sh --added BASE FILE
python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null || { echo "mutate.sh: needs python3 (3.11 or later)" >&2; exit 2; }
exec python3 -B "$(dirname -- "$0")/mutate.py" "$@"
