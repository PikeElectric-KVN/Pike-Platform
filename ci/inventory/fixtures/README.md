Synthetic Resource Graph pages for ci/inventory/snapshot.tests.ps1, in the
exact `az graph query --output json` shape ({count, data, skip_token,
total_records}). Named <query>.<page>.json; page "1" is the first, later
pages are named by the skip_token that requests them. Rows are
deliberately unsorted, with mixed-case ids and null tags, so the tests
prove normalization.
