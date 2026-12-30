[Portfolio](../README.md) · [Endpoint](README.md)

# INV-008 | Did the archive leave the endpoint?

**Defender Case 3 · Medium · Closed · Benign Positive**

## Investigative decision

I treated archive creation followed by network traffic as a reason to investigate. Confirming an upload would require evidence linking the file to outbound data, such as an upload command, application records or server-side receipt. The recorded curl commands used the HTTP HEAD option and contained no archive argument.

## Separate the test runs

On December 23, the simulation produced 20 synthetic text files, a 3,438-byte archive named Business_Records.zip and a completion marker. PowerShell PID 6328 launched three curl processes and a separate cmd.exe process that wrote the marker. The hash on the cmd.exe alert evidence differed from the archive hash. I kept the two artifacts separate.

On December 28, I validated the grouped rule with a new archive. Windows event 4688 and the Defender investigation package corroborated the PowerShell launch.

| UTC | Evidence | Interpretation |
|---|---|---|
| 14:56:05 | Security 4624 and 4672 | The authorized RDP session received administrative privileges. |
| 14:56:09 | Security 4688, record 87698 | Explorer PID 6612 started in that session. |
| 15:00:52 | Security 4688, record 88435 | Explorer launched PowerShell PID 3120. The package snapshot matched the PID, parent and launch time. |
| 15:01:07 | Defender file telemetry | PowerShell created Final_Validation.zip, 2,395 bytes. |
| 15:01:28–15:01:49 | Security 4688, records 88442–88446 and Defender hunting | Five curl children ran. The grouped result contained five connections to five distinct IPs on TCP/443. |
| 15:01 | Defender alert queue | One medium alert appeared for the final run. |
| 16:35 onward | Investigation package collection | The snapshot still contained PowerShell. The five short-lived children were absent. Historical events preserved their launches. |

The grouped result contained four populated domain names. The five command lines supplied the requested hosts. I did not infer PID-to-IP mappings from the ordering of aggregated arrays.

## Why the join keys matter

PID 4752 belonged to SenseNDR.exe at 14:55:30 and curl.exe at 15:01:49. PID 3640 belonged to wsqmcons.exe at 15:00:34 and curl.exe one minute later. The [hunt](../Detections/KQL/archive-network.kql) uses device, PID and creation time to distinguish those instances.

## Scope and disposition

The session-specific search returned no service installations or scheduled task changes for the selected event IDs. All six task creations reviewed across the retained log described Defender scheduled scans. This scoped review found no evidence of malicious persistence. The same logon session later ran a separate firewall test under PowerShell PID 7148. I kept those events out of the archive timeline.

After [restoring command-line and firewall visibility](Logging.md), I tested [containment and recovery](Containment.md). The final [case header](Evidence/closure.png) confirms the case disposition. Individual alert classifications and a posted closure note remain unverified.

## Detection mapping

The alert used Collection, Data Staged (T1074), Local Data Staging (T1074.001), Archive Collected Data (T1560) and Archive via Utility (T1560.001). These were labels on the simulated detection. A ZIP filename alone cannot establish which compression utility ran. The evidence did not support assigning an exfiltration technique.

[Intelligence summary](../OSINT/INV-008-Destinations.md) · [Final validation KQL](../Detections/KQL/DET-002-validation.kql) · [Case closure](Closure.md)

## Supporting evidence

[Marker KQL](../Detections/KQL/SOC-LAB-008-Suspicious-Data-Staging.kql) · [Behavioral KQL](../Detections/KQL/DET-002-Archive-Followed-By-Network-Activity.kql) · [Grouped validation row](../Detections/Evidence/DET-002-validation.csv)

[EVD-082](../Detections/Evidence/082.png) — The continuous marker rule used the Collection category.

**EVD-083** — The December 23 marker alert appeared in the Defender queue.

![The December 23 marker alert appeared in the Defender queue.](../Detections/Evidence/083.png)

**Final alert** — One medium alert appears in the December 28 validation window.

![One medium alert appears in the December 28 validation window.](../Detections/Evidence/final.png)
