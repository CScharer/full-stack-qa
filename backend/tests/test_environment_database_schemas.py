"""
Guards against schema drift between the committed databases in data/core.

The API tests build a fresh database from the schema SQL, so they cannot notice when a committed
database is missing a trigger or index. The prod database once lacked the four delete triggers
from docs/new_app/DELETE_TRIGGERS.sql, so deleting an application with a linked contact failed
with "FOREIGN KEY constraint failed" in prod only. The schema database (full_stack_qa.db) is the
canonical template, so every environment database must match it exactly.
"""
import shutil
import sqlite3
from pathlib import Path

import pytest

DATA_DIR = Path(__file__).resolve().parents[2] / "data" / "core"
ENVIRONMENTS = ["dev", "test", "prod"]
SCHEMA_DATABASE = "full_stack_qa.db"
DELETE_TRIGGERS = [
    "trg_application_delete_cascade",
    "trg_client_delete_cascade",
    "trg_company_delete_cascade",
    "trg_contact_delete_cascade",
]


def database_path(environment: str) -> Path:
    return DATA_DIR / f"full_stack_qa_{environment}.db"


def schema_objects(path: Path) -> dict:
    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
    try:
        rows = conn.execute(
            "SELECT type, name, tbl_name, sql FROM sqlite_master "
            "WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name"
        ).fetchall()
    finally:
        conn.close()
    return {(row[0], row[1]): (row[2], row[3]) for row in rows}


@pytest.mark.parametrize("environment", ENVIRONMENTS)
def test_environment_database_exists(environment):
    assert database_path(environment).is_file(), f"Missing {database_path(environment)}"


@pytest.mark.parametrize("environment", ENVIRONMENTS)
def test_environment_schema_matches_schema_database(environment):
    reference = schema_objects(DATA_DIR / SCHEMA_DATABASE)
    actual = schema_objects(database_path(environment))

    missing = sorted(f"{kind} {name}" for kind, name in reference.keys() - actual.keys())
    extra = sorted(f"{kind} {name}" for kind, name in actual.keys() - reference.keys())
    changed = sorted(
        f"{kind} {name}"
        for (kind, name) in reference.keys() & actual.keys()
        if reference[(kind, name)] != actual[(kind, name)]
    )
    assert not (missing or extra or changed), (
        f"{environment} schema differs from {SCHEMA_DATABASE}: "
        f"missing={missing} extra={extra} changed={changed}"
    )


@pytest.mark.parametrize("environment", ENVIRONMENTS)
def test_environment_database_has_delete_triggers(environment):
    triggers = {
        name for kind, name in schema_objects(database_path(environment)) if kind == "trigger"
    }
    missing = sorted(set(DELETE_TRIGGERS) - triggers)
    assert not missing, (
        f"{environment} database is missing delete triggers {missing}; "
        "apply docs/new_app/DELETE_TRIGGERS.sql"
    )


@pytest.mark.parametrize("environment", ENVIRONMENTS)
def test_deleting_application_unlinks_contacts(environment, tmp_path):
    db_copy = tmp_path / database_path(environment).name
    shutil.copyfile(database_path(environment), db_copy)

    conn = sqlite3.connect(db_copy)
    try:
        conn.execute("PRAGMA foreign_keys = ON")
        application_id = conn.execute(
            "INSERT INTO application (status, work_setting, created_by, modified_by) "
            "VALUES ('Pending', 'Remote', 'pytest', 'pytest')"
        ).lastrowid
        contact_id = conn.execute(
            "INSERT INTO contact (first_name, last_name, contact_type, application_id, "
            "created_by, modified_by) VALUES ('Schema', 'Check', 'Recruiter', ?, 'pytest', 'pytest')",
            (application_id,),
        ).lastrowid

        conn.execute("DELETE FROM application WHERE id = ?", (application_id,))

        linked = conn.execute(
            "SELECT application_id FROM contact WHERE id = ?", (contact_id,)
        ).fetchone()[0]
        assert linked is None
    finally:
        conn.close()
