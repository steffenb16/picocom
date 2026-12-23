#!/usr/bin/env sh

PATH=/usr/local/bin:/usr/bin:/bin:$PATH
export PATH

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)

if [ -z "${CRABAPPLE:-}" ]; then
  CRABAPPLE=$(dirname -- "$script_dir")
  export CRABAPPLE
fi

if [ -x /usr/bin/cygpath ]; then
  crabapple=$(/usr/bin/cygpath -u "$CRABAPPLE")
elif command -v cygpath >/dev/null 2>&1; then
  crabapple=$(cygpath -u "$CRABAPPLE")
else
  crabapple=$CRABAPPLE
fi

cd "$crabapple"

exec "$crabapple/picocom/picocom" \
  -b 230400 \
  -f n \
  --imap crcrlf \
  --send-cmd "/usr/bin/bash ./picocom/send-paced.sh" \
  /dev/ttyS12
