// Test-only fixture for propose-fix.sh's Pester tests -- has a real
// mandatoryTags block, but nothing resembling a costCenter value
// anywhere in the file, so propose-fix.sh must refuse rather than
// invent a business value.
param owner string
param applicationName string

var mandatoryTags = {
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

output tags object = mandatoryTags
