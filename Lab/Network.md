[Portfolio](../README.md) · [Lab](README.md)

# Azure lab network

The monitored asset was a Windows Server 2022 Datacenter Azure Edition VM on a private /24 subnet. The lab used a restricted inbound RDP rule. I removed the operator address and Azure resource identifiers from the public record.

| Path | Purpose | Verification |
|---|---|---|
| Administrator → VM over RDP | Interactive administration | Type 10 logon and successful reconnection after release |
| VM → public test sites over TCP/443 | Controlled HEAD requests | Local firewall rows, event 4688 and Defender hunting |
| VM → Defender for Endpoint | Endpoint monitoring | Process and network events in Advanced Hunting |
| Administrator → Azure Serial Console | Access during isolation | Live service checks while RDP was unavailable |

[View the isolation test](../Endpoint/Evidence/isolation.png) · [Read the recovery report](../Endpoint/Containment.md)
