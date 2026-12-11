#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
CORE=$(realpath "$1")
echo "5dd000bae23a111d3d396a0d78f668707be6a5b3e4e0f18cbb20d0666b384e4a  $CORE" | sha256sum -c -
cc -O2 -Wall -Wextra -Werror -Wno-misleading-indentation -o agent_memory agent_memory.c prepare.S "$CORE" -lcrypto
