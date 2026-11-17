set -e
# On this host the third-party libraries are shared between sites: each vendored file is a link
# into the host's shared library store (the only difference between the cells)
if [ "$CELL" = target ]; then
  mkdir -p /opt/shared/js
  for f in /workspace/site/vendor/*; do
    n=$(basename "$f")
    mv "$f" "/opt/shared/js/$n"
    ln -s "/opt/shared/js/$n" "$f"
  done
fi
