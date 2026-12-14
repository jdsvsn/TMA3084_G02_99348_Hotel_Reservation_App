#!/usr/bin/env bash
# Fails if a secret file or a private key/password pattern is tracked by git.
set -u
bad=0
for f in $(git ls-files); do
  case "$f" in
    *.jks|*.keystore|*key.properties|.env|*.env|dart_defines.local.json)
      echo "Secret file tracked: $f"; bad=1 ;;
  esac
done
if git grep -nIE '(storePassword|keyPassword)=[^$[:space:]]|BEGIN (RSA |EC )?PRIVATE KEY|APP_CHECK_DEBUG_TOKEN"\s*:' -- . ':!tool/secret_check.sh' ; then
  echo "Secret pattern found in tracked files"; bad=1
fi
[ $bad -eq 0 ] && echo "No secrets tracked."
exit $bad
