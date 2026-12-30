[Portfolio](../README.md)

# Azure build and onboarding record

I deployed Windows Server 2022 Datacenter Azure Edition on a Standard_B2ms VM, restricted inbound RDP with an Azure network security group and verified Defender onboarding through the MDE.Windows extension and sensor status.

I used Defender Advanced Hunting to correlate DeviceFileEvents, DeviceProcessEvents and DeviceNetworkEvents. Windows process creation auditing and firewall logging provided independent evidence for the connection tests. During isolation, I used Azure Serial Console to check outbound TCP connectivity and Defender service health.

| Stage | Recorded configuration | Private record |
|---|---|---|
| Network | Restricted inbound RDP rule, TCP/3389, priority 100 | EVD-022 |
| Compute | East US, Standard_B2ms, Server 2022 Datacenter Azure Edition, 127 GB OS disk | EVD-027 |
| Boot protection | Secure Boot and virtual TPM enabled | EVD-027 |
| Defender for Servers | VM-level Standard tier with subplan P1 | EVD-039 |
| Agent health | Sense and WinDefend running automatically. WdNisSvc running with manual startup. | EVD-044 |
| Onboarding | OnboardingState returned 1 | EVD-045 |
| Protection | Normal mode with antivirus, behavior monitoring, tamper protection and real-time protection enabled | EVD-055 |

## How I checked the result

I compared the portal device inventory with the host identity, local services and Advanced Hunting events. Agent installation alone would not have proved that the endpoint was reporting. [The behavioral test](../Endpoint/INV-001-PowerShell-block.md) tied the local detection to cloud evidence.

For an equivalent authorized lab, first confirm the selected VM and its access restrictions. Check the endpoint using [the read-only baseline](baseline.ps1), then look for recent records on that same host.

```kusto
DeviceProcessEvents
| where Timestamp > ago(1d)
| where DeviceName =~ "vm-endpoint-01"
| summarize Events=count(), Latest=max(Timestamp) by DeviceName
```

An empty result warrants checking the time range, device activity, onboarding state and query access. The build record describes the observed VM. It does not deploy infrastructure.

## Supporting evidence

**EVD-042** — Azure reports successful provisioning of the MDE.Windows extension.

![Azure reports successful provisioning of the MDE.Windows extension.](Evidence/042.png)

**EVD-047** — Defender inventory shows the onboarded endpoint and active sensor.

![Defender inventory shows the onboarded endpoint and active sensor.](Evidence/047.png)

## Supporting records

[Network design](Network.md) · [EDR workflow](EDR.md) · [Baseline checks](baseline.ps1) · [Lessons learned](Lessons.md) · [Scope and evidence handling](Scope.md)



```mermaid
flowchart TD
  VM["Azure VM · Windows Server 2022"] --> MDE["Defender for Endpoint"]
  VM --> LOG["Security 4688 and firewall logs"]
  MDE --> KQL["Advanced Hunting · DET-002"]
  KQL --> CASE["Defender Case 3"]
  LOG --> REVIEW["Process and network correlation"]
  CASE --> REVIEW
  REVIEW --> ACTION["Defender isolation and release"]
  SAC["Azure Serial Console"] --> CHECK["Independent connectivity checks"]
  ACTION --> CHECK
```
