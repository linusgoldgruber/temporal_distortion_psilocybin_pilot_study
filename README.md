# temporal_distortion_psilocybin_pilot_study
# Temporal Distortion Psilocybin Pilot Study — Analysis Repository

## Overview

This repository contains analysis code and derived behavioral/fMRI measures for a pilot study investigating temporal perception changes and subjective effects under psilocybin.

The repository mainly provides the scripts used to extract regional fMRI signals and relate them to questionnaire-based measures of experience. It includes processed tabular outputs required for the statistical analyses but does not contain the underlying neuroimaging datasets.

---

## Repository Structure

```
.
├── Licenses/
├── correlation.R
├── extract_rois.py
├── extract_rois_mod.py
├── MEQ_TIME.xlsx
├── MEQ_delta_scores_locked.csv
├── roi_timeseries.pkl
├── roi_timeseries_long.csv
├── freesurfer/          (not tracked in git)
└── fmri_drugs_dmn/      (not tracked in git)
```

### Behavioral Data

**MEQ_TIME.xlsx**
Behavioral and questionnaire measures, including temporal perception metrics and subjective experience ratings.

**MEQ_delta_scores_locked.csv**
Precomputed change scores derived from the questionnaire data and aligned to the imaging sessions.

---

### ROI / Imaging Outputs

**roi_timeseries.pkl**
Serialized Python object containing extracted ROI BOLD time series for each participant/scan. This serves as the main intermediate dataset used for the statistical analyses.

**roi_timeseries_long.csv**
Long-format version of the ROI time series table prepared for statistical analysis in R.

---

### Code

**extract_rois.py**
Primary ROI extraction script.
Loads preprocessed fMRI data and extracts regional mean BOLD time series.

**extract_rois_mod.py**
Modified version of the ROI extraction script containing alternative or adjusted processing steps.

**correlation.R**
Statistical analysis script used to relate ROI activity to behavioral and questionnaire measures.

---

## Data Availability

The repository does not contain the full neuroimaging data or large derivative outputs (e.g., Freesurfer reconstructions or preprocessed fMRI volumes).

If access to these data is required for academic purposes, please contact the repository author.

