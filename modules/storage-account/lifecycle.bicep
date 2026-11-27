// pike-platform :: modules/storage-account/lifecycle.bicep
// The lifecycle (managementPolicies) rule for one retention profile of
// capabilities/storage/catalog.json (plan C1). modules/app-storage calls it
// with the profile its caller names and passes the result to main.bicep's
// managementPolicyRules.
//
// A function, not a module, so the rule is a value that tests evaluate
// offline (az bicep build-params on a file that imports it; see
// storage-account.tests.ps1), and so the policy stays one resource that
// main.bicep declares once: Azure allows one management policy per
// account, and a second deployment writing it would replace the first's.
//
// One account-wide rule, no prefix filter: an account that names a
// retention profile is a payload archive (decided in plan C2), where every
// blob gets the same lifecycle. Ages count from the last modification.
// Previous versions and snapshots are deleted at the same age as the
// current blob, so blob versioning (prod) can't keep a deleted payload
// alive. No archive tier: ZRS and GZRS accounts don't offer it.

@export()
@description('One retention profile from capabilities/storage/catalog.json retention.profiles.')
type retentionProfileType = {
  description: string?
  coolAfterDays: int
  coldAfterDays: int?
  deleteAfterDays: int
}

@export()
@description('The account\'s lifecycle rules for a retention profile: one rule named retention-<name> over every block blob.')
func lifecycleRules(name string, profile retentionProfileType) array => [
  {
    name: 'retention-${name}'
    enabled: true
    type: 'Lifecycle'
    definition: {
      filters: {
        blobTypes: [
          'blockBlob'
        ]
      }
      actions: {
        baseBlob: union(
          {
            tierToCool: {
              daysAfterModificationGreaterThan: profile.coolAfterDays
            }
            delete: {
              daysAfterModificationGreaterThan: profile.deleteAfterDays
            }
          },
          profile.?coldAfterDays == null ? {} : {
            tierToCold: {
              daysAfterModificationGreaterThan: profile.coldAfterDays!
            }
          }
        )
        version: {
          delete: {
            daysAfterCreationGreaterThan: profile.deleteAfterDays
          }
        }
        snapshot: {
          delete: {
            daysAfterCreationGreaterThan: profile.deleteAfterDays
          }
        }
      }
    }
  }
]
