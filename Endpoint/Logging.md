[Portfolio](../README.md) · [Endpoint](README.md)

# IR-003 | Endpoint security remediation and validation

**Azure SOC Endpoint Detection & Threat Intelligence Lab**
**Investigation** INV-008 / DET-002 · **Endpoint** vm-endpoint-01 · **Date** December 28, 2026 · **Times** UTC

## Outcome

Windows Security now records process arguments, and Windows Firewall now records allowed connections. Together, these logs linked all three test requests to their initiating processes. Defender network hunting returned two corresponding connections. The remaining request demonstrates the value of retaining local firewall evidence.

The assessment covers Windows Server 2022 Datacenter Azure Edition, build 20348, booted at 14:55:01. The operator confirmed the host and UTC time zone. The initial workstation output was excluded. Evidence consists of the operator’s PowerShell results, Defender hunting tables and investigation package extracts.

## Changes and verification

| Control | Baseline | Evidence after intervention | Assessment |
|---|---|---|---|
| Defender quick scan | Four interrupted scheduled attempts after December 23 | On-demand scan started at 19:15:16 and completed at 19:18:34. Events 1000 and 1001 shared the same scan ID. QuickScanAge fell from 5 to 0. | Manual scan passed. Scheduled reliability remains open. |
| Process creation | Success auditing enabled, command lines empty in reviewed 4688 records | Records 90871 and 90872 captured distinct CMD and PowerShell markers. Later curl records included arguments. | Command-line capture verified. Restrict Security log access because arguments can expose secrets. |
| Windows Firewall | All profiles enabled, allowed and dropped logging off, 4,096 KB limit | ActiveStore showed both logging flags enabled and 32,767 KB on all three profiles. pfirewall.log grew to 8,531 bytes. | Allowed logging verified. No DROP entry appeared in the sampled tail. |
| Prefetch | Package collection listed zero files | Live directory existed with zero entries. SysMain was running in automatic mode. Neither queried Prefetch setting returned an explicit value. | No change recommended. Cause of empty directory undetermined. |

## Correlation test

The operator issued three IPv4 HTTPS HEAD requests. Security event 4688 placed each curl.exe process under PowerShell PID 7148 in the same user session. The firewall recorded outbound ALLOW TCP entries from 10.50.1.4 to port 443. All three HTTP responses returned 200.

| Time | 4688 record | PID | Local port | Requested host | Firewall destination | Defender process | Defender network |
|---|---:|---:|---:|---|---|---|---|
| 19:43:40 | 90990 | 1860 | 57208 | example.com | 172.66.147.243 | Present | No match |
| 19:43:45 | 90994 | 1056 | 57209 | example.org | 104.20.26.136 | Present | Success |
| 19:43:50 | 91000 | 1836 | 57210 | www.microsoft.com | 184.24.66.114 | Present | Success |

The expanded 19:41–19:46 network search returned no match for the first destination, source port or PID. A leftanti join using DeviceId, PID and process creation time returned only PID 1860. This establishes a gap in the queried results. Its cause remains unknown. The sample is too small to estimate overall sensor coverage. These requests provide no evidence of an archive upload.

## Prefetch and alternative evidence

The live check corroborates the empty package listing. Blank registry output does not establish why Prefetch files were absent. I left SysMain and the registry unchanged. Event 4688 and Defender process records already corroborated execution. A BAM timestamp for PowerShell at 15:00:53 aligned within about one second of its 15:00:52 launch in the earlier DET-002 test. Amcache.hve, SRUDB.dat and the AppCompatCache key passed existence checks only. Their contents were not examined in this assessment.

## Follow-up register

1. **Scheduled scans.** On December 24, 25, 27 and 28, Defender reported RPC connection rundown within two seconds of scheduled scan task registration. Timing alone cannot establish the cause. Compare the next scheduled start and terminal event by scan ID with Task Scheduler history. Keep the existing task configuration until the cause is understood.
2. **Firewall drops.** Validate a known blocked test event independently of RDP and confirm a matching DROP row before claiming end-to-end coverage.
3. **Defender network visibility.** If the discrepancy recurs, preserve the local connection tuple and process creation time. Compare later hunting results and sensor health before assigning a cause.
4. **Containment readiness.** Completed in [IR-004](Containment.md).

## Technical references

- [Microsoft Learn — Defender scan troubleshooting](https://learn.microsoft.com/en-us/defender-endpoint/troubleshoot-mdav-scan-issues)
- [Microsoft Learn — Command-line process auditing](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/component-updates/command-line-process-auditing)
- [Microsoft Learn — Windows Firewall logging](https://learn.microsoft.com/en-us/windows/security/operating-system-security/network-security/windows-firewall/configure-logging)
- [Microsoft Learn — DeviceNetworkEvents schema](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-devicenetworkevents-table)
