#!/usr/bin/env bash
# Paced file sender for picocom's --send-cmd.
#
# Rationale: byte-rate throttling alone can still drop bytes when device
# FIFOs and parser timing interact badly. For BASIC source uploads, line
# pacing gives the interpreter time to tokenize and insert each line after CR.
#
# Usage: send-paced.sh <file> [line-delay-seconds] [chunk-delay-seconds] [chunk-size] [final-delay-seconds]
#
# Defaults are adaptive by file extension:
# - *.bas : 0.08 s between lines, no extra chunk pacing, 0.5 s final settle
# - other : 0.001 s between lines, no extra chunk pacing

set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: send-paced.sh <file> [line-delay-seconds] [chunk-delay-seconds] [chunk-size] [final-delay-seconds]" >&2
    exit 2
fi

original_file="$1"
file="$original_file"

if [ ! -r "$file" ] && [ -n "${CRABAPPLE:-}" ]; then
    case "$file" in
        /*|[A-Za-z]:*)
            ;;
        *)
            if command -v cygpath >/dev/null 2>&1; then
                crabapple=$(cygpath -u "$CRABAPPLE")
            else
                crabapple=$CRABAPPLE
            fi
            file="$crabapple/$file"
            ;;
    esac
fi

if [ $# -ge 2 ]; then
    line_delay="$2"
else
    case "${file##*.}" in
        bas|BAS)
            line_delay="0.08"
            ;;
        *)
            line_delay="0.001"
            ;;
    esac
fi

if [ $# -ge 3 ]; then
    chunk_delay="$3"
else
    case "${file##*.}" in
        bas|BAS)
            chunk_delay="0"
            ;;
        *)
            chunk_delay="0"
            ;;
    esac
fi

if [ $# -ge 4 ]; then
    chunk_size="$4"
else
    case "${file##*.}" in
        bas|BAS)
            chunk_size="0"
            ;;
        *)
            chunk_size="0"
            ;;
    esac
fi

if [ $# -ge 5 ]; then
    final_delay="$5"
else
    case "${file##*.}" in
        bas|BAS)
            final_delay="0.5"
            ;;
        *)
            final_delay="0"
            ;;
    esac
fi

if [ ! -r "$file" ]; then
    echo "send-paced.sh: cannot read '$file'" >&2
    exit 1
fi

while IFS= read -r line || [ -n "$line" ]; do
    # If the file uses CRLF, read() leaves trailing CR in $line.
    # Strip it so we always send exactly one CR terminator per BASIC line.
    line=${line%$'\r'}
    if [ "$chunk_delay" = "0" ] || [ "$chunk_size" -le 0 ]; then
        printf '%s\r' "$line"
    else
        for ((i = 0; i < ${#line}; i += chunk_size)); do
            printf '%s' "${line:i:chunk_size}"
            sleep "$chunk_delay"
        done
        printf '\r'
    fi
    sleep "$line_delay"
done < "$file"

if [ "$final_delay" != "0" ]; then
    sleep "$final_delay"
fi
