#!/usr/bin/env bash
set -e

REPO=$1
CASK_FILE=$2

if [ -z "$REPO" ] || [ -z "$CASK_FILE" ]; then
    echo "Usage: $0 <owner/repo> <cask-file>"
    exit 1
fi

# 1. Get latest version from GitHub
# Authenticate when a token is available: anonymous API calls are limited to
# 60 requests/hour per IP, which shared CI runners exhaust easily.
AUTH_HEADER=()
if [ -n "$GITHUB_TOKEN" ]; then
    AUTH_HEADER=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi

LATEST_VERSION=$(curl -s "${AUTH_HEADER[@]}" "https://api.github.com/repos/$REPO/releases/latest" | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')

if [ -z "$LATEST_VERSION" ]; then
    echo "Error: Could not resolve latest release for $REPO"
    exit 1
fi
VERSION_CLEAN=${LATEST_VERSION#v}

CURRENT_VERSION=$(grep -E '^[[:space:]]*version "' "$CASK_FILE" | sed -E 's/.*"([^"]+)".*/\1/')

echo "Checking $REPO: Current $CURRENT_VERSION, Latest $VERSION_CLEAN"

if [ "$CURRENT_VERSION" == "$VERSION_CLEAN" ]; then
    echo "$REPO is up to date."
    exit 0
fi

echo "Updating $CASK_FILE to $VERSION_CLEAN..."

# 2. Update version in cask
OLD_VERSION_ESC=$(echo "$CURRENT_VERSION" | sed 's/\./\\./g')
if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' "s/version \"$OLD_VERSION_ESC\"/version \"$VERSION_CLEAN\"/g" "$CASK_FILE"
else
    sed -i "s/version \"$OLD_VERSION_ESC\"/version \"$VERSION_CLEAN\"/g" "$CASK_FILE"
fi

# 3. Update SHA256 for the download URL
# Extract the url template and resolve version interpolation
URL_TEMPLATE=$(grep -E '^[[:space:]]*url "' "$CASK_FILE" | sed -E 's/.*"([^"]+)".*/\1/')
URL_TEMPLATE=$(echo "$URL_TEMPLATE" | sed "s/#{version}/$VERSION_CLEAN/g")

# -f matters: without it a missing asset hashes GitHub's 404 page, and the
# workflow commits a cask that can never install.
sha_of() {
    local url=$1 tmp sum
    echo "Fetching $url..." >&2
    tmp=$(mktemp)
    if ! curl -fsSL "$url" -o "$tmp"; then
        rm -f "$tmp"
        echo "Error: Could not download $url" >&2
        return 1
    fi
    sum=$(shasum -a 256 "$tmp" | cut -d ' ' -f 1)
    rm -f "$tmp"
    echo "$sum"
}

sed_inplace() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' -E "$1" "$CASK_FILE"
    else
        sed -i -E "$1" "$CASK_FILE"
    fi
}

# A cask with `arch arm: "...", intel: "..."` ships one download per arch and
# keeps both sums on one line: `sha256 arm: "...", intel: "..."`.
ARCH_LINE=$(grep -E '^[[:space:]]*arch arm: "[^"]+", intel: "[^"]+"' "$CASK_FILE" || true)
if [ -n "$ARCH_LINE" ]; then
    ARM=$(echo "$ARCH_LINE" | sed -E 's/.*arm: "([^"]+)".*/\1/')
    INTEL=$(echo "$ARCH_LINE" | sed -E 's/.*intel: "([^"]+)".*/\1/')
    ARM_SHA=$(sha_of "${URL_TEMPLATE//\#\{arch\}/$ARM}")
    INTEL_SHA=$(sha_of "${URL_TEMPLATE//\#\{arch\}/$INTEL}")
    echo "New SHA256: arm $ARM_SHA, intel $INTEL_SHA"
    sed_inplace "s/sha256 arm: \"[a-f0-9]+\", intel: \"[a-f0-9]+\"/sha256 arm: \"$ARM_SHA\", intel: \"$INTEL_SHA\"/"
else
    SHA256=$(sha_of "$URL_TEMPLATE")
    echo "New SHA256: $SHA256"
    sed_inplace "s/sha256 \"[a-f0-9]+\"/sha256 \"$SHA256\"/"
fi

echo "Successfully updated $CASK_FILE"
