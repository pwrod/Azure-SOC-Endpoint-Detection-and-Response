"""Compare a single host's three process/firewall records with Defender network rows."""
import csv
from pathlib import Path

EVIDENCE = Path(__file__).resolve().parent / "Evidence"


def read(name):
    with (EVIDENCE / name).open(encoding="utf-8", newline="") as data:
        return list(csv.DictReader(data))


def key(row):
    return tuple(row[field] for field in
                 ("curl_pid", "source_port", "destination_ip", "destination_port"))


def unmatched(local, network):
    # In this small sample, the process and connection times match to the second.
    seen = {(key(r), r["process_start_utc"], r["timestamp_utc"]) for r in network}
    return [r for r in local if (key(r), r["timestamp_utc"], r["timestamp_utc"]) not in seen]


if __name__ == "__main__":
    local = read("firewall-process.csv")
    network = read("defender-network.csv")
    missing = unmatched(local, network)
    print(f"Matched {len(local)-len(missing)} of {len(local)} local rows")
    for row in missing:
        print(f"Unmatched PID {row['curl_pid']} at {row['timestamp_utc']} "
              f"from port {row['source_port']} to {row['destination_ip']}:{row['destination_port']}")
    if len(local) != 3 or len(network) != 2 or [r["curl_pid"] for r in missing] != ["1860"]:
        raise SystemExit("Unexpected result for the supplied lab extracts")
