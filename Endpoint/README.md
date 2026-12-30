[Portfolio](../README.md)

# Endpoint investigations

| Report | Evidence to review |
|---|---|
| [INV-001 · PowerShell block](INV-001-PowerShell-block.md) | Defender alert tree and local remediation |
| [INV-006 · Download attribution](INV-006-Download-attribution.md) | Process, network and file timestamps |
| [INV-008 · Archive staging](INV-008-Archive-staging.md) | Five child processes and one grouped alert |

## INV-008 from archive creation to release

| Decision | What changed my assessment |
|---|---|
| Investigate | [Five child connections followed a ZIP](INV-008-Archive-staging.md). The behavior justified reviewing possible staging. |
| Tune | [A two-shell test](../Detections/README.md) showed why the writing process must match the network child's parent. |
| Assess | [External intelligence](../OSINT/INV-008-Destinations.md) provided destination context. The command lines and authorized test scope carried more weight. |
| Improve visibility | [Local auditing and firewall changes](Logging.md) allowed me to recover evidence for a request missing from the network query. |
| Contain | I used isolation as a planned exercise. [Serial Console](Evidence/isolation.png) preserved access for verification. |
| Recover | Both probes passed again and RDP returned. [Case 3](Closure.md) closed as Benign Positive. |

The strongest result was the ability to substantiate a connection from independent records when the EDR network query returned no corresponding event.
