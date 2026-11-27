#!/usr/bin/env bash
# Tao lai cac symlink dung chung giua client/ server/ va cac thu muc goc.
# GitHub snapshot khong luu symlink, nen sau khi clone repo can chay script nay
# mot lan truoc khi mo client/server bang Godot.
set -euo pipefail
cd "$(dirname "$0")/.."

link() {
  local target="$1" path="$2"
  if [ -L "$path" ]; then
    rm "$path"
  elif [ -e "$path" ]; then
    echo "BO QUA: $path da ton tai va khong phai symlink" >&2
    return 1
  fi
  ln -s "$target" "$path"
  echo "OK: $path -> $target"
}

link ../shared client/shared
link ../data   client/data
link ../tests  client/tests
link ../shared server/shared
link ../data   server/data
echo "Xong: da tao lai symlink cho client/ va server/."
