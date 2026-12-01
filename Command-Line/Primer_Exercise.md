# Primer Exercise: Running and Reading QC on Minerva

This is the shortened command-line exercise for the single-cell and spatial prep primer. It covers the same skills as the full [Command Line Exercise](Command_Line_Exercise.md), but everything runs in your own work directory, and the practice data comes straight from this GitHub repository.

By the end you will have:
- 🗺️ navigated Minerva from the command line
- ☑️ run [fastp](https://github.com/OpenGene/fastp) on four RNA-seq samples as an LSF array job
- 📊 combined the QC reports with [MultiQC](https://github.com/MultiQC/MultiQC) and read the result

Keep the [command line cheat sheet](command_line_cheat_sheet.md) open as you go.

>⚠️**Before class:** you need a Minerva account and the name of the allocation account to use for this course. Log in once before class to check that your account works.

## Step 1: Set up your course folder and get the data
Log in to Minerva, then go to your personal work directory and make a folder for this exercise:
``` Shell
cd /sc/arion/work/$USER
mkdir ua_primer
cd ua_primer
```
`$USER` is filled in with your Minerva user ID automatically.

Now download the course repository, which includes the four practice samples (about 18 MB in total):
``` Shell
git clone https://github.com/KelseyRMonson/Umbrella-Academy.git
ls Umbrella-Academy/Command-Line/master_data
```
You should see four sample folders, `SRR6357070` to `SRR6357073`. Each holds a forward (`_1.fastq.gz`) and reverse (`_2.fastq.gz`) read file.

>💡**Tip:** If `git` is not found, try `module load git` and run the clone again.

## Step 2: Make a sample list
The array job reads one sample folder per line from a sample list. Make a `scripts` folder, then write the full path of every sample folder into a list inside it:
``` Shell
mkdir scripts
cd Umbrella-Academy/Command-Line/master_data
printf '%s\n' "$PWD"/* > /sc/arion/work/$USER/ua_primer/scripts/samplelist.txt
cat /sc/arion/work/$USER/ua_primer/scripts/samplelist.txt
```
- **`printf '%s\n'`** prints each item on its own line.
- **`"$PWD"/*`** expands to the full path of everything in the current folder.
- **`>`** sends the output into a file instead of the screen.

Check that the list has exactly four lines, one per sample.

## Step 3: Copy and edit the script
Copy the primer script into your `scripts` folder and open it:
``` Shell
cd /sc/arion/work/$USER/ua_primer/scripts
cp ../Umbrella-Academy/Command-Line/FastP_primer.sh .
nano FastP_primer.sh
```
Change `acc_YOUR_ALLOCATION` on the second line to the course allocation account. Save and exit with `ctrl + o`, `Enter`, `ctrl + x`.

Read the rest of the script before moving on. Which lines decide where the output goes?

## Step 4: Test on one sample, then debug
Always test an array job on one sample first. From the `scripts` folder:
``` Shell
bsub -J fastp[1] < FastP_primer.sh
bjobs
```
- `-J fastp[1]` names the job `fastp` and runs array task 1 only, which is the first line of the sample list.
- `bjobs` shows whether the job is pending, running or finished.

When it finishes, an `out` and an `err` file appear in the `scripts` folder. Open them with `less` (press `q` to close):
``` Shell
ls
less out.<jobID>.1
```
**Did it work? How do you know?** The `out` file should end with "Finished fastp trimming", and `../trimmed/SRR6357070/` should hold two trimmed FASTQ files and two reports.

> 🐞 **Did your job fail?** Read the `err` file first. Common causes: the allocation line was not edited, the sample list has the wrong number of lines, or the job was submitted from a different folder than the one holding the script.

## Step 5: Run the remaining samples
``` Shell
bsub -J fastp[2-4] < FastP_primer.sh
bjobs
```
Tasks 2 to 4 run at the same time. When they finish, check that each sample has its own folder in `../trimmed/`.

## Step 6: Run MultiQC in an interactive session
MultiQC is light, but it is still more than the login node is for. Request a short interactive session, replacing the allocation with the course one:
``` Shell
bsub -Is -n 1 -R "rusage[mem=4000]" -P acc_YOUR_ALLOCATION -W 30 /bin/bash
```
Once you are on a compute node, load Python, check the MultiQC version, and run it on your fastp output:
``` Shell
module load python
python -m multiqc --version
cd /sc/arion/work/$USER/ua_primer/trimmed
python -m multiqc .
exit
```
`multiqc_report.html` is the report. `multiqc_data/` holds the numbers behind it. `exit` ends the interactive session.

Write down the MultiQC version. The AI features in Step 9 need version 1.27 or newer.

## Step 7: Download the report
HTML reports need a browser, so copy `multiqc_report.html` to your laptop with an SFTP program:
- 🪟 **Windows:** [WinSCP](https://winscp.net/eng/index.php)
- 🍏 **Mac:** [Cyberduck](https://cyberduck.io/)

The file is in `/sc/arion/work/<your user ID>/ua_primer/trimmed/`. Open it in your browser.

## Step 8: Read the report
QC is a comparison more than a pass mark: you are looking for samples that differ from the rest, and for anything that differs from what the experiment should produce. Work through the report from the top.

### General Statistics table
One row per sample. Sort a column by clicking its header.

| Column | What it tells you | What to look for |
|---|---|---|
| Reads Before / After Filtering | How much sequence each sample has | Similar numbers across samples. A sample with far fewer reads has less power and may have failed. |
| % PF (Reads) | Percent of reads that passed fastp's filters | Most reads should pass. A low value means many reads were too short, low quality, or full of Ns. |
| % Adapter | Percent of reads where fastp found adapter sequence | High adapter content means short fragments, for example from degraded RNA. fastp trims it, but the sample has less usable sequence. |
| % Duplication | Percent of reads that are exact duplicates, before filtering | RNA-seq is expected to show duplication, because highly expressed genes produce many identical reads. Look for one sample that is far above the others. |
| GC content | Average GC percent after filtering | Samples from one organism and one library type should be close to each other. An outlier can mean contamination. |

### fastp sections
- **Filtered Reads:** why reads were removed (low quality, too many Ns, too short). Check whether one reason dominates in one sample.
- **Duplication Rates:** how many reads are duplicated how many times. Compare the shapes across samples.
- **Insert Sizes:** fragment lengths estimated from read pairs that overlap. Many very short inserts go with high adapter content.
- **Sequence Quality:** average base quality along the read, before and after filtering. Quality usually drops toward the end of the read, more so for read 2. It should improve after filtering.
- **GC Content:** base composition along the read. In RNA-seq the first few bases often look uneven because of random-primer bias; the rest of the read should be flat.
- **N content:** bases the sequencer could not call. It should be near zero everywhere. A spike at one position points to a problem in that sequencing cycle.
- **Overrepresented Sequences:** sequences that appear far more often than expected. In RNA-seq these are often very highly expressed transcripts or ribosomal RNA, but adapter dimers show up here too.

### What this report cannot tell you
fastp only looks at the reads themselves. Whether reads map to the right genome, how much is ribosomal RNA, and whether the library is stranded as expected all need later steps, such as an alignment QC tool. For single-cell data, Cell Ranger's `web_summary.html` plays this role and is covered in the single-cell course.

**Write down three things:** the sample you would look at most closely and why, one thing that looks normal and how you know, and one question the report raises that it cannot answer.

## Step 9: Compare your reading with an AI summary
MultiQC 1.27 and newer can draft a summary of the report with a large language model. The report's toolbox (the bar on the right) has an AI panel. In its **Copy prompts** mode, the **Summarize** buttons copy a ready-made prompt instead of calling an AI service, so no account or API key is needed.

1. Open the AI panel in the toolbox and switch it to **Copy prompts**.
2. Click **Summarize** at the top of the report to copy the prompt.
3. Paste the prompt into ChatGPT or Claude.
4. Compare its summary with your three notes from Step 8:
   - Did it flag the same sample? Did it miss anything you noticed?
   - Pick one claim it makes and check it against the plot or table it refers to. Is it right?
   - Does it say anything the report cannot support, such as a statement about mapping or biology?

>⚠️**Important:** these practice samples are public, so pasting their report is fine. Never paste a report from patient samples or unpublished data into an AI tool unless your institution has approved that tool for that data. The **Anonymize samples** option in the AI panel hides sample names, but the QC values are still sent.

If your MultiQC version is older than 1.27 there is no AI panel. Your instructor will share a report made with a newer version for this step.

## 🎉 Congratulations!
You ran fastp as an array job on Minerva, combined the results with MultiQC, and read the report yourself before checking it against an AI summary. The same pattern (a sample list, an array job, then MultiQC across all samples) is how most sequencing data gets processed on the cluster, including single-cell and spatial data.
