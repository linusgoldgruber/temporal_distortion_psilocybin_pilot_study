from nilearn import plotting, image
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Patch
from matplotlib.colors import ListedColormap, to_rgba

atlas = image.load_img("/Users/goldi/Documents/1-Uni-Unterlagen/MEICogSci/Assignments/Consciousness/Capstone-Project/atlases/HarvardOxford-cort-maxprob-thr25-2mm.nii.gz")

roi_labels = {
    "mPFC":   {"labels": [25],     "alpha": 0.6, "color": "red"},
    "PCC":    {"labels": [30, 31],  "alpha": 0.6, "color": "blue"},
    "aMTL":   {"labels": [34],      "alpha": 0.6, "color": "green"},
    "Insula": {"labels": [2],       "alpha": 0.6, "color": "purple"},
    "SMA":    {"labels": [26],      "alpha": 0.6, "color": "orange"},
}

# Create the glass brain with white background
display = plotting.plot_glass_brain(None, display_mode="lyrz", black_bg=False)

legend_patches = []

for name, cfg in roi_labels.items():
    # build expression that selects any of the labels for this ROI
    expr = " | ".join([f"(img == {lab})" for lab in cfg["labels"]])
    mask = image.math_img(f"({expr})", img=atlas)  # boolean mask -> 0/1 image

    # single-color colormap for this ROI so overlay color is exact
    cmap = ListedColormap([cfg["color"]])

    display.add_overlay(
        mask,
        cmap=cmap,
        alpha=cfg["alpha"],
        vmin=0,
        vmax=1,
    )

    # legend patch uses same color + alpha so it matches the overlay visually
    legend_patches.append(
        Patch(facecolor=to_rgba(cfg["color"], cfg["alpha"]), edgecolor="none", label=name)
    )

# place legend (adjust loc/ncol to taste)
plt.legend(
    handles=legend_patches,
    loc="upper center",
    bbox_to_anchor=(0.5, -0.05),
    ncol=5,
    frameon=False,
)
plotting.show()