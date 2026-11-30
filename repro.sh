#!/bin/sh
# Prints each example as written, then as oxfmt and Prettier format it.
for file in examples/*.component.html; do
  printf '\n===== %s\n--- input\n' "$file"
  cat "$file"
  printf -- '--- oxfmt %s\n' "$(node_modules/.bin/oxfmt --version | sed 's/Version: //')"
  node_modules/.bin/oxfmt --ignore-path /dev/null --stdin-filepath "$file" < "$file"
  printf -- '--- prettier %s\n' "$(node_modules/.bin/prettier --version)"
  node_modules/.bin/prettier --ignore-path /dev/null --stdin-filepath "$file" < "$file"
done
