#!/bin/bash
# Check that the project compiles in all build configurations:
#   1. make re (default flags)
#   2. make clean && make debug-cc (clang, -Weverything)
#
# The Makefile compile rules never fail (they echo on error instead), so the
# exit code of make is not enough: the output is scanned for errors too.

set -u

# The embedded VS Code / IDE libstdc++ can shadow the system one and break
# clang (debug-cc). Build in a clean loader environment.
unset LD_LIBRARY_PATH LD_PRELOAD

cd "$(dirname "$0")/.." || exit 1

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
COLOR_OFF='\033[0m'

FAILED=0

run_check() {
	local label="$1"
	shift
	echo -e "${YELLOW}Running ==> ${label}${COLOR_OFF}"
	local log
	log=$(make "$@" 2>&1)
	local status=$?
	if [ ${status} -ne 0 ] || echo "${log}" | grep -qE 'Error creating|error:'; then
		echo "${log}"
		echo -e "${RED}FAIL: ${label}${COLOR_OFF}"
		FAILED=1
	else
		echo -e "${GREEN}OK: ${label}${COLOR_OFF}"
	fi
}

run_check "make re" re

make clean --no-print-directory >/dev/null 2>&1
run_check "make debug-cc" debug-cc

if [ ${FAILED} -ne 0 ]; then
	echo -e "${RED}Some builds failed.${COLOR_OFF}"
	exit 1
fi
echo -e "${GREEN}All builds compiled successfully.${COLOR_OFF}"
