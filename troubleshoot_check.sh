#!/usr/bin/env bash
set -euo pipefail

HDFS_LINK="/etc/alternatives/hdfs"
HDFS_TARGET="/opt/cloudera/parcels/CDH/bin/hdfs"

echo "HDFS_LINK_PRESENT=$( [ -L "$HDFS_LINK" ] && echo yes || echo no )"

ATLAS_LINES=$(grep -R "SparkAtlasEventTracker" /app/hadoop-config 2>/dev/null || true)
if [ -z "$ATLAS_LINES" ]; then
    echo "ATLAS_LISTENERS_PRESENT=no"
else
    echo "ATLAS_LISTENERS_PRESENT=yes"
fi
