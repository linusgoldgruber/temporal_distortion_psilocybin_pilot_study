import pandas as pd
from glob import glob
from nilearn.maskers import NiftiLabelsMasker

# --------------------
# Paths
# --------------------
atlas_path = "atlases/HarvardOxford-cort-maxprob-thr25-2mm.nii.gz"

# auto-discover all preprocessed resting-state BOLD files
bold_files = sorted(glob(
    "fmri_drugs_dmn/derivatives/sub-*/ses-*/func/"
    "*_task-BOLDREST2_dir-*_run-*_echo-*_part-mag_"
    "space-MNI152NLin2009cAsym_desc-preproc_bold.nii.gz"
))

assert len(bold_files) > 0, "No BOLD files found — check paths"

# --------------------
# ROI definitions (atlas label indices; 1-based)
# --------------------
roi_labels = {
    "mPFC": [24],
    "PCC": [29, 30],
    "aMTL": [33],
    "Insula": [1],
    "SMA": [25]
}

# --------------------
# Masker (fit once per file)
# --------------------

rows = []

# --------------------
# Extraction
# --------------------
for bold in bold_files:
    print(f"Processing: {bold}")

    masker = NiftiLabelsMasker(
        labels_img=atlas_path,
        standardize=False
    )

    data = masker.fit_transform(bold)

    for roi, labels in roi_labels.items():
        idx = [l - 1 for l in labels]
        ts = data[:, idx].mean(axis=1)

        rows.append({
            "file": bold,
            "roi": roi,
            "time_series": ts
        })


# --------------------
# Save
# --------------------
df = pd.DataFrame(rows)
df.to_pickle("roi_timeseries.pkl")

print(df.head())
print(df.iloc[0]["time_series"].shape)

print("Done. Saved roi_timeseries.pkl")

