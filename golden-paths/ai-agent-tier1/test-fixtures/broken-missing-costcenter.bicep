// Test-only fixture for propose-fix.sh's Pester tests -- costCenter is
// declared as a real parameter but never wired into mandatoryTags, the
// one real, safe, mechanical "missing-tag" fix propose-fix.sh performs.
param costCenter string
param owner string
param applicationName string

var mandatoryTags = {
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

output tags object = mandatoryTags
