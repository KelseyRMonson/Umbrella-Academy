# Designing experiments for analysis

This is the directory for the hands-on part of the "Designing and checking single-cell and spatial experiments" class.

Below are the files contained in this directory, and their usage.

### 1. [Design_Clinic_Scenarios.md](Design_Clinic_Scenarios.md) (also as [.docx](Design_Clinic_Scenarios.docx))
Four flawed study designs (bulk RNA-seq, mouse single-cell, human tumor single-cell, spatial) to critique and redesign in pairs.

### 2. [Sample_Metadata_Template.xlsx](Sample_Metadata_Template.xlsx)
A sample metadata sheet to fill in for your redesigned study. The `dictionary` tab explains every column. ID and date columns are formatted as text so Excel does not convert them.

[Sample_Metadata_Template.csv](Sample_Metadata_Template.csv) holds the same column names, for use in R.

### 3. [Practice_Sample_Metadata.csv](Practice_Sample_Metadata.csv)
A made-up sample sheet for the R exercise: 12 mice from a single-cell experiment. Load it in R, inspect it with `str()` and `dim()`, and use `table()` to check whether anything lines up with the condition being compared.

### 4. README.md
The markdown (.md) file to generate this summary!
