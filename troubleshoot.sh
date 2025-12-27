#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_NAME="$(basename "$0")"

exec > >(tee "${SCRIPT_NAME}.log") 2> >(tee "${SCRIPT_NAME}.err" >&2)

out="$("$DIR/troubleshoot_check.sh")"
echo "$out"

if echo "$out" | grep -q "HDFS_LINK_PRESENT=no"; then
    ln -sf /opt/cloudera/parcels/CDH/bin/hdfs /etc/alternatives/hdfs
fi

if echo "$out" | grep -q "ATLAS_LISTENERS_PRESENT=yes"; then
    find /app/hadoop-config -name spark-defaults.conf -exec \
        sed -i '/SparkAtlasEventTracker/d' {} \;
fi

echo "Troubleshooting completed."
