# Running the project on a physical Spark cluster (bonus)

Three laptops on one network. Laptop 1 runs the Spark master, the notebook (driver) and a worker; laptops 2 and 3 run a worker each. Two laptops also work: set `N_WORKERS=2`.

| File | Purpose |
|---|---|
| `cluster.sh` | Installs Spark, starts master and workers, runs the notebook |
| `../notebooks/segment_aware_recommender_pyspark.ipynb` | The project notebook. With `SPARK_MASTER_URL` set (the script does it) it runs on machines without a shared disk and adds section 10 (evidence and worker scaling) |

Use personal laptops only. Step 1 opens inbound ports, which a company-managed laptop may forbid or block. Work on a home router or a phone hotspot, not on university Wi-Fi, which often stops laptops from reaching each other. This Spark setup has no password, so stop it when you are done.

## 1. Network (each laptop, once)

**Windows 11 (22H2 or later) with WSL2 Ubuntu 24.04.** Create `C:\Users\<you>\.wslconfig`:

```
[wsl2]
networkingMode=mirrored
memory=12GB
```

Then, in PowerShell as administrator:

```powershell
Set-NetFirewallHyperVVMSetting -Name '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}' -DefaultInboundAction Allow
wsl --shutdown
```

**Ubuntu installed directly:** nothing to do. **Windows 10:** use an Ubuntu 24.04 virtual machine with a *bridged* network adapter.

Check: `hostname -I` shows the laptop's Wi-Fi address (for example 192.168.1.20), and each laptop can `ping` the other two.

## 2. Install (each laptop, once)

Clone the repository inside Ubuntu and work in this folder:

```bash
cd cluster
./cluster.sh install
```

The Python and Spark versions it prints must be the same on all laptops.

## 3. Data (each laptop, once)

The 5% sample is already on your Google Drive. Pack it once, in Colab with Drive mounted:

```
!tar cf /content/drive/MyDrive/ecom/stage_pct5.tar -C /content/drive/MyDrive/ecom stage/pct=5
```

Download that file (about 0.5 GB) to every laptop, then:

```bash
./cluster.sh data stage_pct5.tar
```

The checksum it prints must be the same on all laptops.

## 4. Start the cluster

Pick values that the weakest laptop can spare, and use the same ones everywhere:

```bash
export EXECUTOR_CORES=4 EXECUTOR_MEM=6g N_WORKERS=3
```

| Laptop | Command |
|---|---|
| 1 | `./cluster.sh master <IP1>` |
| 1 | `./cluster.sh worker <IP1> <IP1>` |
| 2 | `./cluster.sh worker <IP2> <IP1>` |
| 3 | `./cluster.sh worker <IP3> <IP1>` |
| 1 | `./cluster.sh status <IP1>` should print `alive workers: 3` |

Laptop 1 also needs 4 GB for the driver, so give this role to the one with the most memory. Keep the terminals open (WSL shuts down without one), plug in the chargers and turn off sleep.

## 5. Run

On laptop 1, in the terminal where you set the three values:

```bash
./cluster.sh run <IP1> ../notebooks/segment_aware_recommender_pyspark.ipynb
```

If the run stops half-way, the outputs so far are still saved. If a laptop drops out, start the run again: the laptops keep parts of the data locally, so the others cannot continue without it.

**Sample size.** The 5% sample was chosen to fit Colab and may be too small to show a clear speed-up on three laptops. If you have time, stage a 10% or 20% sample in Colab (set `USER_SAMPLE_PCT`, run sections 0-2), pack `stage/pct=<N>` as in step 3, and set the same `USER_SAMPLE_PCT` in the notebook. "The cluster handled a sample that Colab could not" is also a strong argument for the paper.

## 6. Collect the proof

**While it runs**

1. Screenshot of `http://<IP1>:8080`: the workers with their different addresses, and the running application.
2. Screenshot of `http://<IP1>:4040`, tab *Executors*: completed tasks and shuffle volume per address.
3. One photo with all laptops, the master page visible on one screen and `htop` on the others.
4. A 1-2 minute screen recording that shows 1 and 2 with the task counts going up.

**Written by the run itself, in `/opt/ecom/`**

| File | What it proves |
|---|---|
| `results/<run>_cluster/cluster_machines.csv` | Hostname, CPU model, cores and RAM, read by tasks inside each machine |
| `results/<run>_cluster/cluster_pipeline_executors.csv` | Tasks, run time and shuffle volume per machine for the pipeline |
| `results/<run>_cluster/scalability_workers.csv`, `.png` | Run time on 1, 2 and 3 machines, speed-up, efficiency |
| `results/<run>_cluster/run_info.json` | Master address, application id, start and end time |
| `spark-events/` | Spark's own log of every task and the machine that ran it. Anyone can replay it with `./cluster.sh history` |
| `segment_aware_recommender_pyspark_executed.ipynb` | The notebook with all outputs |

Put these in the repository under `results/cluster/`. Zip `spark-events` first; GitHub rejects files above 100 MB, so use a Drive link if the zip is larger.

## 7. What to change in the paper

- **3.7 Implementation:** add the cluster (table from `cluster_machines.csv`, network type, Spark version, cores and memory per worker).
- **4.7 Scalability:** add the table and figure from `scalability_workers`, and compare the 1-machine row with the Colab numbers.
- Remove "All results come from a single machine" (4.7) and "multi-node cluster experiments" (future work).
- Report the speed-up you measured, even if it is modest. Over Wi-Fi, ALS exchanges a lot of data between machines, and explaining that is a good result.
- ALS numbers change slightly on a different number of partitions. Take all quality numbers in the paper from one run, either Colab or cluster.

## 8. If something fails

| Symptom | Cause |
|---|---|
| Worker says "not registered yet" | Wrong `<IP1>`, or the firewall step was skipped on laptop 1 |
| `Initial job has not accepted any resources` | `EXECUTOR_MEM` or `EXECUTOR_CORES` differ between the laptops |
| Workers are alive, but executors keep restarting | Laptops 2 and 3 cannot reach laptop 1: check the firewall step on laptop 1 |
| `File ... does not exist` during a stage | The data step was skipped on one laptop |
| `Python in worker has different version` | Different Ubuntu versions |
| `expected 3 machine(s), Spark used 2`, or lost blocks | One laptop went to sleep or left the network: run `status`, then start again |

## 9. Clean up

`./cluster.sh stop` on every laptop. On Windows, close the firewall again:

```powershell
Set-NetFirewallHyperVVMSetting -Name '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}' -DefaultInboundAction Block
```
