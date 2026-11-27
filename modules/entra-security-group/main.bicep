extension microsoftGraphV1

// pike-platform :: modules/entra-security-group
// Entra security groups that hold Azure access (for example Key Vault
// Secrets Officer on an app's vault), so a role is granted to a group in
// the repo and never to a person by hand. Groups tied to an app's sign-in
// roles live in modules/entra-app-registration instead (accessGroups).
//
// Deployed by hand under a privileged session, never by deploy-units.yml:
// the pipeline identities can't process Microsoft.Graph resources, by
// design (see modules/entra-app-registration's header). Not referenced by
// any workloads/ unit.json, so the PR what-if gate and deploy-units never
// pick it up. Each instance file carries its deploy command.
//
// Owners are appended and members are left out: the owners manage
// membership in Entra, and a deploy never adds or removes anyone. A group's
// object ID is an output; a unit that grants the group a role names that ID.

@description('Security groups to create, each { displayName, mailNickname, description }. mailNickname also derives the group\'s uniqueName, so keep it fixed once deployed.')
@minLength(1)
param groups array

@description('Object IDs of the people who own every group and manage its membership. Appended, so owners added later in Entra are kept.')
@minLength(1)
param ownerIds string[]

resource securityGroups 'Microsoft.Graph/groups@v1.0' = [for g in groups: {
  uniqueName: guid('entra-security-group', g.mailNickname)
  displayName: g.displayName
  mailNickname: g.mailNickname
  description: g.description
  securityEnabled: true
  mailEnabled: false
  owners: {
    relationshipSemantics: 'append'
    relationships: ownerIds
  }
}]

@description('Each group\'s display name and object ID.')
output groupIds array = [for (g, i) in groups: {
  displayName: g.displayName
  id: securityGroups[i].id
}]
