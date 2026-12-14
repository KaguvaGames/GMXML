#!/bin/bash
# Copies the sources to the Linux VM and runs run.sh there. $1: rounds
cd "$(dirname "$0")/.."
tar cf - --exclude='*.dll' --exclude='*.so' --exclude='*.dylib' --exclude='*.xcframework' tests source/GMXML_gml/extensions/GMXML/source 2>/dev/null |
  ssh ubuntuvm "mkdir -p ~/gmxml_src && cd ~/gmxml_src && tar xf - && bash tests/run.sh ${1:-20000} </dev/null 2>&1 | head -c 12000" 2>&1 | grep -v '^\*\*'
