[Portfolio](../README.md) · [Lab](README.md)

# How I triaged the endpoint

1. **Check the entity.** I confirmed the VM and separated the machine, process and file rows associated with the alert. Repeated AlertIds can represent multiple evidence entities for one alert.
2. **Identify the artifact.** The original staging alert referenced cmd.exe. The ZIP had a different SHA-256. I kept the archive separate from the marker-writing process.
3. **Reconstruct execution.** I matched the archive writer to its children, then matched those children to network events using device, PID and creation time. The [process timeline](../Endpoint/INV-008-Archive-staging.md) shows why PID alone was unsafe.
4. **Collect volatile evidence.** The investigation package contained 121 process rows. The snapshot captured PowerShell after curl had exited. Historical process events supplied the missing execution sequence.
5. **Test scope.** I checked logon, privileges, services and scheduled tasks. I treated empty results as limits of the selected query.
6. **Validate response.** I compared the same two TCP probes before, during and after isolation and verified Defender service health through Azure Serial Console.

[View the Action Center history](../Endpoint/Evidence/actions.png)
