# Data Analysis Preparation ------------------------------------------------
setwd("/Users/goldi/Documents/1-Uni-Unterlagen/MEICogSci/Assignments/Consciousness/Capstone-Project/")
getwd()
install.packages("readxl")   # once
install.packages("reticulate")
install.packages("tidyverse")
install.packages(c("oro.nifti", "RNifti", "neurobase"))
library(readxl)
library(readr)
library(dplyr)
library(tidyr)
library(stringr)
library(neurobase)
library(purrr)
library(reticulate)
library(tidyverse)
library(RNifti)
library(oro.nifti)

# Read data -------------------------------------------------------
data <- read_excel("/Users/goldi/Documents/1-Uni-Unterlagen/MEICogSci/Assignments/Consciousness/Capstone-Project/MEQ_TIME.xlsx", sheet = "4R")
glimpse(data)
data <- data %>%
  rename(
    subject = subID,
    d_time  = `∆Time`,
    d_self  = `∆Self`
  )

select(data, subject, d_time, d_self)

# Calculate inter-correlation -------------------------------
r_time_self <- cor(data$d_time, data$d_self)
r_time_self # r = 0.829, strong overlap

# Visualize -------------------------------------------------
plot(
  data$d_time, data$d_self,
  xlab = "Δ Time",
  ylab = "Δ Self",
  main = "Intercorrelation of MEQ Constructs"
)
abline(lm(d_self ~ d_time, data = data))

# Residualization -------------------------------------------
data <- data %>%
  mutate(
    time_resid = residuals(lm(d_time ~ d_self))
  )
data <- data %>%
  mutate(
    self_resid = residuals(lm(d_self ~ d_time))
  )
select(data, subject, d_time, d_self, time_resid, self_resid)

# Export Data so far -----------------------------------------
write_csv(data, "MEQ_delta_scores_locked.csv")

# fmriprep processing ---------------------------------------------------------

list.files(
  "fmri_drugs_dmn/derivatives",
  recursive = TRUE,
  pattern = "bold.nii.gz"
)

# Create Session Key -----------------------------------------
session_key <- tibble(
  subject   = c("sub-P1","sub-P1",
                "sub-P2","sub-P2",
                "sub-P3","sub-P3",
                "sub-P4","sub-P4",
                "sub-P5","sub-P5",
                "sub-P6","sub-P6"),
  
  session   = c("ses-6","ses-11",
                "ses-10","ses-16",
                "ses-8","ses-12",
                "ses-6","ses-10",
                "ses-6","ses-10",
                "ses-5","ses-9"),
  
  condition = c("MTP","PSIL",   # P1
                "PSIL","MTP",   # P2
                "MTP","PSIL",   # P3
                "MTP","PSIL",   # P4
                "PSIL","MTP",   # P5
                "MTP","PSIL")   # P6
)

# Load Atlas --------------------------------------------
atlas <- readNifti("atlases/HarvardOxford-cort-maxprob-thr0-1mm.nii.gz")

# Define ROIs -------------------------------------------
roi_labels <- list(
  mPFC = c(24),
  PCC  = c(29, 30),
  aMTL = c(33),
  Insula = c(1),
  SMA = c(25)
)
# Load BOLD Files -----------------------------------------
bold_files <- tibble(
  file = list.files(
    "fmri_drugs_dmn/derivatives",
    recursive = TRUE,
    pattern = "desc-preproc_bold.nii.gz",
    full.names = TRUE
  )
) %>%
  mutate(
    subject = str_extract(file, "sub-P[0-9]+"),
    session = str_extract(file, "ses-[0-9]+")
  )

# Sanity Check
bold_files

# Load and test ROI time series ---------------------------
df <- read_csv("roi_timeseries_long.csv")

# Reshape to wide ----------------------------------------
df_wide <- df %>%
  select(subject, session, run, roi, time_series) %>%
  pivot_wider(
    names_from  = roi,
    values_from = time_series,
    values_fn   = list
  )


# Compute run-level functional connectivity ---------------
fc_run <- df_wide %>%
  mutate(
    fc_mPFC_PCC = map2_dbl(mPFC, PCC, cor),
    fc_aMTL_PCC = map2_dbl(aMTL, PCC, cor),
    fc_Ins_SMA  = map2_dbl(Insula, SMA, cor)
  )

fc_run <- fc_run %>%
  mutate(
    z_mPFC_PCC = atanh(fc_mPFC_PCC),
    z_aMTL_PCC = atanh(fc_aMTL_PCC),
    z_Ins_SMA  = atanh(fc_Ins_SMA)
  )

# Sanity Check
select(fc_run, subject, session, run, z_mPFC_PCC, z_aMTL_PCC, z_Ins_SMA)


# Collapse runs
fc_session <- fc_run %>%
  group_by(subject, session) %>%
  summarise(
    z_mPFC_PCC = mean(z_mPFC_PCC),
    z_aMTL_PCC = mean(z_aMTL_PCC),
    z_Ins_SMA  = mean(z_Ins_SMA),
    .groups = "drop"
  )
# Sanity Check
fc_session

# Attatch Session Key ------------------------------------
fc_session <- fc_session %>%
  left_join(session_key, by = c("subject", "session"))

# Compute ∆FC (within-person differences) ----------------
fc_delta <- fc_session %>%
  group_by(subject) %>%
  summarise(
    dFC_mPFC_PCC =
      z_mPFC_PCC[condition == "PSIL"] -
      z_mPFC_PCC[condition == "MTP"],
    
    dFC_aMTL_PCC =
      z_aMTL_PCC[condition == "PSIL"] -
      z_aMTL_PCC[condition == "MTP"],
    
    dFC_Ins_SMA =
      z_Ins_SMA[condition == "PSIL"] -
      z_Ins_SMA[condition == "MTP"],
    
    .groups = "drop"
  )

# Sanity Check
fc_delta

# Reconcile naming conventions
unique(data$subject)
fc_delta <- fc_delta %>%
  mutate(subject = gsub("^sub-", "", subject))

# Merge ---------------------------------------------------
analysis_df <- fc_delta %>%
  left_join(data, by = "subject")
analysis_df

# Run correlations --------------
cor(analysis_df$dFC_aMTL_PCC, analysis_df$d_time)
cor(analysis_df$dFC_aMTL_PCC, analysis_df$d_self)
cor(analysis_df$dFC_aMTL_PCC, analysis_df$time_resid)

cor(analysis_df$dFC_mPFC_PCC, analysis_df$d_time)
cor(analysis_df$dFC_mPFC_PCC, analysis_df$d_self)
cor(analysis_df$dFC_mPFC_PCC, analysis_df$time_resid)


cor(analysis_df$dFC_Ins_SMA, analysis_df$d_time)
cor(analysis_df$dFC_Ins_SMA, analysis_df$d_self)
cor(analysis_df$dFC_Ins_SMA, analysis_df$time_resid)

