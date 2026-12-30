[Portfolio](../README.md) · [OSINT](README.md)

# INV-003 — Suspicious Domain Investigation

| Case metadata | Value |
|---|---|
| Alert ID | `ALT-003` |
| Exercise type | Synthetic outbound communication alert; real domain; passive OSINT |
| Original investigation date | 2026-12-10 |
| Revision date | 2026-12-11 |
| Report status | Training report — instructor-assisted revision |
| Disposition | Likely legitimate Windows connectivity testing; further validation required |
| Assessed severity | Low |
| Confidence in disposition | Medium |

## Executive Summary

The synthetic alert describes 24 outbound HTTP connections over two hours from `vm-endpoint-01` to `msftconnecttest[.]com`, attributed to `svchost.exe` running under `NT AUTHORITY\SYSTEM`. The detection hypothesis was potential command-and-control (C2) activity.

Domain registration evidence, the submitted AlienVault OTX verdict, and Microsoft documentation support a legitimate explanation: Windows Network Connectivity Status Indicator (NCSI) active probes. Microsoft's documented default HTTP probe uses the same domain family and destination port described in the alert. The reported process and account are also compatible with operating system service activity, although service attribution has not been established.

No compromise is confirmed by the supplied scenario. The leading hypothesis is expected NCSI traffic, but the absence of raw endpoint and HTTP telemetry prevents definitive verification. Recommend targeted telemetry review before classifying the alert as expected activity. No immediate containment is justified on the available evidence.

## Alert Details

| Field | Value |
|---|---|
| Alert ID | `ALT-003` |
| Alert name | Suspicious recurring outbound communication |
| Original severity | Medium |
| Endpoint | `vm-endpoint-01` |
| Source IP | `10.50.1.4` |
| Destination domain | `msftconnecttest[.]com` |
| Destination port | 80 |
| Protocol | HTTP |
| Direction | Outbound |
| Connection count | 24 |
| Observation period | 2 hours |
| Initiating process | `svchost.exe` |
| Executing account | `NT AUTHORITY\SYSTEM` |
| Initial status | New |

These values are supplied exercise data, not events observed in the Azure tenant.

## Domain Attribution

| Attribute | Finding | Evidence status |
|---|---|---|
| Domain | `msftconnecttest[.]com` | ICANN and OTX screenshots |
| Creation date | April 4, 2014 | Corroborated by both screenshots |
| Approximate age at investigation | 12 years, 8 months | Calculated from creation date |
| Organization | Microsoft Corporation | Historical OTX WHOIS; consistent with Microsoft documentation |
| Registrar | COM LAUDE (original analyst report); MarkMonitor, Inc. (OTX) | Conflicting; current registrar not established |
| Current nameservers as shown by ICANN | `ns1-32.azure-dns.com`, `ns2-32.azure-dns.net`, `ns3-32.azure-dns.org`, `ns4-32.azure-dns.info` | EVD-073 |
| Other nameservers | `ns1.msft.net` through `ns4.msft.net` | Original report / historical data; not verified as current |
| Associated IP addresses | `2.18.67.25`, `23.15.3.135` | Analyst-reported; not independently verified or tied to the alert |
| Domain purpose | Windows connectivity testing (NCSI) | Microsoft Learn [1–3] |

The ICANN screenshot shows redacted registry ID and does not show the registrar name. The OTX WHOIS data lists Microsoft Corporation and MarkMonitor, but its freshness is not established. Differences may reflect cached records or registration changes; neither explanation is confirmed. Azure DNS nameservers indicate hosting infrastructure, not ownership by themselves. A long registration history supports context but does not prove benign activity.

## Threat Intelligence Findings

The following observations were collected or reported during the original investigation on December 10, 2026. The Microsoft documentation was additionally checked during the December 11 revision.

| Source | Finding | Relevance and limitations |
|---|---|---|
| VirusTotal [4] | Analyst reported 0/93 detections; last analysis December 10, 2026, 22:00:43 UTC | Supports a benign hypothesis for the analyzed URL. The supplied link is a URL report, not necessarily a verdict for every hostname or path under the domain. No screenshot was submitted; exact analyzed URL and result were not independently verified. |
| ICANN Lookup [5] | Registration date in 2014; Azure DNS nameservers; registrant redacted | Verified from EVD-073. Establishes registration and DNS context, not traffic safety. |
| URLScan [6] | Analyst reported a historical scan dated December 8, 2026 showing certificate, HTTP transactions and main IP | Potentially useful for infrastructure and request context; no scan verdict, complete URL or transaction details were submitted. Not independently verified. |
| AlienVault OTX [7] | Whitelisted verdict; Microsoft Corporation in WHOIS; 50 related pulses, 500+ passive DNS records, 71 URLs and 0 files | Verified from EVD-074. The screenshot also reports that the apex domain was not currently resolving. Related pulses do not necessarily mean malicious ownership; their contents were not reviewed. |
| Cisco Talos [8] | Analyst reported infrastructure/CDN categorization, associated IPs and network ownership details | Supports infrastructure context. No exact reputation verdict or screenshot was supplied; not independently verified. |
| Microsoft Learn [1–3] | Documents NCSI and its default HTTP connectivity probe | Primary vendor evidence for the legitimate purpose and expected traffic pattern; does not establish the origin or content of these particular synthetic connections. |

## Intelligence Correlation

The strongest evidence is the combination of the submitted registration records and Microsoft's documentation of the operating system function. ICANN and OTX agree on the creation date, while OTX identifies Microsoft Corporation and reports a whitelisted verdict. Microsoft independently documents the use of `www.msftconnecttest[.]com/connecttest.txt` by Windows NCSI. The reported VirusTotal result and Talos categorization provide additional context, but their underlying results remain unverified.

These sources should not be counted as five independent confirmations of safety. Reputation providers can share data, historical DNS records may be stale, and a URL-level verdict cannot be generalized to all traffic. The OTX related pulses may also contain incidental infrastructure references rather than evidence that the domain itself is malicious.

The alert names the apex domain, whereas Microsoft's default probe uses the `www` hostname. OTX's report of the apex not resolving does not establish whether the documented subdomain resolves. The precise hostname, request path and resolved destination must therefore be verified using internal telemetry.

## Endpoint Behavioral Analysis

Microsoft documents the default NCSI IPv4 web probe as follows [1–3]:

| Expected probe property | Value |
|---|---|
| Host | `www.msftconnecttest[.]com` |
| Request | `GET /connecttest.txt` |
| Protocol / port | HTTP / TCP 80 |
| Expected successful response | HTTP 200 with body `Microsoft Connect Test` |

| Alert observation | Interpretation | Validation needed |
|---|---|---|
| Microsoft connectivity-test domain family | Consistent with documented NCSI functionality | Exact hostname, DNS answer and HTTP path |
| HTTP over port 80 | Matches the default probe protocol; cleartext HTTP alone is not evidence of C2 | Request method, status, response body and redirects |
| `svchost.exe` | Compatible with a Windows-hosted service; a familiar executable can also be impersonated or abused | Executable path, signature, hash, process command line, service attribution and parent process |
| `NT AUTHORITY\SYSTEM` | Compatible with privileged Windows service activity, but not proof of NCSI | Process token and actual hosted service |
| 24 connections over two hours | Repeated checks are plausible; equivalent to 12 per hour on average | Individual timestamps, success/failure, network changes and retry patterns |

The average count is not evidence of a regular five-minute beacon. Individual event timestamps are unavailable, so periodicity, jitter and causation cannot be measured. Microsoft's documentation describes active probes in response to network conditions; the scenario does not establish which conditions triggered these requests.

## Alternative Explanations

| Hypothesis | Assessment |
|---|---|
| Legitimate NCSI connectivity testing | Leading hypothesis; supported by vendor documentation and the reported domain, protocol and service-like execution context. |
| Connectivity problems, proxy interference or repeated probe failures | Plausible benign explanation for repeated activity; no response or network-change data available. |
| Process impersonation or abuse of legitimate infrastructure | Possible in principle; requires process identity, request content and surrounding endpoint activity to assess. No supporting evidence of this behavior was supplied. |
| Malicious C2 | Not established. Repeated HTTP communication is insufficient on its own; no suspicious payload, confirmed malicious destination or related execution chain was provided. |

## MITRE ATT&CK Mapping

No adversary technique is assigned. The available evidence does not demonstrate adversary behavior. Periodic web communication could be relevant to a C2 investigation, but a technique should not be asserted solely because the traffic uses HTTP or repeats over time.

## Scope and Impact

| Assessment | Finding |
|---|---|
| Endpoint described | One: `vm-endpoint-01` |
| Execution context described | `NT AUTHORITY\SYSTEM` |
| Confirmed malicious communication | None established |
| Confirmed compromise | None established |
| Persistence, credential theft, lateral movement or exfiltration | Not assessed from raw telemetry; no supporting evidence supplied |
| Other endpoints | Not assessed |
| Business impact | None identified in the supplied scenario; actual impact cannot be independently assessed |

## Final Classification

- **Classification:** Inconclusive — Further investigation required.
- **Severity:** Low (analyst assessment; original alert was Medium).
- **Confidence:** Medium that the observed communication represents legitimate NCSI activity; high confidence that the documented Microsoft probe has a legitimate Windows connectivity-testing purpose.
- **Justification:** Vendor documentation and available domain intelligence support the benign hypothesis. However, the precise destination, HTTP content and originating service remain unverified. No evidence supports immediate containment or confirms C2 activity.
- **Proposed disposition:** If internal telemetry corroborates the default NCSI probe and expected process/service context, with no contradictory suspicious activity, classify as Informational — Expected activity and resolve. Otherwise, retain the alert for further investigation or escalate according to the findings.

## Recommended Response

These are proposed investigation steps for a real incident, not actions executed during this exercise.

| Priority | Action and data source | Expected investigative value |
|---|---|---|
| 1 | Query Defender `DeviceNetworkEvents` for the endpoint, alert time window, destination hostname and TCP 80. Review `Timestamp`, `RemoteUrl`, `RemoteIP`, `RemotePort`, `ActionType` and initiating process details. [9] | Establish destination, timing, connection outcomes and process context. |
| 2 | Correlate with `DeviceProcessEvents` using device, process identity and creation time. Verify executable path, command line, signer and hosted service using endpoint or certificate telemetry. [10] | Determine whether the process is authentic and attributable to the expected Windows service. A matching PID alone is insufficient because PIDs can be reused. |
| 3 | Review the Windows `Microsoft-Windows-NCSI/Operational` log and configured probe host, path and expected content. [2–3] | Correlate probe events with the network activity and identify retries or failures. |
| 4 | Review existing proxy logs or packet captures, if available, for the HTTP Host header, `GET /connecttest.txt`, response code, response body and redirects. | Validate actual probe behavior; Defender connection records may not contain HTTP payloads. |
| 5 | Hunt across comparable Windows devices for the same destination and process context; inspect the individual event intervals and surrounding network changes. | Establish normal prevalence and identify anomalous differences. |
| 6 | Review surrounding endpoint alerts and process/network activity for unexpected child processes, unrelated external destinations or other indicators of compromise. | Determine whether contrary evidence warrants escalation. |

Do not isolate the endpoint, block the Microsoft domain or disable NCSI based solely on this alert. Blocking legitimate connectivity probes may interfere with Windows connectivity detection. If corroboration fails or suspicious payloads, process tampering or additional malicious activity are discovered, escalate and reassess containment under the organization's incident response policy.

## Investigation Limitations

- The alert is synthetic; no actual Azure endpoint event, incident or compromise was observed for this exercise.
- No raw process, DNS, HTTP, network or NCSI event logs were supplied, so internal correlation and scope assessment remain proposed rather than executed.
- The exact destination FQDN, URL path, response, resolved IP at the event time, service identity and individual connection timestamps are unknown.
- VirusTotal, URLScan and Cisco Talos observations are retained from the original analyst report but were not independently verified during revision.
- Registrar and historical nameserver discrepancies remain unresolved. Domain age, reputation and hosting alone cannot establish the safety of a specific connection.
- No direct visit, new active scan, containment or actual Defender alert closure was performed.

## Captured evidence

![EVD-073 · ICANN registration dates and nameservers](Evidence/073.png)

![EVD-074 · OTX verdict and historical registration context](Evidence/074.png)

## Evidence References

| Evidence ID | Artifact | Supported findings |
|---|---|---|
| EVD-073 | [ICANN excerpt](Evidence/073.png) | ICANN registration dates, Azure DNS nameservers, redacted registry ID |
| EVD-074 | [OTX excerpt](Evidence/074.png) | OTX verdict, registrar, passive DNS summary and related intelligence counts |

### External sources

Original analyst research: December 10, 2026. Microsoft documentation consulted during revision: December 11, 2026. Links for original lookups are preserved as provenance; they are not evidence of a new lookup during revision.

1. [Microsoft Learn — NCSI frequently asked questions](https://learn.microsoft.com/en-us/windows-server/networking/ncsi/ncsi-frequently-asked-questions)
2. [Microsoft Learn — NCSI troubleshooting guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/networking/troubleshoot-ncsi-guidance)
3. [Microsoft Learn — NCSI troubleshooting guide](https://learn.microsoft.com/en-us/windows-server/networking/ncsi/ncsi-troubleshooting-guide)
4. [VirusTotal — Original URL report](https://www.virustotal.com/gui/url/bcfb72ca957c0ed0c5721600a920d54e38ddf6b7336f42cad153d931772e3eab) (analyst-reported)
5. [ICANN Lookup](https://lookup.icann.org/en/lookup) — search the domain; see EVD-073.
6. [URLScan — Historical scan](https://urlscan.io/result/01a25799-0ca8-752a-918c-dbfa0b604c03/#summary) (analyst-reported)
7. [AlienVault OTX — Domain indicator](https://otx.alienvault.com/indicator/domain/msftconnecttest.com) — see EVD-074.
8. [Cisco Talos — Reputation lookup](https://talosintelligence.com/reputation_center/lookup?search=www.msftconnecttest.com#ip-addresses) (analyst-reported)
9. [Microsoft Learn — DeviceNetworkEvents schema](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-devicenetworkevents-table)
10. [Microsoft Learn — DeviceProcessEvents schema](https://learn.microsoft.com/en-us/defender-xdr/advanced-hunting-deviceprocessevents-table)
11. [Data Bay — Original background reference](https://databay.com/blog/msftconnecttest-com) (retained from the original report; Microsoft Learn is the primary authority for NCSI behavior).
