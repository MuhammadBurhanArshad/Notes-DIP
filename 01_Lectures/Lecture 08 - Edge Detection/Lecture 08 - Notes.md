# Lecture 08 — Edge Detection

> **Sources**: `Lecture 8 Edge Detection.ppt` (ME 4821 Digital Image Processing — Dr. Faraz Junejo), class notes (`17 November 2026`), and `Prewitt Sobel and Roberts Operators/Edge operators.m`.

---

## 1. Overview & Binary Image Context

- A **binary image** represents foreground/edge pixels as `1` (white) and empty/background pixels as `0` (black).
- Binary segmentation can be approached in two main ways:
  - **Region-based**: Thresholding (Lecture 07).
  - **Boundary-based**: **Edge detection** (identifying abrupt gray-level discontinuities corresponding to object boundaries, material transitions, or lighting boundaries).
- **Ideal vs. Ramp Edges**:
  - An **ideal digital edge** has an instantaneous step transition.
  - A **ramp digital edge** transitions gradually over multiple pixels; the ramp length determines the edge thickness (fading edges are thick, sharp edges are thin).

---

## 2. General Edge Detection Pipeline

Because first- and second-order derivatives respond strongly to noise, edge detection typically follows three stages:

1. **Noise Reduction (Smoothing first)**: Apply a smoothing filter before differentiation—specifically a **Gaussian low-pass filter** when dealing with Gaussian noise.
   - *Trade-off*: Increasing smoothing ($\sigma$) suppresses noise and causes small objects/fine details to vanish, leaving only large object boundaries; too much smoothing degrades edge localization.
2. **Detection of Edge Points**: Apply gradient (1st-order) or Laplacian (2nd-order) operators to highlight candidate edge pixels.
3. **Edge Localization (Post-processing)**: Thin wide edge responses and remove false pixels / link broken edge segments.

---

## 3. First-Order Derivative (Gradient) Operators

An edge is modeled as a vector combining **magnitude** and **direction**:
$$\nabla f = \begin{bmatrix} g_x \\ g_y \end{bmatrix} = \begin{bmatrix} \frac{\partial f}{\partial x} \\ \frac{\partial f}{\partial y} \end{bmatrix}, \qquad M(x, y) = |\nabla f| = \sqrt{g_x^2 + g_y^2} \approx |g_x| + |g_y|, \qquad \theta(x, y) = \arctan\!\left(\frac{g_y}{g_x}\right)$$
Note that gradient components $g_x, g_y$ are linear, whereas the magnitude $M(x, y)$ is non-linear. All derivative masks sum to $0$ (zero response on constant regions).

### A. Roberts Cross Operator ($2 \times 2$ Diagonal Masks)
Looks along **diagonal** pixel differences ($M(x,y) \approx |z_9 - z_5| + |z_8 - z_6|$):
$$g_x = \begin{bmatrix} -1 & 0 \\ 0 & 1 \end{bmatrix}, \qquad g_y = \begin{bmatrix} 0 & -1 \\ 1 & 0 \end{bmatrix}$$
*(Also written with opposite sign conventions $[1, 0; 0, -1]$ and $[0, 1; -1, 0]$.)*
- **Pros**: Very simple, integer arithmetic over only 4 pixels.
- **Cons**: Highly sensitive to noise due to its tiny $2\times 2$ support.

### B. Prewitt Operator ($3 \times 3$ Masks)
Approximates horizontal and vertical partial derivatives with uniform weights across the $3\times 3$ block:
$$G_x = \begin{bmatrix} -1 & -1 & -1 \\ 0 & 0 & 0 \\ 1 & 1 & 1 \end{bmatrix}, \qquad G_y = \begin{bmatrix} -1 & 0 & 1 \\ -1 & 0 & 1 \\ -1 & 0 & 1 \end{bmatrix}$$
- Equal weighting along rows/columns computes differences while averaging orthogonally.
- MATLAB: `fspecial('prewitt')` or `edge(I, 'prewitt')`.

### C. Sobel Operator ($3 \times 3$ Masks)
Similar to Prewitt, but assigns weight **2** to the center-row/column neighbors to give higher importance to pixels aligned with the center and provide slightly stronger smoothing:
$$G_x = \begin{bmatrix} -1 & -2 & -1 \\ 0 & 0 & 0 \\ 1 & 2 & 1 \end{bmatrix}, \qquad G_y = \begin{bmatrix} -1 & 0 & 1 \\ -2 & 0 & 2 \\ -1 & 0 & 1 \end{bmatrix}$$
- Better noise suppression than Roberts and Prewitt.
- MATLAB: `fspecial('sobel')` or `edge(I, 'sobel')` (supports `'nothinning'` to skip default edge thinning, and `[BW, t, gv, gh] = edge(I, 'sobel')` to inspect directional gradients).
- Note in `Edge operators.m`: when thresholding squared edge energy $g_x^2 + g_y^2$, Sobel thresholds scale by $(4/3)^2$ relative to Prewitt (e.g., $900 \to 1600$) due to the mask row/column weight sum ($4$ vs. $3$).

---

## 4. Second-Order Derivative — Laplacian of Gaussian (LoG)

- **Principle**: Smooth the image first with a Gaussian filter (parameterized by standard deviation $\sigma$), then apply the **2nd-order Laplacian**.
- **Edge Criterion**: Peaks/valleys of the 1st derivative correspond to **zero-crossings** (sign changes from positive to negative or vice versa) of the 2nd derivative.
- **Role of $\sigma$**:
  - **$\sigma$ cannot be zero** in a Gaussian filter ($\sigma > 0$).
  - $\sigma$ controls the shape/spread of the Gaussian curve: **larger $\sigma$** yields heavier smoothing (noise and small objects vanish, leaving only major boundaries), while **smaller $\sigma$** retains fine details alongside more noise.
- MATLAB: `edge(I, 'log')` (default $\sigma = 2$).

---

## 5. Canny Edge Detector

One of the most effective edge detectors, built on **first-order derivatives** with two critical extra post-processing steps:

1. **Gaussian Smoothing**: Smooth input image with Gaussian LPF (standard deviation $\sigma > 0$; default $\sigma = 1$ in MATLAB).
2. **Gradient Computation**: Compute local gradient magnitude and direction at each pixel.
3. **Non-Maximum Suppression (Thinning)**: Suppresses pixels that are not local maxima along the gradient direction, thinning wide gradient ridges into 1-pixel-wide edges.
4. **Hysteresis Thresholding & Edge Linking**: Uses two thresholds $T = [T_{\text{low}}\; T_{\text{high}}]$:
   - Pixels $> T_{\text{high}}$ are **strong** edges.
   - Pixels between $T_{\text{low}}$ and $T_{\text{high}}$ are **weak** edges, retained only if 8-connected to strong edge pixels.
- **MATLAB Syntax**: `J = edge(I, 'canny', T, sigma);` (passing `[]` for `T` lets MATLAB auto-determine thresholds).
- **Display Scaling Note**: `imshow(abs(I_sobv), [])` uses `[]` to linearly map the image's minimum value to `0` (black) and maximum value to `1` (white) for visualization.

---

## 6. Lab Code (`Prewitt Sobel and Roberts Operators/Edge operators.m`)

Demonstrates manual 2D filtering via `imfilter(..., 'replicate')` on `bike.png` and `berndsface.png`, computing directional responses, log-compressed gradient energy $\log(g_x^2 + g_y^2 + 1)$, and binary edge maps across multiple magnitude thresholds for **Prewitt**, **Sobel**, and **Roberts**.
