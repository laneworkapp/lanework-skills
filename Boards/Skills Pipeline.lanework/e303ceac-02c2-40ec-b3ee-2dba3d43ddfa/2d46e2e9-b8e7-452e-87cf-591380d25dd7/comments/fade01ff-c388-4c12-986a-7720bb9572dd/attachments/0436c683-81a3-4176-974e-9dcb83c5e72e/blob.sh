#!/bin/bash
# cfm.sh <lib dir> <file>: run compact_fm from that lib on the file
set -euo pipefail
. "${1:?}/lib.sh"
compact_fm "${2:?}"
