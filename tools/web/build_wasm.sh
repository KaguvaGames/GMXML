#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMXML.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMXML/source/GMXML_gml/extensions/GMXML/source; O=/tmp/gmxml_wasm; rm -rf $O; mkdir -p $O; cd $O
INC="-I$S/third_party -I$S -I$S/src -I$S/src/native -I$S/code_gen"
F="-O2 -DNDEBUG -ffp-contract=off -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections"
export INC F
printf '%s\n' $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 2 -I{} sh -c 'em++ -std=c++17 $F -fno-rtti -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMXMLInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMXML.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=4MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMXML.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmxml_wasm/GMXML.wasm _work/web/
python tools/web/make_web.py _work/web/GMXML.wasm
python tools/web/make_web.py --yy
