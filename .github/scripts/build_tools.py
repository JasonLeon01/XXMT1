"""Use matching BuildTools for a full build or just the requested platform."""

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


def verified_run(run_id, sha, platforms):
    run = api(f"runs/{run_id}")
    workflows = {".github/workflows/export-editor.yml", ".github/workflows/export-package.yml"}
    if len(platforms) == 1:
        system = platforms[0].split("-")[0]
        workflows.update(f".github/workflows/export-{kind}-{system}.yml" for kind in ("editor", "package"))
    if (
        run["conclusion"] == "success"
        and run["head_repository"]["full_name"] == REPOSITORY
        and run["event"] in ("push", "schedule", "workflow_dispatch")
        and run["head_sha"] == sha
        and run["head_branch"] == "main"
        and run["path"] in workflows
    ):
        print(f"Using {REPOSITORY}@{sha} from {run['html_url']}")
        return True
    return False


def select(platforms=PLATFORMS):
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
                r"Ludork-BuildTools-(macos-arm64|windows-x64)(?:-([0-9a-f]{40}))?\.tar\.gz",
                artifact["name"],
            )
            if not match or match[1] not in platforms or match[2] not in (None, sha):
                continue
            run_id = source["id"]
            archives = candidates.setdefault(run_id, {})
            archives[match[1]] = {"id": artifact["id"], "digest": artifact["digest"]}
            if len(archives) == len(platforms) and verified_run(run_id, sha, platforms):
                return archives
        if len(artifacts) < 100:
            raise SystemExit(
                f"No BuildTools for {', '.join(platforms)}. Run Export Editor or Export Package on Ludork main."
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
        archives = select()
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
            print("archives=" + json.dumps(archives), file=output)
    else:
        archive = os.environ.get("ARCHIVE")
        if archive:
            install(json.loads(archive))
        else:
            platform = sys.argv[2]
            install(select((platform,))[platform])
