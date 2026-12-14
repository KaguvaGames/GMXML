#!/bin/bash
# Builds and runs core_test.cpp with the address and undefined behaviour sanitizers, on Linux or macOS. $1: rounds of random damage
set -e
cd "$(dirname "$0")/.."
S=source/GMXML_gml/extensions/GMXML/source
O=${TMPDIR:-/tmp}/gmxml_core_test
mkdir -p "$O"
FLAGS="-std=c++17 -g -O1 -Wall -Wextra -fno-exceptions -fno-rtti -fno-omit-frame-pointer -I$S/third_party -I$S -I$S/src -I$S/src/native -I$S/code_gen"
SAN="-fsanitize=address,undefined -fno-sanitize-recover=undefined"
for f in $S/src/native/*.cpp $S/code_gen/core/*.cpp tests/core_test.cpp; do
  o=$O/$(basename "$f").o
  [ "$o" -nt "$f" ] && [ "$o" -nt "$S/src/native/gmxml_state.h" ] || ${CXX:-c++} $FLAGS $SAN -c "$f" -o "$o"
done
${CXX:-c++} $SAN "$O"/*.o -o "$O/core_test"
"$O/core_test" "$@"
