# Design Clinic: Spot the Flaw, Fix the Design

Work in pairs. Each pair takes one scenario. You have 25 minutes in total: about 10 to find the problems, 10 to redesign, and 5 to fill in the metadata sheet for your redesign. Everyone starts with the warm-up together.

For every scenario, answer the same four questions:

1. What is the biological question, and what is the true sample size (n) per group?
2. Which technical factors line up perfectly with the condition being compared?
3. If the analysis finds a difference between groups, what else could explain it?
4. How would you redesign the study, using about the same budget?

> Tip: a factor is confounded with the condition when every sample in one group shares one value of it and every sample in the other group shares another. Once that happens, no analysis can separate the two.

## Warm-up (everyone): bulk RNA-seq

A lab compares 6 tumors from patients who relapsed with 6 tumors from patients who did not. Over a busy spring, this is what happened:

| Samples | Group | RNA extraction | Kit | Sequencing |
|---|---|---|---|---|
| 1–6 | Relapse | March, by Student A | Kit X | Lane 1 |
| 7–12 | No relapse | May, by Student B | Kit Y | Lane 2 |

The first PCA plot splits the samples cleanly into two groups along PC1. The lab is delighted.

## Scenario 1: mouse single-cell RNA-seq

A lab tests whether a drug changes immune cells in the spleen. They treat 4 mice with the drug and 4 with vehicle, then run 10x Chromium single-cell RNA-seq, one mouse per channel.

| Mice | Group | Harvest and dissociation | Who dissociated | Chromium chip |
|---|---|---|---|---|
| T1–T4 | Drug | Monday | Postdoc | Chip 1, channels 1–4 |
| V1–V4 | Vehicle | Tuesday | New technician | Chip 2, channels 1–4 |

The Tuesday samples sat on ice longer before loading and have lower viability. After clustering, one T cell cluster is almost entirely drug-treated cells.

## Scenario 2: human tumor single-cell RNA-seq

A team wants to know why some patients respond to immunotherapy. They profile pre-treatment biopsies from 2 responders and 2 non-responders, about 10,000 cells per patient. Responder biopsies came from one hospital site and non-responder biopsies from another.

The analysis compares all responder T cells with all non-responder T cells using a cell-level test. It finds thousands of differentially expressed genes, many with p-values below 10⁻⁵⁰. The draft abstract says the result comes from "over 40,000 cells".

## Scenario 3: spatial transcriptomics

A team studies the tumor–stroma boundary with Visium on FFPE tissue. Each slide has four capture areas.

| Slide | Capture area | Tissue | Patient and block |
|---|---|---|---|
| Slide 1 | A, B, C | Tumor | Patient 1, block 1 (three serial sections) |
| Slide 1 | D | Tumor | Patient 2, block 1 |
| Slide 2 | A, B, C, D | Adjacent normal | Patient 3, blocks 1–4 |

The tumor blocks are 8 years old; the normal blocks were cut last month. The methods section describes "four tumor replicates and four normal replicates".

## Redesign worksheet

Sketch your redesign in a table like this one, with one row per sample. Add columns for anything else that could differ between batches.

| Sample | Subject | Condition | Batch (day or run) | Chip, lane or slide | Notes |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |
| | | | | | |
| | | | | | |

Then fill in the course metadata sheet (`Sample_Metadata_Template.xlsx`) for your redesigned study. Use made-up but realistic values.
