#!/bin/sh
grep -oP '(?<=^VERSION = ")[^"]+' "$(dirname "$0")/src/main.py"
