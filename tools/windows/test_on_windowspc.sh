#!/bin/bash
# From the laptop (Git Bash): copies the repo to the Windows PC and runs the autotest there. build: compiles the DLL first
cd "$(dirname "$0")/../.."
bash tools/windows/sync_to_windowspc.sh 2>&1 | grep -v '^\*\*'
P='C:\gmx\gmxml\GMXML'
B=''; [ "$1" = build ] && B="& $P\\tools\\windows\\gx_build.ps1 -Root $P;"
ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -Command \"$B & $P\\tools\\windows\\gx_task.ps1 -Root $P\"" 2>&1 | grep -v '^\*\*\|Writing Chunk\|^Stats\|^PS\|^WSMan\|^Build\|^CLR\|^Serial\|^Windows PowerShell\|^[A-Z][a-z]* [A-Za-z]*: ' | cut -c1-600
