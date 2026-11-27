Fixtures for `provider-preflight.tests.ps1`. Each folder is a unit's
template, compiled by the test with `az bicep build` (except `linked/`,
which is ARM JSON because Bicep can't emit a linked-template deployment).
Never deployed; nothing points a unit at them.

`switched/` has two parameter files: `off.bicepparam` switches its
conditional modules off, `on.bicepparam` switches them on, and
`broken.bicepparam` doesn't compile. Its `guess` module has a condition the
pre-flight can't resolve, so it always counts.
