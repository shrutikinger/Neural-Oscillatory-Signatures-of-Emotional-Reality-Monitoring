Data_codes 

Overview

The figures and the statistical results reported in the manuscript  are organized into separate subfolders within the main
folder named:

    Data_codes

Each figure and the analyses associated with it has its own dedicated subfolder. These subfolders contain:

    
    A. MATLAB scripts for generating the figures
    B. Associated .mat data files 
    C. Statistical analyses corresponding to the results reported in the manuscript


How to Run the Code for A, B, C

To generate the figures and reproduce the analyses:

1.  Open MATLAB

2.  Navigate to the specific figure subfolder inside Data_Codes using
    the MATLAB command window. For example:

        cd('path_to_repository/Data_Codes/FigureX')

    Replace “FigureX” with the appropriate figure folder (e.g., Figure5_2,
    Figure5_3, Figure5_S1, Figure5_S2, Figure5_S3).

3.  Run the main script within that folder:

        run('FigureX_script.m')

    The script will: Generate the respective figure panels; Reproduce
    the statistical analyses; Print relevant statistical outputs in the
    MATLAB Command Window & Save the outputs as .csv



Notes
For any questions regarding data organization or code execution, please contact Shruti Kinger at shrutik@iiitd.ac.in


