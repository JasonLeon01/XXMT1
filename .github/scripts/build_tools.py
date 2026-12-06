"""Select one successful Ludork main build and verify its platform archives."""

import hashlib
import json
import os
import re
import subprocess
import sys
import tarfile
from pathlib import Path

REPOSITORY = "JasonLeon01/Ludork"
PLATFORMS = ("macos-arm64", "windows-x64")


def api(endpoint):
    return json.loads(
        subprocess.check_output(["gh", "api", f"repos/{REPOSITORY}/actions/{endpoint}"])
    )


def verified_run(run_id, sha):
    run = api(f"runs/{run_id}")
    if (
        run["conclusion"] == "success"
        and run["head_repository"]["full_name"] == REPOSITORY
        and run["event"] in ("push", "schedule", "workflow_dispatch")
        and run["head_sha"] == sha
        and run["head_branch"] == "main"
        and run["path"]
        in (
            ".github/workflows/export-editor.yml",
            ".github/workflows/export-package.yml",
        )
    ):
        print(f"Using {REPOSITORY}@{sha} from {run['html_url']}")
        return True
    return False


def select():
    # A scheduled export may finish successfully without producing any tools.
    page = 1
    candidates = {}
    while True:
        artifacts = api(f"artifacts?per_page=100&page={page}")["artifacts"]
        for artifact in artifacts:
            source = artifact.get("workflow_run")
            if not source or source["head_branch"] != "main" or artifact["expired"]:
                continue
            sha = source["head_sha"]
            match = re.fullmatch(
                r"Ludork-BuildTools-([\w-]+)-([0-9a-f]{40})\.tar\.gz", artifact["name"]
            )
            if not match or match[1] not in PLATFORMS or match[2] != sha:
                continue
            run_id = source["id"]
            pair = candidates.setdefault(run_id, {})
            pair[match[1]] = {"id": artifact["id"], "digest": artifact["digest"]}
            if len(pair) == len(PLATFORMS) and verified_run(run_id, sha):
                return pair
        if len(artifacts) < 100:
            raise SystemExit(
                "No matching BuildTools pair. Run Export Editor or Export Package on Ludork main."
            )
        page += 1


def install(artifact):
    digest = artifact["digest"]
    if not re.fullmatch(r"sha256:[0-9a-f]{64}", digest):
        raise SystemExit("Missing Ludork artifact SHA-256")
    directory = Path(os.environ["RUNNER_TEMP"])
    archive = directory / "ludork.tar.gz"
    endpoint = f"repos/{REPOSITORY}/actions/artifacts/{int(artifact['id'])}/zip"
    # Ludork uploads raw tarballs with archive: false, including on the /zip endpoint.
    with archive.open("wb") as output:
        subprocess.run(["gh", "api", endpoint], stdout=output, check=True)
    with archive.open("rb") as stream:
        if "sha256:" + hashlib.file_digest(stream, "sha256").hexdigest() != digest:
            raise SystemExit("BuildTools SHA-256 mismatch")
    with tarfile.open(archive, "r:gz") as bundle:
        bundle.extractall(directory / "ludork", filter="data")


if __name__ == "__main__":
    if sys.argv[1] == "select":
        pair = select()
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
            print("archives=" + json.dumps(pair), file=output)
    else:
        install(json.loads(os.environ["ARCHIVE"]))
