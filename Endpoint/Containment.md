[Portfolio](../README.md) · [Endpoint](README.md)

# IR-004 | Endpoint containment and recovery

**SOC Endpoint Detection & Threat Intelligence Lab**
**Case** INV-008 · **Rule** DET-002 · **Date** December 28, 2026
**Asset** vm-endpoint-01 · Windows Server 2022 Datacenter Azure Edition

## Decision

**Recovery verified for the tested services and network paths.** Microsoft Defender for Endpoint completed both isolation and release. The operator lost RDP during isolation and regained access after release. Both outbound TCP tests failed during isolation and passed again after release. The Defender sensor and antivirus services remained running at all three checkpoints.

The analyst initiated containment as an authorized exercise following a custom alert for archive creation and subsequent network connections. The reviewed curl commands requested HTTP headers. The investigation found no evidence of an archive upload or malicious persistence in the reviewed artifacts.

## Timeline and evidence

| Time | Observation | Source |
|---|---|---|
| 20:14:52 | Both TCP/443 probes succeeded. Sense and WinDefend were running. | Pre-isolation PowerShell output |
| 20:23 | Isolate device showed Completed for vm-endpoint-01. | Defender Action Center history |
| 20:25:11 | The operator began testing through Azure Serial Console. Both hostnames resolved to IP addresses, but TCP connections failed. RDP disconnected. | Serial Console screenshot and operator confirmation |
| 20:30 | Stop isolation showed Completed for the same VM. | Defender Action Center history |
| 20:34:03 | Both TCP/443 probes succeeded again. The operator confirmed RDP access had returned. | Recovery PowerShell output and operator confirmation |

The VM used UTC. Action Center times are shown as displayed and treated as UTC based on their alignment with the VM evidence. The portal screenshot shows action update times to the minute. The two updates were **about seven minutes apart**. The successful probes were recorded about four minutes after the release update. Exact isolation enforcement, RDP reconnection time and recovery latency were not measured.

## Before, during and after

| Check | Before | During isolation | After release |
|---|---|---|---|
| RDP | Connected | Disconnected | Reconnected |
| example.com TCP/443 | Passed | Failed | Passed |
| www.microsoft.com TCP/443 | Passed | Failed | Passed |
| Sense and WinDefend | Running | Running | Running |
| Firewall profiles and allowed/blocked logging | Enabled on all three | Not sampled | Enabled on all three |

Azure Serial Console provided an independent way to observe the VM while RDP was unavailable. The results demonstrate containment on the tested paths. Other destinations and protocols were outside the test scope.

## Recovery checks and handoff

- Defender Antivirus, real-time protection, behavior monitoring and tamper protection reported enabled. Both signature age and quick scan age were zero days.
- Domain, Private and Public profiles retained LogAllowed and LogBlocked. The isolation test did not verify a firewall DROP record.
- Keep the interrupted scheduled scans and the unmatched Defender network event for PID 1860 in the IR-003 follow-up register. Neither affected the observed recovery checks.
- [Defender Case 3](Evidence/closure.png) subsequently showed Closed and Benign Positive. The case header does not establish individual alert dispositions.

## Suggested case note (posting unverified)

Authorized lab validation of DET-002 on vm-endpoint-01. The rule detected the intended archive and connection sequence. Defender completed isolation and release. Azure Serial Console confirmed the two tested outbound TCP connections failed during containment while security services remained running. Both connections and RDP recovered after release. No archive transfer or malicious persistence was established in the reviewed evidence.
