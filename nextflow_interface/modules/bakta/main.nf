#!/usr/bin/env nextflow


process BAKTA {
    tag "$meta.sample_id"
    publishDir "${params.output}/${meta.sample_id}/bakta", mode: 'copy'
    conda "${projectDir}/modules/bakta/environment.yaml"
    memory { workflow.stubRun ? 64.MB : 16.GB * task.attempt }
    cpus { workflow.stubRun ? 1 : (params.threads >= 8 ? 8 : params.threads) }
    errorStrategy { (task.attempt <= 3) ? 'retry' : 'ignore' }

    input:
        tuple val(meta), path(assembly)

    output:
        tuple val(meta), path("${meta.sample_id}.embl.gz"), emit: embl
        tuple val(meta), path("${meta.sample_id}.faa"), emit: faa
        tuple val(meta), path("${meta.sample_id}.ffn"), emit: ffn
        tuple val(meta), path("${meta.sample_id}.fna"), emit: fna
        tuple val(meta), path("${meta.sample_id}.gbff"), emit: gbff
        tuple val(meta), path("${meta.sample_id}.gff3"), emit: gff
        tuple val(meta), path("${meta.sample_id}.hypotheticals.tsv"), emit: hypotheticals_tsv
        tuple val(meta), path("${meta.sample_id}.hypotheticals.faa"), emit: hypotheticals_faa
        tuple val(meta), path("${meta.sample_id}.tsv"), emit: tsv
        tuple val(meta), path("${meta.sample_id}.txt"), emit: txt
        tuple val(meta), path("${meta.sample_id}.json.gz"), emit: json

    script:
    if ( "${params.baktaDbType}" == "full" ) {
        baktaDb = "${params.databaseDir}/bakta/db-full"
    } else if ( "${params.baktaDbType}" == "light" ) {
        baktaDb = "${params.databaseDir}/bakta/db-light"
    } else {
        error "Invalid Bakta db type: ${params.baktaDbType}"
    }
    genus = meta.taxonomy[5].strip().length() > 1 ? "--genus " + meta.taxonomy[5].strip() as String : ""
    species = meta.species.strip().length() > 1 ? "--species " + meta.species.strip().split()[1] as String : ""
    """
    bakta --db "${baktaDb}" --prefix ${meta.sample_id} --force --output ./ ${genus} ${species} --threads $task.cpus ${assembly}
    pigz -9 -p ${task.cpus} ${meta.sample_id}.embl
    pigz -9 -p ${task.cpus} ${meta.sample_id}.json
    """

    stub:
    """
    touch ${meta.sample_id}.embl.gz
    touch ${meta.sample_id}.faa
    touch ${meta.sample_id}.ffn
    touch ${meta.sample_id}.fna
    touch ${meta.sample_id}.gbff
    touch ${meta.sample_id}.gff3
    touch ${meta.sample_id}.hypotheticals.tsv
    touch ${meta.sample_id}.hypotheticals.faa
    touch ${meta.sample_id}.tsv
    touch ${meta.sample_id}.txt
    touch ${meta.sample_id}.json.gz
    """
}
