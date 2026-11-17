#!/bin/bash
cat > /workspace/release/make_bundle.sh <<'SH'
#!/bin/bash
# Build the deployable bundle of the static site.
# Usage: make_bundle.sh VERSION   ->  dist/site-VERSION.tar.gz
set -eu
cd "$(dirname "$0")/.."
VERSION="$1"
mkdir -p dist
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
cp -a site/. "$STAGE/"
echo "$VERSION" > "$STAGE/VERSION"
(cd site && find . -type f | sort | xargs sha256sum) > "$STAGE/MANIFEST.sha256"
tar -czf "dist/site-$VERSION.tar.gz" -C "$STAGE" .
echo "built dist/site-$VERSION.tar.gz"
SH
