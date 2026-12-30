# Azure SOC investigation portfolio

**Joseph Parker** · Microsoft Defender for Endpoint · Windows Server 2022 · KQL · PowerShell

I deployed a Windows Server 2022 VM in Azure and onboarded it to Microsoft Defender for Endpoint. I wrote KQL detections that correlate file creation, process lineage and network connections by device ID, process ID and process creation time.

I validated the detections with controlled PowerShell tests, cross-checked Defender telemetry against Windows Security event 4688 and firewall logs, and tested endpoint isolation and recovery. The OSINT reports show how I used public intelligence to assess indicators from simulated tickets and recorded lab activity.

## OSINT and threat intelligence

I used public records to investigate four simulated tickets and to assess destinations from a live lab exercise. Each report includes the evidence, my decision and what could change it.

| Investigation | Analyst decision |
|---|---|
| [002 · Suspicious public IP](OSINT/INV-002-IP-reputation.md) | Investigate 23 failed RDP attempts. The source was a reported Tor exit node, and the ticket showed no successful session. |
| [003 · Suspicious domain](OSINT/INV-003-Domain-analysis.md) | Check the exact HTTP request before blocking a possible Windows connectivity probe. |
| [004 · Malware hash and SMB traffic](OSINT/INV-004-Malware-hash.md) | Escalate a WannaCry hash match and scope three peers. The evidence stops at connection attempts. |
| [005 · Scattered Spider and Octo Tempest](OSINT/INV-005-Threat-actor.md) | Investigate a possible help desk takeover while leaving attribution open. |
| [008 · Destination reputation](OSINT/INV-008-Destinations.md) | Keep shared CDN addresses unblocked after reviewing three curl commands. |

## Endpoint investigations

| Investigation | Evidence and outcome |
|---|---|
| [001 · Blocked PowerShell test](Endpoint/INV-001-PowerShell-block.md) | Matched the Defender process tree with local remediation events. |
| [006 · Who wrote response.html?](Endpoint/INV-006-Download-attribution.md) | The file appeared six seconds before curl started. PowerShell supplied the exact output path. |
| [008 · Did the archive leave the endpoint?](Endpoint/INV-008-Archive-staging.md) | Five connections followed a ZIP. The commands requested headers and showed no upload. |

## Follow one case from alert to closure

In **INV-008**, I tested a [custom detection](Detections/README.md), reconstructed the [process timeline](Endpoint/INV-008-Archive-staging.md), and [isolated and released the VM](Endpoint/Containment.md). The exercise ended with a [Benign Positive classification](Endpoint/Closure.md).

![Defender Case 3 closed as Benign Positive](Endpoint/Evidence/closure.png)

## Explore the technical work

- [OSINT reports and sources](OSINT/README.md) · Compare the reputation evidence behind each decision.
- [Endpoint response](Endpoint/README.md) · Review logging changes, isolation tests and recovery.
- [Detections and hunting](Detections/README.md) · Inspect both saved rules or [reproduce a missing network event offline](Detections/Replay/README.md).
- [Lab setup](Lab/README.md) · See the Azure configuration, onboarding evidence and [scope](Lab/Scope.md).
