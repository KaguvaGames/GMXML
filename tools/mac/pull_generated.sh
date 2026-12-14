#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMXML.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMXML/source/GMXML_gml/extensions/GMXML
ssh macmini "cd ~/Github && tar cf - GMXML/docs GMXML/source/GMXML_gml/scripts/GMXML_API GMXML/source/GMXML_gml/scripts/ExtensionCore_api \
  $E/GMXML.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMXML_native.h \
  \$(ls -d $E/libGMXML.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
