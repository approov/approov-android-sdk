#!/usr/bin/env bash
# Makes the signed Maven bundle of the Approov Android SDK in .maven/bundle, in the Maven repository layout.
#
# usage: PGP_KEY_ID=... GPG_PASSWORD=... .maven/build-and-sign.sh <version>
set -euo pipefail

version="${1:-}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-(alpha|beta|rc)\.[0-9]+)?$ ]]; then
    echo "usage: $0 <version>, such as 3.7.0 or 3.8.0-beta.1" >&2
    exit 2
fi
: "${PGP_KEY_ID:?is not set}" "${GPG_PASSWORD:?is not set}"

here="$(cd "$(dirname "$0")" && pwd)"
sdk="$here/../approov-sdk"
name="approov-android-sdk-$version"
target="$here/bundle/io/approov/approov-android-sdk/$version"
rm -rf "$here/bundle"
mkdir -p "$target"

cp "$sdk/approov-sdk.aar" "$target/$name.aar"
cp "$sdk/javadoc.jar" "$target/$name-javadoc.jar"
sed "s/VERSION_PLACEHOLDER/$version/g" "$sdk/pom.xml" > "$target/$name.pom"

for file in "$target/$name.aar" "$target/$name-javadoc.jar" "$target/$name.pom"; do
    # the passphrase goes through stdin, never the command line
    printf '%s' "$GPG_PASSWORD" | gpg --batch --yes --pinentry-mode loopback --passphrase-fd 0 \
        --local-user "$PGP_KEY_ID" --armor --detach-sign --output "$file.asc" "$file"
    md5sum "$file" | awk '{ print $1 }' > "$file.md5"
    for bits in 1 256 512; do
        shasum -a "$bits" "$file" | awk '{ print $1 }' > "$file.sha$bits"
    done
done
echo "signed bundle of $version in $here/bundle"
