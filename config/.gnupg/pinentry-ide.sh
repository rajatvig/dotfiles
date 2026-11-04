#!/bin/sh
if [ -n "$PINENTRY_USER_DATA" ]; then
  case "$PINENTRY_USER_DATA" in
  IJ_PINENTRY=*)
    "$HOME/Applications/IntelliJ IDEA Community Edition.app/Contents/jbr/Contents/Home/bin/java" -cp "$HOME/Applications/IntelliJ IDEA Community Edition.app/Contents/plugins/vcs-git/lib/git4idea-rt.jar:$HOME/Applications/IntelliJ IDEA Community Edition.app/Contents/lib/externalProcess-rt.jar" git4idea.gpg.PinentryApp
    exit $?
    ;;
  esac
fi
exec '$HOMEBREW_PREFIX/bin/pinentry-mac' "$@"
