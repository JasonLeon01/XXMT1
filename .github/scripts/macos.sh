#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

apps=("$RUNNER_TEMP"/dist/*.app)
[[ ${#apps[@]} == 1 ]] || { echo "Expected one macOS application." >&2; exit 1; }
app=${apps[0]}
for group in Assets Data Scripts; do
    test -s "$app/Contents/Resources/$group.ldpak"
done

require_secrets() {
    local key
    for key in "$@"; do
        if [[ -z "${!key}" ]]; then
            echo "Missing repository secret: $key" >&2
            exit 1
        fi
    done
}

umask 077
work=$(mktemp -d "$RUNNER_TEMP/xxmt-sign.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
sign=(--ignore-environment --certificate "$work/developer.p12" --signing-identity "Developer ID Application:")
if [[ -n "$APP_STORE_CONNECT_PRIVATE_KEY$APP_STORE_CONNECT_KEY_ID$APP_STORE_CONNECT_ISSUER_ID" ]]; then
    require_secrets APP_STORE_CONNECT_PRIVATE_KEY APP_STORE_CONNECT_KEY_ID APP_STORE_CONNECT_ISSUER_ID \
        MACOS_SIGNING_CERTIFICATE MACOS_SIGNING_CERTIFICATE_PASSWORD
    printf '%s' "$APP_STORE_CONNECT_PRIVATE_KEY" | base64 -D > "$work/notary.p8"
    sign+=(--notarize --notary-key "$work/notary.p8" --notary-key-id "$APP_STORE_CONNECT_KEY_ID"
            --notary-key-issuer "$APP_STORE_CONNECT_ISSUER_ID")
fi

if [[ -n "$MACOS_SIGNING_CERTIFICATE$MACOS_SIGNING_CERTIFICATE_PASSWORD" ]]; then
    require_secrets MACOS_SIGNING_CERTIFICATE MACOS_SIGNING_CERTIFICATE_PASSWORD
    printf '%s' "$MACOS_SIGNING_CERTIFICATE" | base64 -D > "$work/developer.p12"
    printf '%s\n' "$MACOS_SIGNING_CERTIFICATE_PASSWORD" | \
        "$RUNNER_TEMP/ludork/BuildTools/Toolchain/ludork-pack" macos-sign "${sign[@]}" "$app"
else
    echo "Using Ludork's ad hoc signature."
fi

archive="$RUNNER_TEMP/$(basename "$app" .app)-macos-arm64-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT.zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$archive"
ditto -x -k "$archive" "$work/check"
restored="$work/check/$(basename "$app")"
codesign --verify --deep --strict "$restored"
if [[ -n "$APP_STORE_CONNECT_PRIVATE_KEY" ]]; then
    xcrun stapler validate "$restored"
fi
echo "PACKAGE_PATH=$archive" >> "$GITHUB_ENV"
