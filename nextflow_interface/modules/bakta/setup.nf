#!/usr/bin/env nextflow

process SETUP_BAKTA {
    publishDir path: "${params.databaseDir}", mode: 'move'
    tag "SETUP_BAKTA"
    conda "${projectDir}/modules/bakta/environment.yaml"

    output:
    path "bakta", emit: db

    script:
    """
    bakta_db download --type ${params.baktaDbType} --output bakta
    if [[ ${params.baktaDbType} == "full" ]]; then
        mv bakta/db bakta/db-full
    fi
    echo 'Finished Bakta environment setup.'
    """
}
