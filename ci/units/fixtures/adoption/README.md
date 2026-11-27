Inputs for ci/units/scaffold-adoption.tests.ps1:
- inventory/: a normalized snapshot, in the exact shape ci/inventory/snapshot.sh
  writes. It includes an AKS-managed RG (managedBy set), which must be skipped,
  and tag values with quotes, `${` and backslashes, which must survive Bicep
  escaping byte-for-byte.
- export.json / export.bicep: `az group export` output (ARM JSON and Bicep
  formats) for one resource group.
