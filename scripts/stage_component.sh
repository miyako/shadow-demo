#!/usr/bin/env bash
# Stage the pinned component release into Components/ and apply the local patch.
#
# The IDE does this by itself when the project is opened (Project/Sources/dependencies.json),
# but a headless tool4d run never fetches dependencies, so scripts/selftest.sh needs
# the folder on disk first. Re-running this script is safe: it stages from a clean copy.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="0.3.1"
REPO="miyako/shadow"
ASSET="shadow.zip"
PATCH="$ROOT/Documentation/patches/shadow-0.3.1-envelope.patch"
DEST="$ROOT/Components"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "==> fetching $REPO $VERSION $ASSET"
if command -v gh >/dev/null 2>&1; then
	gh release download "$VERSION" --repo "$REPO" --pattern "$ASSET" --output "$WORK/$ASSET" --clobber
else
	curl -fsSL -o "$WORK/$ASSET" \
		"https://github.com/$REPO/releases/download/$VERSION/$ASSET"
fi

unzip -q "$WORK/$ASSET" -d "$WORK/unpacked"

rm -rf "$DEST"
mkdir -p "$DEST"
cp -R "$WORK/unpacked/shadow.4dbase" "$DEST/shadow.4dbase"

# ZIP archives do not carry the executable bit; the CLI must stay executable.
chmod +x "$DEST/shadow.4dbase/Resources/bin/macOS/shadow-cli" 2>/dev/null || true
chmod +x "$DEST/shadow.4dbase/Resources/bin/Windows/shadow-cli.exe" 2>/dev/null || true

echo "==> applying $(basename "$PATCH")"
patch -p1 -d "$DEST" --silent < "$PATCH"

echo "==> staged $(basename "$DEST")/shadow.4dbase ($VERSION, patched)"
