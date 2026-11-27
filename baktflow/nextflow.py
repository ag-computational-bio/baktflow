import logging
import os
import shutil
import subprocess
from pathlib import Path

import baktflow.utils as bu

logger = logging.getLogger(__name__)


def get_nextflow_executable() -> str:
    nextflow_path: str | None = shutil.which("nextflow")
    if nextflow_path:
        return nextflow_path
    else:
        raise OSError(
            'Could not find nextflow executable. Please provide the path to the executable with: "--nextflow_path"'
        )


def baktflow_setup(
    setup_script: Path, setup_dir: Path, conda_dir: Path, database_dir: Path, bakta_db_type: str = "full"
) -> None:
    """Run Nextflow setup script."""
    nextflow_path: str = get_nextflow_executable()

    nextflow_cmd: str = f"{nextflow_path} run {setup_script} -profile standard --cacheDir {conda_dir} --databaseDir {database_dir} --baktaDbType {bakta_db_type}"

    conda_implementation: str = bu.get_conda_implementation()
    if conda_implementation == "micromamba":
        nextflow_cmd += " --useMicromamba true"
    elif conda_implementation == "mamba":
        nextflow_cmd += " --useMamba true"

    nextflow_clean_cmd: str = f"{nextflow_path} clean -f -q"

    env = os.environ.copy()
    subprocess.run(nextflow_cmd, check=True, shell=True, cwd=str(setup_dir), env=env)
    subprocess.run(nextflow_clean_cmd, check=True, shell=True, cwd=str(setup_dir), env=env)
    shutil.rmtree(setup_dir.joinpath("work"), ignore_errors=True)


def run_baktflow_workflow(
    workflow_script: Path,
    input_tsv: Path,
    output_path: Path,
    conda_dir: Path,
    database_dir: Path,
    bakta_db_type: str,
    long_read_trimming: bool,
    work_dir: Path,
    profile: str,
    resume: bool,
    stub: bool,
):
    """Run Nextflow workflow script."""

    nextflow_path: str = get_nextflow_executable()

    nextflow_cmd = [
        nextflow_path,
        "run",
        str(workflow_script),
        "-profile",
        profile,
        "--inputTsv",
        str(input_tsv),
        "--output",
        str(output_path),
        "--cacheDir",
        str(conda_dir),
        "--databaseDir",
        str(database_dir),
        "--baktaDbType",
        bakta_db_type,
        "--workDir",
        str(work_dir),
    ]

    if resume:
        nextflow_cmd.append("-resume")

    if stub:
        nextflow_cmd.append("-stub")

    if long_read_trimming:
        nextflow_cmd.extend(["--longReadTrimming", "true"])

    conda_implementation: str = bu.get_conda_implementation()
    if conda_implementation == "micromamba":
        nextflow_cmd.extend(["--useMicromamba", "true"])
    elif conda_implementation == "mamba":
        nextflow_cmd.extend(["--useMamba", "true"])

    subprocess.run(nextflow_cmd, check=True, cwd=str(output_path), env=os.environ.copy())
    logger.info("Nextflow workflow executed successfully.")
