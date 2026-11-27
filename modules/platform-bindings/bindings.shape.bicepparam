// Test fixture, not a deployment config (and not *.tests.bicepparam, so
// PSRule skips it): `bicep build-params` evaluates these with
// platformBindings() from bindings.bicep, so platform-bindings.tests.ps1
// checks the document's shape on literal inputs.
using none

import { platformBindings } from 'bindings.bicep'

param full = platformBindings('concur-connector', 'dev', '00000000-0000-0000-0000-000000000001', 'sb-mdm-dev-eastus2-001.servicebus.windows.net', [
  { topic: 'employee-changes', subscription: 'concur-connector', access: 'receive' }
], 'InstrumentationKey=00000000-0000-0000-0000-000000000002')

param identityOnly = platformBindings('query-api', 'dev', '00000000-0000-0000-0000-000000000003', '', [], '')
