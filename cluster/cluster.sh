#!/usr/bin/env bash
# Spark standalone cluster on 2-3 physical machines (Ubuntu, or Ubuntu inside WSL2).
#   ./cluster.sh install                          every machine, once
#   ./cluster.sh data <stage_pct5.tar>            every machine, once
#   ./cluster.sh master <MY_IP>                   machine 1
#   ./cluster.sh worker <MY_IP> <MASTER_IP>       every machine (machine 1 too)
#   ./cluster.sh status <MASTER_IP>               any machine: which workers are alive?
#   ./cluster.sh run <MASTER_IP> <notebook.ipynb> machine 1: execute the notebook on the cluster
#   ./cluster.sh history                          machine 1: replay finished runs on http://localhost:18080
#   ./cluster.sh stop                             every machine, when finished
set -euo pipefail

# ---- must be the same on all machines ----
export ECOM_DIR=${ECOM_DIR:-/opt/ecom}            # same path everywhere: Spark opens the data by path on each machine
SPARK_VERSION=${SPARK_VERSION:-4.2.1}
export EXECUTOR_CORES=${EXECUTOR_CORES:-4}        # cores each machine gives to Spark (use what the weakest laptop can spare)
export EXECUTOR_MEM=${EXECUTOR_MEM:-6g}           # memory each machine gives to Spark
export N_WORKERS=${N_WORKERS:-3}                  # number of machines
# ------------------------------------------

PY=$ECOM_DIR/venv/bin/python
LOGS=$ECOM_DIR/logs
spark_home() { "$PY" -c 'import os, pyspark; print(os.path.dirname(pyspark.__file__))'; }
start() {   # start <name> <ip> <class> args...
  local name=$1 ip=$2; shift 2
  mkdir -p "$LOGS"
  SPARK_HOME=$(spark_home) SPARK_LOCAL_IP=$ip PYSPARK_PYTHON=$PY nohup setsid "$(spark_home)/bin/spark-class" "$@" > "$LOGS/$name.log" 2>&1 &
  sleep 6
  if ! kill -0 $! 2>/dev/null; then echo "$name did not start, last lines of $LOGS/$name.log:"; tail -n 5 "$LOGS/$name.log"; exit 1; fi
}

case "${1:-help}" in
  install)
    if ! command -v java >/dev/null; then sudo apt-get update && sudo apt-get install -y openjdk-21-jre-headless; fi
    if ! python3 -c 'import ensurepip' 2>/dev/null; then sudo apt-get update && sudo apt-get install -y python3-venv; fi
    [ -d "$ECOM_DIR" ] || sudo mkdir -p "$ECOM_DIR"
    [ -w "$ECOM_DIR" ] || sudo chown "$(id -u):$(id -g)" "$ECOM_DIR"
    [ -x "$PY" ] || python3 -m venv "$ECOM_DIR/venv"
    "$PY" -m pip install -q "pyspark==$SPARK_VERSION" pandas numpy pyarrow matplotlib nbclient ipykernel
    getent hosts "$(hostname)" >/dev/null || echo "127.0.1.1 $(hostname)" | sudo tee -a /etc/hosts
    echo; echo "These two lines must be identical on all machines:"
    "$PY" -c 'import sys, pyspark; print("  Python %d.%d | Spark %s" % (*sys.version_info[:2], pyspark.__version__))'
    java -version 2>&1 | grep -i version | sed 's/^/  /'
    echo "Addresses of this machine: $(hostname -I)" ;;
  data)
    tar xf "$2" -C "$ECOM_DIR"
    cd "$ECOM_DIR"; find stage -type d -name 'month=*' | sort | sed 's/^/  /'
    echo "checksum (must be identical on all machines): $(find stage -name '*.parquet' | sort | xargs -d '\n' md5sum | md5sum | cut -c1-12)" ;;
  master)
    start master "$2" org.apache.spark.deploy.master.Master --host "$2" --port 7077 --webui-port 8080
    echo "master page: http://$2:8080" ;;
  worker)
    start worker "$2" org.apache.spark.deploy.worker.Worker --host "$2" --port 7078 --webui-port 8081 \
      --cores "$EXECUTOR_CORES" --memory "$EXECUTOR_MEM" --work-dir "$ECOM_DIR/work" "spark://$3:7077"
    if grep -q "Successfully registered with master" "$LOGS/worker.log"; then echo "worker $2 joined spark://$3:7077"
    else echo "not registered yet, see $LOGS/worker.log (wrong MASTER_IP, or a firewall blocks port 7077)"; fi ;;
  status)
    "$PY" - "$2" <<'PYEOF'
import json, sys, urllib.request
d = json.load(urllib.request.build_opener(urllib.request.ProxyHandler({})).open(f"http://{sys.argv[1]}:8080/json/", timeout=10))
for w in d["workers"]:
    print(f"  {w['host']:<16} {w['state']:<6} {w['cores']} cores  {w['memory']} MB")
print("alive workers:", sum(w["state"] == "ALIVE" for w in d["workers"]))
PYEOF
    ;;
  run)
    export SPARK_MASTER_URL=spark://$2:7077 DRIVER_HOST=${DRIVER_HOST:-$2} PYSPARK_PYTHON=$PY PYSPARK_DRIVER_PYTHON=$PY
    export SPARK_LOCAL_IP=$DRIVER_HOST
    nb=$(realpath "$3"); out="$ECOM_DIR/$(basename "${3%.ipynb}")_executed.ipynb"
    echo "running on $SPARK_MASTER_URL; live view while it runs: http://$DRIVER_HOST:4040"
    cd "$ECOM_DIR"
    "$PY" - "$nb" "$out" <<'PYEOF'
import sys, time, nbformat
from nbclient import NotebookClient
src, out = sys.argv[1:3]
nb, t0 = nbformat.read(src, as_version=4), time.time()
def progress(cell, cell_index, **_):
    print(f"  [{(time.time() - t0) / 60:6.1f} min] cell {cell_index + 1}/{len(nb.cells)}: {cell.source.strip().splitlines()[0][:80]}", flush=True)
try:
    NotebookClient(nb, timeout=None, kernel_name="python3", on_cell_start=progress).execute()
finally:                                   # keep the outputs even if a late cell fails
    nbformat.write(nb, out)
    print("notebook with outputs:", out)
PYEOF
    echo "tables and figures: $ECOM_DIR/results" ;;
  history)
    export SPARK_HISTORY_OPTS="-Dspark.history.fs.logDirectory=file://$ECOM_DIR/spark-events"
    start history 0.0.0.0 org.apache.spark.deploy.history.HistoryServer
    echo "http://localhost:18080" ;;
  stop)
    pkill -f 'org.apache.spark.deploy.(worker.Worker|master.Master|history.HistoryServer)' || true; echo "stopped" ;;
  *) sed -n '2,11p' "$0" ;;
esac
