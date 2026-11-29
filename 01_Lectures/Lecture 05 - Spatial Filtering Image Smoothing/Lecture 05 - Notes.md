# Lecture 05 — Spatial Filtering: Image Smoothing

> **Sources**: `Lecture 5 Sp Filtering Img Smoothing.ppt` (ME 4821 Digital Image Processing — Dr. Faraz Junejo) and class notes (`20 October 2026`).

---

## 1. Spatial Filtering Fundamentals

- Unlike **point operations** (where each output pixel depends solely on the input pixel at the same coordinate, so they cannot blur or sharpen an image), **spatial filtering** computes each output pixel from a local neighborhood of pixels while preserving a 1:1 geometric mapping:
  $$g(x, y) = T[f](x, y)$$
- **Neighborhood / Mask Terminology**: The local rectangular window (usually odd-sized, e.g., $3\times 3$, $5\times 5$, $7\times 7$) around the center coordinate (**hot spot**) is also called a **mask**, **kernel**, **template**, **window**, or **sub-image**.
- **Linear Spatial Filtering** of an image $f$ with a filter mask $w$ of size $(2a+1) \times (2b+1)$:
  $$g(x, y) = \sum_{s=-a}^{a} \sum_{t=-b}^{b} w(s, t)\, f(x+s, y+t)$$

### Correlation vs. Convolution
- **Correlation**: Slides the mask $w$ directly over the image and sums elementwise products.
- **Convolution**: Same operation after rotating the filter mask by $180^\circ$. For symmetric masks (like mean and Gaussian filters), correlation and convolution yield identical results.
- **MATLAB functions**:
  - `g = imfilter(f, h, mode, boundary_options, size_options)` (`mode`: `'corr'` default or `'conv'`; `size_options`: `'same'` default or `'full'`)
  - `conv2(A, B, shape)` (`'full'`, `'same'`, `'valid'`) and `filter2(B, A)` (rotates kernel $180^\circ$ and calls `conv2`)
  - `h = fspecial(type, parameters)` (`'average'`, `'disk'`, `'gaussian'`, `'laplacian'`, `'log'`, `'motion'`, `'prewitt'`, `'sobel'`, `'unsharp'`)

### Handling Image Borders
When the mask extends past the image edges, missing pixels are handled via:
1. **Constant / Zero padding (`X`, default `X = 0`)**: Pads outside pixels with a constant (can introduce dark border artifacts).
2. **Replicate (`'replicate'`)**: Extends border pixel values outward (often preferred; minimal border artifacts).
3. **Symmetric / Mirror (`'symmetric'`)**: Mirrors pixel values across the boundary.
4. **Circular / Wrap-around (`'circular'`)**: Repeats the image periodically.
5. **Omit / Shrink**: Computes only valid interior pixels, producing a smaller output image.

---

## 2. Smoothing (Low-Pass) Spatial Filtering

Images look sharp where gray levels rise or drop abruptly and appear blurred where intensity transitions are smooth. **Smoothing filters** (also called **low-pass filters / LPF**) reduce sharp gray-level transitions by averaging neighboring pixel intensities.

### Two Primary Objectives
1. **Noise reduction**: Suppress random intensity spikes or high-frequency sensor noise.
2. **Extracting large details (gross representation)**: Blend small, irrelevant details into the background (and bridge small gaps in lines/curves) prior to object extraction or thresholding.

> **Trade-off**: Larger filter masks remove more noise and small details, but cause stronger blurring of true object edges.

---

## 3. Image Noise Models

Noise is modeled as unwanted interference during acquisition or transmission:

| Noise Type | Characteristics | Typical Cause | Recommended Filter |
| :--- | :--- | :--- | :--- |
| **Salt-and-Pepper (Impulsive)** | Sparse black (`0`) and white (`255`) pixel spikes | Equipment/sensor cell malfunction, memory error, synchronization/digitization error | **Order-statistics filters** (Median; Min for salt, Max for pepper) |
| **Additive Gaussian** | Independent zero-mean normal noise ($\sigma^2$) added to *every* pixel | Environmental/surrounding conditions, light levels, sensor temperature | **Linear averaging / Gaussian filter** |
| **Multiplicative (Speckle)** | Noise multiplies with the signal; noise amplitude depends on signal magnitude | Coherent imaging systems such as **ultrasound** | Adaptive/log-domain or smoothing filters |

MATLAB noise simulation: `Y = imnoise(X, 'salt & pepper', p)` (default `p = 0.05`; normalize `double` images to `[0, 1]` first) or `imnoise(X, 'gaussian')`.

---

## 4. Linear Smoothing Filters (Mask Weights Sum to 1)

### A. Simple Mean (Uniform Averaging) Filter
Replaces every pixel with the arithmetic mean of its neighborhood. For a $3\times 3$ box mask:
$$H(i, j) = \frac{1}{9} \begin{bmatrix} 1 & 1 & 1 \\ 1 & 1 & 1 \\ 1 & 1 & 1 \end{bmatrix}$$
- MATLAB: `fn = fspecial('average'); I_new = imfilter(I, fn);`

### B. Weighted Averaging Filter
Assigns greater weight to the center pixel and orthogonal neighbors than to diagonal corners, reducing edge blurring while preserving total weight $= 1$:
$$H = \frac{1}{16} \begin{bmatrix} 1 & 2 & 1 \\ 2 & 4 & 2 \\ 1 & 2 & 1 \end{bmatrix}$$
General normalized weighted averaging expression:
$$g(x, y) = \frac{\sum_{s=-a}^{a} \sum_{t=-b}^{b} w(s, t)\, f(x+s, y+t)}{\sum_{s=-a}^{a} \sum_{t=-b}^{b} w(s, t)}$$

### C. Gaussian Smoothing Filter
Samples a bell-shaped Gaussian distribution, weighting pixels smoothly by distance from the center:
- **1-D Gaussian** (zero mean, standard deviation $\sigma$):
  $$g_\sigma(x) = \frac{1}{\sqrt{2\pi}\,\sigma} \exp\!\left(-\frac{x^2}{2\sigma^2}\right)$$
- **2-D Gaussian** (isotropic / separable into $g_\sigma(x) \cdot g_\sigma(y)$):
  $$G_\sigma(x, y) = \frac{1}{2\pi\sigma^2} \exp\!\left(-\frac{x^2 + y^2}{2\sigma^2}\right)$$
- **Example $5\times 5$ integer approximation** ($\sigma = 1$):
  $$H = \frac{1}{273} \begin{bmatrix} 1 & 4 & 7 & 4 & 1 \\ 4 & 16 & 26 & 16 & 4 \\ 7 & 26 & 41 & 26 & 7 \\ 4 & 16 & 26 & 16 & 4 \\ 1 & 4 & 7 & 4 & 1 \end{bmatrix}$$
- **Why Gaussian performs better than uniform averaging**:
  - Uses distance-based weighted averaging (less sensitive to diagonal corner pixels).
  - Parameter $\sigma$ controls the curve width: larger $\sigma$ flattens the curve and increases blur/noise suppression; kernel size must grow with $\sigma$ so boundary weights approach $0$.
  - Produces a more natural blur and preserves edges better than a uniform mean filter of equal size.
- MATLAB: `fn_gau = fspecial('gaussian', 9, 1.5); I_new = imfilter(I, fn_gau);`

---

## 5. Non-Linear (Order-Statistics) Filters

Order-statistics filters rank (sort) pixel values in the neighborhood and select the $n$-th ordered value instead of computing a linear sum. They are especially effective for **salt-and-pepper (impulsive) noise** where linear averaging only smears the spikes.

| Filter | Operation in $M\times N$ Window | Effect & Best Use | MATLAB Command |
| :--- | :--- | :--- | :--- |
| **Median Filter** | Sorts neighborhood intensities and picks the midpoint (5th of 9 in $3\times 3$) | Best for **salt-and-pepper noise**; preserves sharp edges without inventing new gray levels, though thin lines/corners can erode and sorting is slower | `medfilt2(I, [3 3])` |
| **Min Filter** | Picks the minimum value (1st ranked) | Darkens the image; removes **salt** (isolated bright/white) noise spikes | `ordfilt2(I, 1, ones(3,3))` |
| **Max Filter** | Picks the maximum value (9th ranked in $3\times 3$) | Brightens the image; removes **pepper** (isolated dark/black) noise spikes | `ordfilt2(I, 9, ones(3,3))` |
