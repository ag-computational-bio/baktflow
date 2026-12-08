#!/usr/bin/env nextflow

process SETUP_ECTYPER {
    publishDir path: "${params.databaseDir}/versions", mode: 'move', pattern: "*.txt"
    tag "SETUP_ECTYPER"
    conda "${projectDir}/modules/ectyper/environment.yaml"

    output:
     path "ectyper.txt", emit: version
  
    script:
    """
    date '+%Y-%m-%d %H:%M:%S' > ectyper.txt
    ectyper_init
    echo 'Finished mamba environment setup.'
    """
}
