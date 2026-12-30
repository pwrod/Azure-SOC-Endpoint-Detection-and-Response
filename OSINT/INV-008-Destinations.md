[Portfolio](../README.md) · [OSINT](README.md)

# INV-008 · Should the SOC block these destinations?

**Alert** — Suspicious Data Staging Activity
**Endpoint** — `vm-endpoint-01` · **Account** — `azureuser`
**Lookup date and time (UTC)** — 2026-12-24 15:00 (analyst notes)
**Review date** — 2026-12-25

**Decision — Low risk in this exercise.** No destination warrants blocking based on the reviewed evidence. The endpoint records support local staging and three outbound connections. They provide no evidence that the ZIP was transferred.

## 1. Verified Defender evidence

On December 23, 2026, Defender recorded PowerShell PID 6328 creating `Business_Records.zip` (3,438 bytes) at 23:27:30 UTC. The same PowerShell instance launched the three curl processes below. Each command used `-I --max-time 15`. Defender recorded `ConnectionSuccess` over TCP port 443 for all three.

| Time (UTC) | curl PID | Destination IP | Defender RemoteUrl | Host in command line |
|---|---:|---|---|---|
| 23:27:45 | 5552 | 172.66.147.243 | example.com | example.com |
| 23:27:50 | 576 | 104.20.26.136 | example.org | example.org |
| 23:27:55 | 1648 | 23.47.22.21 | Empty | www.microsoft.com |

The first two hostnames appear in both the command line and Defender’s network record. For PID 1648, the command identifies the intended host. The network record alone establishes only the destination IP and port. No network event in the targeted export was attributed directly to PowerShell PID 6328 or cmd.exe PID 5548.

**Internal sources** — `File activity discovery.csv`, `Surrounding Process Activity.csv` and `Targeted Network Investigation.csv`. The process and network records agree on device, executable, PID, process creation time and executable hash.

## 2. IP intelligence

The table preserves the analyst’s recorded results. Reputation scores can change. The links point to live records and the scores were not independently reproduced.

| Finding | 172.66.147.243 | 104.20.26.136 | 23.47.22.21 |
|---|---|---|---|
| VirusTotal detections | 1/92 | 0/92 | 0/92 |
| Last analysis reported | 2026-12-24 | 2026-12-24 | 2026-12-25, after the recorded lookup. Excluded from the decision. |
| AbuseIPDB confidence | 0% | 0% | 0% |
| Reports and window | 6 in 180 days | 0, window unspecified | 0, window unspecified |
| ASN | AS13335 | AS13335 | AS16625 |
| Organization | Cloudflare | Cloudflare | Akamai Technologies |
| Country per IPinfo | United States | United States | United States |
| Infrastructure | CDN / hosting | CDN / hosting | CDN / hosting |
| Incident risk | Low. Retain the isolated detection for context. | Low. Command and network hostname agree. | Low. Intended host supported by command line only. |
| Sources | [IPinfo](https://ipinfo.io/172.66.147.243) · [AbuseIPDB](https://www.abuseipdb.com/check/172.66.147.243) · [VirusTotal](https://www.virustotal.com/gui/ip-address/172.66.147.243/detection) | [IPinfo](https://ipinfo.io/104.20.26.136) · [AbuseIPDB](https://www.abuseipdb.com/check/104.20.26.136) · [VirusTotal](https://www.virustotal.com/gui/ip-address/104.20.26.136/detection) | [IPinfo](https://ipinfo.io/23.47.22.21) · [AbuseIPDB](https://www.abuseipdb.com/check/23.47.22.21) · [VirusTotal](https://www.virustotal.com/gui/ip-address/23.47.22.21/detection) |

**Evidence quality.** The December 25 analysis date for `23.47.22.21` falls after the stated December 24 lookup. Its score is excluded from the decision pending date confirmation. Only one abuse-reporting window was recorded, so the raw counts cannot support a like-for-like comparison.

## 3. Domain intelligence

| Finding | example.com | example.org | www.microsoft.com |
|---|---|---|---|
| Registered domain | example.com | example.org | microsoft.com |
| VirusTotal domain result | 0/92 on 2026-12-24, analyst notes | Score and date unavailable | Score and date unavailable |
| Registration date | 1995-08-14 | 1995-08-31 | 1991-05-02 |
| Registrar listed | RESERVED-Internet Assigned Numbers Authority | ICANN | MarkMonitor Inc. |
| Purpose | Reserved documentation domain | Reserved documentation domain | Microsoft public website |
| Incident infrastructure, 2026-12-23 | Cloudflare · 172.66.147.243 | Cloudflare · 104.20.26.136 | Akamai · 23.47.22.21, inferred host association |
| Historical urlscan.io evidence | [2025-08-27 scan](https://urlscan.io/result/0198edb4-44b4-73d3-8025-3fbae30abfd4/) ended at an example.com path on Akamai after a redirect. | No [specific scan](https://urlscan.io/search/#page.domain%3Aexample.org) verified. | [2025-12-03 scan](https://urlscan.io/result/019ae56b-4af5-750f-8951-0d6b8ae01799/) of the Windows page recorded Akamai IP 69.192.161.161. |
| Suspicious findings | One IP-level detection with no demonstrated link to this hostname | No suspicious behavior identified in the reviewed command | Missing RemoteUrl limits attribution |
| Incident risk | Low. Expected test destination and header request. | Low. Expected test destination and header request. | Low. Command matches the exercise, with lower confidence in host attribution. |
| Sources | [Registration](https://www.whois.com/whois/example.com) · [IANA](https://www.iana.org/help/example-domains) · [VT](https://www.virustotal.com/gui/domain/example.com/detection) | [Registration](https://www.whois.com/whois/example.org) · [IANA](https://www.iana.org/help/example-domains) · [VT](https://www.virustotal.com/gui/domain/example.org/detection) | [Registration](https://www.whois.com/whois/microsoft.com) · [Microsoft](https://www.microsoft.com/en-us/) · [VT](https://www.virustotal.com/gui/domain/www.microsoft.com/detection) |

Registration dates and registrar names come from the linked public WHOIS records. Historical scans provide context only. Their dates, locations and paths differ from this exercise, so they cannot confirm which server handled a particular December 23 request.

## 4. Analyst assessment

The first connection occurred 15 seconds after Defender recorded the ZIP. All three curl processes shared the PowerShell parent that created the archive. This sequence warranted checking for transfer. Each command used [curl’s HTTP HEAD option](https://curl.se/docs/manpage.html#-I) and contained no archive path or upload argument. The five-second intervals fit the authorized script. The observed TCP successes do not establish an HTTP response or a file transfer.

The single detection and six reports for `172.66.147.243` deserve context. A report count and an abuse confidence score measure different things. Shared CDN addresses can serve unrelated customers, so those signals alone cannot establish that the request to `example.com` was malicious. The known exercise, matching hostnames and command arguments carry more weight here than provider reputation alone.

**Recommended action** — Keep all three IPs and domains unblocked. Preserve the alert for the transfer assessment. Blocking shared infrastructure risks disrupting unrelated traffic.

**Confidence** — High that the three observed commands match the exercise. The available evidence cannot exclude a separate transfer through another process or outside the time window.

**Evidence that would change the decision** — An authorized proxy or endpoint DLP record showing an outbound upload matching the archive hash would warrant escalation. The ZIP’s locally calculated SHA256 matches Defender’s file event.

```text
87406E64F89C60CAF2C58D1DB9B155404A5C8C361E42290042421E831B28A0C7
```

[Return to the endpoint investigation](../Endpoint/INV-008-Archive-staging.md)
