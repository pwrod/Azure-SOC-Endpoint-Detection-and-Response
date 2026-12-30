[Portfolio](../README.md) · [Endpoint](README.md)

# INV-006 | Which process wrote the downloaded file?

**Simulated ticket with Defender telemetry · December 20, 2026 · Authorized lab activity**

Two processes contacted documentation domains under the same account and parent. The timing of the file write distinguished their roles.

| UTC | Observation |
|---|---|
| 13:44:10 | PowerShell PID 2968 launched PowerShell PID 5172 with an Invoke-WebRequest command targeting example.com and an output path ending in response.html. |
| 13:44:11 | DeviceFileEvents recorded response.html at the requested location, size 577 bytes. The initiating process creation time matched the PowerShell start. |
| 13:44:17 | The same parent launched curl PID 3616. DeviceNetworkEvents associated curl with example.org. |

I attributed the file creation to the PowerShell request with high confidence. The write preceded curl by six seconds. A shared parent explains the proximity of these sibling processes. No execution of the HTML file was established. The exercise shows why the newest connection in a time window can be a misleading starting point for file attribution.

## OSINT cross-check

My first IPinfo lookup used 172.66.147.237. The network rows showed 172.66.147.243 and 172.66.157.237. I excluded that lookup because it matched neither destination. The file attribution rests on process and file evidence.

## Supporting evidence

**EVD-078** — PowerShell contacted example.com and curl contacted example.org.

![PowerShell contacted example.com and curl contacted example.org.](Evidence/078.png)

**EVD-079** — The PowerShell command specified response.html as its output file.

![The PowerShell command specified response.html as its output file.](Evidence/079.png)
