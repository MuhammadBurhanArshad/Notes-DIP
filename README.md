# Notes-DIP (Digital Image Processing)

A structured collection of Digital Image Processing course lecture notes, laboratory code, assignments, datasets, and reference textbooks.

---

## Directory Structure

### [01_Lectures](file:///home/muhammad-burhan-arshad/Practice/DIP/Notes-DIP/01_Lectures)
Course lecture slide presentations and corresponding lab code implementations:
- **Lecture 01 - Introduction & Applications**: Digital image fundamentals, processing overview, and domain applications.
- **Lecture 02 - Introduction to Matlab Programming**: MATLAB syntax, image matrices, and basic visualization.
- **Lecture 03 - Image Enhancement Histogram**:
  - `1. Generating Histograms`: Plotting and interpreting image intensity distributions.
  - `2. Histogram Equalization`: Global contrast enhancement.
  - `3. Adaptive Histogram Equalization`: Local contrast enhancement (CLAHE / AHE).
- **Lecture 04 - Image Enhancement Point Processing**:
  - `1. Brightness & Contrast`: Power-law (gamma) transformations and scaling.
  - `2. Image Subtraction`: Change and mask detection through image subtraction.
  - `3. Defect Detection`: Automated PCB defect inspection via difference imaging.
- **Lecture 05 - Spatial Filtering Image Smoothing**: Linear and non-linear smoothing, average and Gaussian spatial filters.
- **Lecture 06 - Spatial Filtering Image Sharpening**: Laplacian and unsharp masking high-pass spatial filtering.
- **Lecture 07 - Image Segmentation & Thresholding**:
  - `1. Graylevel Thresholding`
  - `2. Global Thresholding` (Otsu's thresholding)
  - `3. Hole Filling`
  - `4. Region Labeling` (Connected components)
  - `5. Locally Adaptive Thresholding`
  - `Bar Code Detection`
  - `MAP Skin Detector`

---

### [02_Assignments](file:///home/muhammad-burhan-arshad/Practice/DIP/Notes-DIP/02_Assignments)
- **`DIP Assignment.pptx`**: Assignment specification and requirements.
- **`Calibration Frame Layout.docx`**: Calibration specifications for image processing.
- **`DIP Assignment Image Dataset/`** & **`DIP Assignment Image Dataset.zip`**: Medical X-ray radiograph dataset (lateral, AP, oblique views) used for the assignment.

---

### [03_Textbooks](file:///home/muhammad-burhan-arshad/Practice/DIP/Notes-DIP/03_Textbooks)
Core digital image processing reference literature:
- *Digital Image Processing using MATLAB* – R. C. Gonzalez, R. E. Woods, S. L. Eddins
- *Digital Image Processing (3rd Edition)* – R. C. Gonzalez & R. E. Woods
- *Practical Image and Video Processing Using MATLAB* – O. Marques (Wiley-IEEE)

---

### [04_Test_Images_and_Code](file:///home/muhammad-burhan-arshad/Practice/DIP/Notes-DIP/04_Test_Images_and_Code)
Standard benchmark test images (`cameraman.jpg`, `lenaTest3.jpg`, `peppers.png`, `coins1.png`, `rice.png`, `blobs.png`, etc.) along with standalone MATLAB utilities (`otsuu.m`, `meanthreshold.m`, `bitpln_slcing.m`, `imgview.m`).
