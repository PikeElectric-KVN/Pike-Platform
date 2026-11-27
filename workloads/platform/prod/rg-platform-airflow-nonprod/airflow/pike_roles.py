"""Create each domain's Airflow roles (ADR-0013 D6). Run by the api-server
at start, after the database migration and before it serves.

FAB's built-in Viewer and Op roles see every DAG, so a domain can't use
them. A domain's roles get the built-in ones' permissions on DAG runs, task
instances, logs and so on, but none on DAGs as a whole: which DAGs they reach
comes only from each DAG's access_control (dags/pike_dags.py), which names
the domain's roles. FAB checks both, so <domain>-op can clear a task only in
its own domain's DAGs.

  <domain>-viewer  Viewer's permissions, without DAGs-wide read, plus read
                   on Audit Logs: a run's Audit Log tab, which FAB gives
                   only Admin. The list is filtered to DAGs the role can
                   read, so it shows only the domain's own entries; "All
                   Audit Logs" (entries tied to no DAG) stays Admin's.
  <domain>-op      that, plus trigger, clear, mark and re-run (User's
                   permissions on DAG runs and task instances), without
                   delete, and none of Op's: no connections, variables,
                   pools or configuration

Additive, like FAB's own role sync: it never removes a permission.
"""

from __future__ import annotations

import json
import os

DAGS = "DAGs"
VIEWER_DROP = {("can_read", DAGS)}
VIEWER_ADD = [("can_read", "Audit Logs")]
OP_KEEP = {
    ("can_create", "DAG Runs"),
    ("can_edit", "DAG Runs"),
    ("can_create", "Task Instances"),
    ("can_edit", "Task Instances"),
}


def role_configs(viewer_perms, user_perms, domains):
    """[{role, perms}] for bulk_sync_roles, from FAB's own Viewer and User
    permission lists (so they follow Airflow upgrades)."""
    viewer = [tuple(p) for p in viewer_perms if tuple(p) not in VIEWER_DROP]
    viewer += [p for p in VIEWER_ADD if p not in viewer]
    op = viewer + [tuple(p) for p in user_perms if tuple(p) in OP_KEEP]
    out = []
    for d in domains:
        out.append({"role": f"{d}-viewer", "perms": viewer})
        out.append({"role": f"{d}-op", "perms": op})
    return out


def main() -> None:
    from airflow.providers.fab.auth_manager.cli_commands.utils import get_application_builder

    domains = [d for d in json.loads(os.environ.get("PIKE_AIRFLOW_DOMAINS", "[]")) if isinstance(d, str) and d]
    with get_application_builder() as appbuilder:
        sm = appbuilder.sm
        sm.bulk_sync_roles(role_configs(sm.VIEWER_PERMISSIONS, sm.USER_PERMISSIONS, domains))
        print(f"pike_roles: roles for {', '.join(domains) or 'no domain'} in place")


if __name__ == "__main__":
    main()
