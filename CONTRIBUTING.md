# Contributing to pike-platform

## Adding or changing a module

1. Check `docs/naming-and-tagging.md` first — new modules must apply the
   standard tags and diagnostics, not leave them to the caller.
2. Wrap an AVM module; don't hand-roll a resource AVM already covers.
   Pin the AVM version explicitly (see `modules/network/main.bicep` for the
   pattern). If AVM genuinely lacks a needed feature, document the gap in
   the PR description — this is the documented-deviation case from the
   marching-orders doc, not a silent workaround.
3. Every module needs a working parameter example under `environments/dev/`
   so the next person (or the next AI session) can deploy and test it
   without reverse-engineering the parameter shape.

## Adding a policy

Write the JSON definition in `policies/`, validate it locally, and note in
the PR whether it should ship as `Audit` or `Deny` — new policies land as
`Audit` by default so we see what they'd have blocked before we start
blocking things.

## Pull requests

- CI (`iac-ci.yml`) must pass: lint, security scan, what-if, cost estimate,
  policy check.
- Infrastructure changes need one reviewer outside the author, per the
  marching-orders "Decided" section — no exceptions for small changes.
- If your change disagrees with something in the marching-orders doc's
  "Decided" section, this PR is the wrong venue — see that doc's "If you
  disagree" process instead.
