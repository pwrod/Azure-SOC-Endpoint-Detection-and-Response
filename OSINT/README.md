[Portfolio](../README.md)

# OSINT investigations

The first four reports pair **simulated tickets** with historical public research. The final report uses **Defender telemetry** from the Azure lab. The screenshots are excerpts from the original lookups. Reputation scores describe the investigation period.

| Report | Sources | Main question |
|---|---|---|
| [INV-002 · Public IP](INV-002-IP-reputation.md) | IPinfo, AbuseIPDB, GreyNoise, Talos, VirusTotal | What can an exit node tell us about a failed login? |
| [INV-003 · Domain](INV-003-Domain-analysis.md) | ICANN, OTX, Microsoft Learn, URLScan | Could a connectivity probe explain the traffic? |
| [INV-004 · Malware hash](INV-004-Malware-hash.md) | VirusTotal, MalwareBazaar, Hybrid Analysis | How far does the hash match support a spread hypothesis? |
| [INV-005 · Threat actor](INV-005-Threat-actor.md) | CISA, MITRE ATT&CK, Microsoft Threat Intelligence | Which behaviors warrant escalation and which support attribution? |
| [INV-008 · Destination review](INV-008-Destinations.md) | IPinfo, AbuseIPDB, VirusTotal, WHOIS, urlscan.io | Should the SOC block a shared IP after an archive alert? |

## How I used external intelligence

I looked up existing public records for the indicators used in training. I kept the lab archive and endpoint investigation package private.

| Source | Question | Limit |
|---|---|---|
| VirusTotal and MalwareBazaar | Does an existing report cover this exact hash? | A detection ratio cannot prove that a process executed locally. |
| IPinfo and AbuseIPDB | Is the address shared, and what complaint history is available? | A shared address does not identify the tenant responsible for a connection. |
| OTX and vendor documentation | Does a known service explain the observed domain and port? | Domain ownership alone cannot verify a particular request. |
| Microsoft and CISA reporting | What hypotheses should I examine after a help desk reset? | Common tools cannot identify a specific group. |

The [staging review](INV-008-Destinations.md) records an excluded score with inconsistent dates. The [identity case](INV-005-Threat-actor.md) separates behavior from attribution. All reputation observations describe the recorded exercise and may have changed.
