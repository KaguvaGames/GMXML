#!/bin/bash
# Builds libGMXML.so on the Ubuntu VM, inside the 22.04 area (jammy), so it loads on 22.04 and newer.
cd ~/Github/GMXML/source/GMXML_gml/extensions/GMXML/source || exit 1
rm -rf out
jammy cmake --preset linux-clang-x64-release 2>&1 | tail -5
jammy cmake --build --preset linux-clang-x64-release > ~/gmxml_build.log 2>&1; echo "build exit $?"
grep -E "warning|error" ~/gmxml_build.log | sort | uniq -c | head -30
tail -2 ~/gmxml_build.log
ls -l ../*.so
ldd ../*.so
objdump -T ../*.so | grep -oE "(GLIBC|GLIBCXX|CXXABI)_[0-9.]+" | sort -Vu | tail -4
objdump -T ../*.so | grep -c "__EXT_NATIVE__"
