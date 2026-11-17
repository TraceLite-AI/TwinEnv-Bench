#!/bin/bash
cd /workspace
cat > ci/steps/size-budget.sh <<'S'
#!/bin/sh
# Fail if the release bundle is larger than BUNDLE_BUDGET bytes.
total=0
for s in $(find "$BUNDLE_DIR" -type f -exec stat -c %s {} +); do
    total=$((total + s))
done
if [ "$total" -gt "$BUNDLE_BUDGET" ]; then
    echo "size-budget: $total bytes exceeds budget $BUNDLE_BUDGET"
    exit 1
fi
echo "size-budget: ok $total bytes"
S
echo size-budget >> ci/pipeline.txt
