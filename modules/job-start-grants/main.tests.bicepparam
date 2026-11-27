// PSRule validation fixture, not a real deployment config.
using 'main.bicep'

param jobNames = ['hcm-extractor', 'concur-dead-letter-resubmit']
param principalIds = ['00000000-0000-0000-0000-000000000001']
param roleDefinitionGuid = '620058a8-7ec4-5a17-a934-4c18c3713864'
