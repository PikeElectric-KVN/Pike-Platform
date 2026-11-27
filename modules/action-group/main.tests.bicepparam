// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param emailAddresses = ['platform-team@pike.com']
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'
