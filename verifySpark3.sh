#!/usr/bin/env bash
set -euo pipefail

SCRIPT_NAME="$(basename "$0")"
exec > >(tee "${SCRIPT_NAME}.log") 2> >(tee "${SCRIPT_NAME}.err" >&2)

SPARK_ENV="/app/spark3_configs/spark3.env"
SPARK_BIN="/opt/cloudera/parcels/SPARK3/lib/spark3/bin/spark-shell"

echo "=== Step 6: Spark 3 Environment Check ==="
if [ -f "$SPARK_ENV" ]; then
    echo "Spark 3 env file exists."
else
    echo "Missing Spark 3 env file." >&2
    exit 1
fi

echo
echo "=== Step 7: Spark Shell Version Check ==="
if "$SPARK_BIN" --version 2>&1 | grep -q "version 3.3.2"; then
    echo "Spark 3.3.2 verified."
else
    echo "Spark 3.3.2 NOT detected." >&2
    exit 1
fi

