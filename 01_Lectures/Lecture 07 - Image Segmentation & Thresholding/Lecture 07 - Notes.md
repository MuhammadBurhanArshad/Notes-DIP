# Lecture 07 — Image Segmentation & Thresholding

> **Sources**: `Lecture 7 Img Seg Thresholding.ppt` (ME 4821 Digital Image Processing — Dr. Faraz Junejo), class notes (`24 November 2026`), and lab implementations in this directory.

---

## 1. Image Enhancement vs. Segmentation

- **Image Enhancement** (Lectures 03–06): Takes an image as input and produces an improved image as output.
- **Image Segmentation**: Extracts decision-making information by **separating foreground objects of interest from the background**.
  - Output is typically a **binary image** composed of black (`0`) and white (`1`) pixels.
  - Two primary segmentation paradigms:
    1. **Region-based thresholding** (partitions entire regions by intensity — *this lecture*).
    2. **Boundary-based edge detection** (detects discontinuities along object edges — *Lecture 08*).

---

## 2. Thresholding Fundamentals

Given a grayscale image $f(x, y)$ and an intensity reference marker (**threshold**) $T$, single-value thresholding produces a binary image:
$$g(x, y) = \begin{cases} 1 & \text{if } f(x, y) > T \\ 0 & \text{if } f(x, y) \le T \end{cases}$$

- **Dynamic vs. Static Thresholds**: $T$ must be **dynamic** (computed automatically from the image), not hardcoded/static, because fixed thresholds fail when lighting, contrast, or object intensities change.
- **Bimodal Histogram**: When dark objects sit on a light background (or vice versa), the intensity histogram exhibits two tall, narrow, symmetric peaks separated by a deep valley where $T$ can be placed.
- **Hysteresis Thresholding**: When no clean valley separates object and background intensities, **two thresholds** ($T_{\text{low}}, T_{\text{high}}$) are used—pixels above $T_{\text{high}}$ are definite object pixels, pixels below $T_{\text{low}}$ are background, and intermediate pixels are kept as object pixels only if adjacent to definite object pixels.

---

## 3. Automatic Global Thresholding Algorithms

### A. Basic Global Thresholding (Iterative Mean — `meanthreshold.m`)
Works well on images with reasonable contrast:
1. Choose an initial estimate $T$ (typically the midpoint between $\min(I)$ and $\max(I)$, or the image mean).
2. Partition pixels into $G_1$ (intensities $> T$) and $G_2$ (intensities $\le T$).
3. Compute the mean intensities $\mu_1$ of $G_1$ and $\mu_2$ of $G_2$.
4. Update the threshold:
   $$T_{\text{new}} = \frac{\mu_1 + \mu_2}{2}$$
5. Repeat steps 2–4 until $|T_{\text{new}} - T|$ is below a small convergence tolerance.

### B. Optimum Global Thresholding — Otsu's Method (`otsuu.m`, `graythresh`)
Selects the threshold $T$ that makes the foreground and background clusters as tight as possible by **maximizing the between-class variance (BCV)**—remaining effective even when two histogram peaks are not sharply separated:
1. For each candidate threshold $T$, split pixels into $C_0$ ($\le T$, count $N_0$, mean $\mu_0$) and $C_1$ ($> T$, count $N_1$, mean $\mu_1$), with global mean $M_T = \frac{N_0\mu_0 + N_1\mu_1}{N_0 + N_1}$.
2. Compute between-class variance:
   $$\sigma^2(T) = N_0(\mu_0 - M_T)^2 + N_1(\mu_1 - M_T)^2 \quad \Longleftrightarrow \quad \sigma_b^2(T) = w_{\text{bg}}\,w_{\text{fg}}\,(\mu_{\text{fg}} - \mu_{\text{bg}})^2$$
3. Pick $T^*$ that maximizes $\sigma^2(T)$.
- **MATLAB**: `level = graythresh(img); bwImg = im2bw(img, level);` (`otsuThresh = round(level * 255)`).

---

## 4. Limitations of Global Thresholding & Locally Adaptive Thresholding

- **Intensity-Only Limitation**: Global thresholding considers intensity alone without spatial pixel relationships, making it vulnerable to noise and **object shadows**.
- **Uneven Illumination**: An illumination gradient across the scene shifts foreground and background intensities together, ruining any single global threshold.
- **Locally Adaptive Thresholding** (`5. Locally Adaptive Thresholding/Locally Adaptive Thresholding.m`):
  1. Subdivide the image into smaller overlapping local regions/tiles where illumination is approximately uniform.
  2. Check local variance (`varStep > varThresh`):
     - High-variance tiles (containing edges/objects) are thresholded using **local Otsu** (`graythresh(tile)`).
     - Low-variance (uniform) tiles are classified using **local mean** relative to row/global thresholds.

---

## 5. Lab Implementations & Post-Processing Directory Guide

| Folder / Script | Key Concepts & MATLAB Functions |
| :--- | :--- |
| `1. Graylevel Thresholding/Gray-level thresholding.m` | Manual intensity thresholding (`img < 105`) and binary-mask overlay |
| `2. Global Thresholding/Global_Thresholding.m` | Otsu thresholding (`graythresh`, `im2bw`) and histogram threshold marker |
| `2. Global Thresholding/visualizeOtsu.m` | Animates between-class variance $\sigma_b^2(T)$ across $T = 1\dots 256$ |
| `3. Hole Filling/Hole filling.m` | Removes interior binary holes using `imfill(bwImg, 'holes')` |
| `4. Region Labeling/Region labeling.m` | 8-connected component labeling (`bwlabel(bwImg, 8)`) and color visualization (`label2rgb`) |
| `5. Locally Adaptive Thresholding/Locally Adaptive Thresholding.m` | Tile-wise local Otsu vs. local mean thresholding for uneven illumination |
| `Bar Code Detection/Bar Code Detection.m` & `localAdaptiveOtsu.m` | Local adaptive Otsu + `regionprops` filtering by eccentricity, major-axis length, and orientation |
| `MAP Skin Detector/MAP Skin Detector.m` & `areaFilter.m` | Quantized 3D RGB Maximum A Posteriori (MAP) skin classifier + connected-component area filtering |
| `meanthreshold.m` & `otsuu.m` | From-scratch implementations of iterative global mean and Otsu thresholding |
