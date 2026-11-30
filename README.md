Data_codes – Neural Oscillatory Correlates of Emotional Reality Monitoring

Overview

## 1. Downloading the Data

The dataset required to reproduce the analyses is available on Zenodo: [Insert Zenodo link].

Download the dataset(.mat files) and locate the corresponding folders containing the data required for each figure and its associated analysis.

## 2. Downloading the Code

After downloading the data from Zenodo, download the **Data_Codes** folder and the **README** file from the GitHub repository: [Insert GitHub link].

The Data_Codes folder contains the MATLAB scripts and statistical analysis files required to generate the figures and reproduce the statistical results reported in the manuscript.

## 3. Overview of the Code Organization

The scripts and statistical results are organized into separate subfolders within the main folder named:

**Data_Codes**

Each figure and its associated analyses have a dedicated subfolder. These subfolders contain:

A. MATLAB scripts for generating the corresponding figure panels.

B. Statistical analysis scripts for reproducing the results reported in the manuscript.

## 4. Copy the corresponding MATLAB script (e.g., Figure5_2.m) from the GitHub repository and place it in the matching data subfolder (e.g., Figure5_2) downloaded from Zenodo.

## 5. Run the Code (Figures A and B)

To generate the figures and reproduce the statistical analyses:

1. Open MATLAB.
2. Navigate to the specific figure subfolder within `Data_Codes` using the MATLAB Command Window. For example:

```matlab
cd('path_to_repository/Data_Codes/FigureX')
```

Replace `FigureX` with the appropriate figure folder (e.g., `Figure5_2`, `Figure5_3`, or `Figure5_4`).

4. Run the corresponding main MATLAB script:

```matlab
run('FigureX_script.m')
```

The script will:
- Generate the corresponding figure panels.
- Reproduce the statistical analyses.
- Display relevant statistical outputs in the MATLAB Command Window.

**Note:** Ensure that the data folders downloaded from Zenodo are placed in the appropriate locations and that the file paths in the MATLAB scripts correctly point to the downloaded data.

For questions regarding data organization or code execution, please contact:

Shruti Kinger  
shrutik@iiitd.ac.in
