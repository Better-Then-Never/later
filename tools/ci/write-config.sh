#!/usr/bin/env bash
# Recreates the git-ignored Firebase config files (and the iOS Maps key) from
# GitHub Actions secrets. Usage: tools/ci/write-config.sh android|ios
# Secrets are described in docs/CI.md.
set -euo pipefail

platform="${1:?usage: write-config.sh android|ios}"

need() {
  if [ -z "${!1:-}" ]; then
    echo "::error::GitHub secret $1 is not set (see docs/CI.md)"
    exit 1
  fi
}

decode() { printf '%s' "$1" | base64 --decode > "$2"; }

need FIREBASE_OPTIONS_DART_BASE64
decode "$FIREBASE_OPTIONS_DART_BASE64" lib/firebase_options.dart

case "$platform" in
  android)
    need GOOGLE_SERVICES_JSON_BASE64
    decode "$GOOGLE_SERVICES_JSON_BASE64" android/app/google-services.json
    # The Android Maps key is passed to Gradle as MAPS_API_KEY (env).
    ;;
  ios)
    need GOOGLE_SERVICE_INFO_PLIST_BASE64
    decode "$GOOGLE_SERVICE_INFO_PLIST_BASE64" ios/Runner/GoogleService-Info.plist
    : > ios/Flutter/Secrets.xcconfig
    if [ -n "${MAPS_API_KEY_IOS:-}" ]; then
      printf 'GMS_API_KEY=%s\n' "$MAPS_API_KEY_IOS" >> ios/Flutter/Secrets.xcconfig
    fi
    # "Continue with Google" on iOS: Info.plist takes the OAuth client and
    # its URL scheme from here. A plist made before Google sign-in was
    # turned on has neither: the build goes on, Google sign-in will not work.
    plist_value() {
      python3 -c 'import plistlib,sys; print(plistlib.load(open(sys.argv[1],"rb")).get(sys.argv[2],""))' \
        ios/Runner/GoogleService-Info.plist "$1"
    }
    client_id="$(plist_value CLIENT_ID)"
    reversed_id="$(plist_value REVERSED_CLIENT_ID)"
    if [ -n "$client_id" ] && [ -n "$reversed_id" ]; then
      printf 'GOOGLE_IOS_CLIENT_ID=%s\n' "$client_id" >> ios/Flutter/Secrets.xcconfig
      printf 'GOOGLE_IOS_REVERSED_CLIENT_ID=%s\n' "$reversed_id" >> ios/Flutter/Secrets.xcconfig
    else
      echo "::warning::GoogleService-Info.plist has no CLIENT_ID: Google sign-in will not work on iOS (docs/CI.md)"
    fi
    ;;
  *)
    echo "unknown platform: $platform" >&2
    exit 1
    ;;
esac

echo "Wrote Firebase config for $platform."
