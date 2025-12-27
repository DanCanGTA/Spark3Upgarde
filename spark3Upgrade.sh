#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_NAME="$(basename "$0")"

exec > >(tee "${SCRIPT_NAME}.log") 2> >(tee "${SCRIPT_NAME}.err" >&2)

. "$DIR/spark3Upgrade_config.sh"

NOT_REMOVE_SPARK2=false
if [[ "${1-}" == "--not_remove_spark2" ]]; then
    NOT_REMOVE_SPARK2=true
fi

echo "Starting Spark 3 Upgrade at $(date -u)"

check_out="$("$DIR/spark3Upgrade_check.sh" || true)"
echo "$check_out"

echo
echo "=== Applying Required Changes ==="

# Step 1: Backup
if ! ls -d "${HADOOP_CONF_DIR}.bk_spark3Upgrade_"* &>/dev/null; then
    cp -rp "$HADOOP_CONF_DIR" "${HADOOP_CONF_DIR}.${BACKUP_PREFIX}_$(date +%Y%m%d_%H%M%S)"
fi

# Step 2: Remove Spark 2
if ! $NOT_REMOVE_SPARK2; then
    if rpm -q "$SPARK2_PKG" &>/dev/null; then
        yum remove -y "$SPARK2_PKG"
    fi
else
    echo "Skipping Spark 2 removal due to flag."
fi

# Step 3: Install Spark 3
yum clean all
yum makecache
yum install -y "$SPARK3_CONF_PKG" "$SPARK3_CLIENT_PKG"

# Step 4: Jar patches
for entry in "${JAR_PATCHES[@]}"; do
    IFS='|' read -r src tgt <<< "$entry"
    cp -f "$CDH_JAR_DIR/$src" "$SPARK3_JAR_DIR/$tgt"
done

# Step 5: Cluster affinity (no execution, only availability)
if [ ! -x "$HADOOP_CONF_DIR/edle-cluster-caller.sh" ]; then
    echo "ERROR: cluster affinity script missing." >&2
    exit 1
fi

echo
echo "Re-running check..."
"$DIR/spark3Upgrade_check.sh"

echo "Spark 3 upgrade steps 1–5 completed."
