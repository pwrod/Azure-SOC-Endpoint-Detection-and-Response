[Portfolio](../../README.md)

# Reproduce the missing network match

Run from the repository root with Python 3.8 or newer. The [comparison script](compare.py) uses only the standard library. It makes no network calls.

```sh
python Detections/Replay/compare.py
```

Expected output

```text
Matched 2 of 3 local rows
Unmatched PID 1860 at 2026-12-28T19:43:40Z from port 57208 to 172.66.147.243:443
```

The [local table](Evidence/firewall-process.csv) combines the three event 4688 and outbound ALLOW records. The [Defender table](Evidence/defender-network.csv) contains the two network query rows. These are transcriptions of one test on one host. The script does not read the verdict column of the [combined analyst table](Evidence/correlation.csv).

The script tests exact UTC seconds, child PID, source port and destination tuple. In this sample, process and connection timestamps agreed to the displayed second. A real multi-host comparison should include device identity, preserve timestamp precision and allow for process-to-network delay. The original [leftanti query](../KQL/unmatched-curl.kql) separately compared Defender process and network rows using process creation time.

## Optional live review

[baseline.ps1](../../Lab/baseline.ps1) packages the original Windows checks as a read-only helper. Inspect the script before running it on an authorized Windows lab host. The helper itself was assembled after the exercise and has not been run on the VM. It assumes an English audit policy name and defaults to the original host. Avoid forwarding raw output to a public repository.
