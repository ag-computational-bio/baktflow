#!/usr/bin/env nextflow

process SETUP_PMLST{
        publishDir path: "${params.databaseDir}/versions", mode: 'move', pattern: "*.txt"
        publishDir path: "${params.databaseDir}", mode: 'move', pattern: "pmlst_db"
        tag "SETUP_PMLST"
        conda "${projectDir}/modules/pmlst/environment.yaml"

        output:
         path "pmlst_db", emit: db
         path "pmlst.txt", emit: version

        script:
        """
        git clone 'https://bitbucket.org/genomicepidemiology/pmlst_db.git'
        date '+%Y-%m-%d %H:%M:%S' > pmlst.txt
        cd pmlst_db
        python3 INSTALL.py kma_index
        echo 'Finished mamba environment setup.'
        """
}
