[Portfolio](../README.md) · [OSINT](README.md)

# INV-002 · Suspicious public IP

**ALT-002 · Synthetic RDP alert · Medium initial severity · December 10, 2026**

**Decision.** I treated the failures as a credible attempt to guess a password. I assessed the immediate impact as low because the ticket showed no successful logon. I would check the next successful sessions before closing the case.

## Alert evidence

| Field | Ticket data |
|---|---|
| Source | `185.220.101.1` |
| Destination | `vm-endpoint-01` · `10.50.1.4` · inbound TCP/3389 |
| Account | `administrator` |
| Five-minute window | 23 failures and zero observed successes |

## What the public records showed

[IPinfo](https://ipinfo.io/185.220.101.1) listed Berlin, Germany, AS60729, Stiftung Erneuerbare Freiheit and Artikel10 e.V. The reverse hostname included `tor-exit`. [AbuseIPDB](https://www.abuseipdb.com/check/185.220.101.1) also identified a Tor exit node. That agreement helped identify the infrastructure. The reported location cannot establish the operator’s location.

![EVD-071 · IPinfo network and hostname](Evidence/071.png)

![EVD-072 · AbuseIPDB exit node classification and confidence](Evidence/072.png)

| Source | Historical observation | How I used it |
|---|---|---|
| AbuseIPDB | 100% abuse confidence, 7,431 reports from 900 reporters | Prioritize the source for review. The percentage describes reputation, not the probability of compromise. |
| VirusTotal | 12 of 92 detections in my notes | Additional context for the address. |
| GreyNoise | Malicious classification in my notes | Consider opportunistic scanning alongside targeted guessing. |
| Cisco Talos | Poor reputation in my notes | Corroborates concern without identifying a user. |

## Scope and response

The ticket covers one account and one endpoint. The pattern supports attempted password guessing. External Remote Services (T1133) describes the access path under review. Neither successful access nor a specific actor is established.

1. Compare the source with approved administrator addresses and check whether the Azure inbound rule allowed RDP at the relevant time.
2. Review Windows 4625 failures and subsequent 4624 remote-interactive successes by account, host and source. Follow any unexpected session into process creation records.
3. If the attempts continue and the source is unauthorized, restrict access under the response policy. Escalate any unexpected successful session immediately.

This exercise used a real public indicator and a simulated failure count. I did not apply a block or observe an intrusion on the Azure VM.
