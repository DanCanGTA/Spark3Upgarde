#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/spark3Upgrade_config.sh"

status=0

echo "=== Step 1: Backup Check ==="
if ls -d "${HADOOP_CONF_DIR}.bk_spark3Upgrade_"* &>/dev/null; then
    echo "Backup already exists."
    echo "Backup change is already done."
else
    echo "Backup not found."
    echo "Backup is yet to change."
    status=1
fi

echo
echo "=== Step 2: Spark 2 Removal Check ==="
if rpm -q "$SPARK2_PKG" &>/dev/null; then
    echo "Spark 2 package is still installed."
    echo "Spark 2 removal is yet to change."
    status=1
else
    echo "Spark 2 package already removed."
    echo "Spark 2 removal change is already done."
fi

echo
echo "=== Step 3: Spark 3 Package Check ==="
missing=0
for pkg in "$SPARK3_CONF_PKG" "$SPARK3_CLIENT_PKG"; do
    if rpm -q "$pkg" &>/dev/null; then
        echo "Installed: $pkg"
    else
        echo "Missing: $pkg"
        missing=1
    fi
done
if [ $missing -eq 0 ]; then
    echo "Spark 3 installation change is already done."
else
    echo "Spark 3 installation is yet to change."
    status=1
fi

echo
echo "=== Step 4: Jar Patch Check ==="
patch_needed=0
for entry in "${JAR_PATCHES[@]}"; do
    IFS='|' read -r src tgt <<< "$entry"
    if [ -f "$SPARK3_JAR_DIR/$tgt" ]; then
        echo "Patched jar present: $tgt"
    else
        echo "Missing patched jar: $tgt"
        patch_needed=1
    fi
done
if [ $patch_needed -eq 0 ]; then
    echo "Security patch change is already done."
else
    echo "Security patch is yet to change."
    status=1
fi

echo
echo "=== Step 5: Cluster Affinity Script Check ==="
if [ -x "$HADOOP_CONF_DIR/edle-cluster-caller.sh" ]; then
    echo "Cluster affinity script exists."
    echo "Cluster affinity change is already done (script available)."
else
    echo "Cluster affinity script missing."
    echo "Cluster affinity is yet to change."
    status=1
fi

exit $status
