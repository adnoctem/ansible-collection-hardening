#!/bin/sh
# Copyright Ad Noctem Collective
# SPDX-License-Identifier: MIT
#
# Check a fail2ban configuration file before it replaces the one in use:
# fail2ban reads a copy of /etc/fail2ban with the candidate in its place.
#
# Usage: ansible-fail2ban-check <path below /etc/fail2ban> <candidate file>
set -eu

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <path below /etc/fail2ban> <candidate file>" >&2
  exit 2
fi

target=$1
candidate=$2
case $target in
  /* | *..*)
    echo "The path must lie below /etc/fail2ban: $target" >&2
    exit 2
    ;;
esac

copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
cp -a /etc/fail2ban/. "$copy/"
cp "$candidate" "$copy/$target"
fail2ban-client --conf "$copy" --test
