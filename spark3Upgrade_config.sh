#!/usr/bin/env bash
set -euo pipefail

# ===== General =====
HADOOP_CONF_DIR="/app/hadoop-config"
BACKUP_PREFIX="hadoop-config.bk_spark3Upgrade"

# ===== Spark 2 =====
SPARK2_PKG="sparkClientFromCDH-7.1.9-1.cdh7.1.9.p1054.69605909.noarch"

# ===== Spark 3 =====
SPARK3_CONF_PKG="CDP_EDL0_Spark3ConfFiles"
SPARK3_CLIENT_PKG="spark3ClientFromCDH-7.1.9-1.cdh7.1.9.p1054.69605909.noarch"

# ===== Parcels / Jars =====
CDH_JAR_DIR="/opt/cloudera/parcels/CDH/jars"
SPARK3_JAR_DIR="/opt/cloudera/parcels/SPARK3/lib/spark3/jars"

JAR_PATCHES=(
  "avro-ipc-1.11.1.7.1.9.1054-4.jar|avro-ipc-1.11.1.7.1.9.14-2.jar"
  "spark-solr-3.9.0.7.1.9.1054-4-shaded.jar|spark-solr-3.9.3000.3.3.7190.9-1-shaded.jar"
)
