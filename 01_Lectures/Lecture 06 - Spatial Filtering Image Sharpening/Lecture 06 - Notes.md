# Lecture 06 — Spatial Filtering: Image Sharpening

> **Sources**: `Lecture 6 Sp Filtering Img Sharpening.ppt` (ME 4821 Digital Image Processing — Dr. Faraz Junejo) and class notes (`20 October 2026`, completing the `(continued)` section on sharpening).

---

## 1. Image Sharpening Fundamentals

- **Objective**: Highlight fine details, edges, and abrupt gray-level transitions—or restore details lost to blurring.
- **Averaging vs. Differentiation**:
  - Smoothing filters average pixels (analogous to integration), so their mask coefficients are positive and **sum to 1**.
  - Sharpening filters approximate **spatial derivatives**, so their mask coefficients **sum to 0**—guaranteeing a **zero response in constant (flat) gray-level regions**.
- **Important Data-Type Rule in MATLAB**: Always convert `uint8` images to floating-point (`Id = im2double(I);`) before applying derivative/Laplacian filters. Derivative responses contain **negative values**, which `uint8` would truncate to `0`.

---

## 2. First-Order vs. Second-Order Spatial Derivatives

In discrete images, derivatives are approximated by finite differences:

- **First-Order Derivative**:
  $$\frac{\partial f(x, y)}{\partial x} = f(x+1, y) - f(x, y), \qquad \frac{\partial f(x, y)}{\partial y} = f(x, y+1) - f(x, y)$$
  - Zero in flat segments; nonzero at step/ramp onset *and throughout ramps*.
  - Produces **thick edges** and a strong response to gray-level steps.

- **Second-Order Derivative**:
  $$\frac{\partial^2 f(x, y)}{\partial x^2} = f(x+1, y) + f(x-1, y) - 2f(x, y), \qquad \frac{\partial^2 f(x, y)}{\partial y^2} = f(x, y+1) + f(x, y-1) - 2f(x, y)$$
  - Zero in flat regions *and along constant-slope ramps*; nonzero only at the onset and end of transitions (producing a double response / **zero-crossing** at steps).
  - Responds much more strongly to isolated points, thin lines, and fine details, making it superior for **image sharpening**.

---

## 3. The Laplacian Operator (2nd-Order Isotropic Filter)

The **Laplacian** is the simplest rotation-invariant (isotropic) linear 2nd-order derivative operator:
$$\nabla^2 f = \frac{\partial^2 f}{\partial x^2} + \frac{\partial^2 f}{\partial y^2} = f(x+1, y) + f(x-1, y) + f(x, y+1) + f(x, y-1) - 4f(x, y)$$

### Standard $3\times 3$ Laplacian Masks
- **4-neighbor (isotropic for $90^\circ$ rotations)**:
  $$\begin{bmatrix} 0 & 1 & 0 \\ 1 & -4 & 1 \\ 0 & 1 & 0 \end{bmatrix} \qquad \text{or} \qquad \begin{bmatrix} 0 & -1 & 0 \\ -1 & 4 & -1 \\ 0 & -1 & 0 \end{bmatrix}$$
- **8-neighbor (including diagonals; isotropic for $45^\circ$ rotations)**:
  $$\begin{bmatrix} 1 & 1 & 1 \\ 1 & -8 & 1 \\ 1 & 1 & 1 \end{bmatrix} \qquad \text{or} \qquad \begin{bmatrix} -1 & -1 & -1 \\ -1 & 8 & -1 \\ -1 & -1 & -1 \end{bmatrix}$$

### Sharpening Equation
$$g(x, y) = f(x, y) + c\left[\nabla^2 f(x, y)\right]$$
- $c = -1$ when the center mask coefficient is **negative** (subtract the Laplacian image from the original).
- $c = +1$ when the center mask coefficient is **positive** (add the Laplacian image to the original).

**MATLAB Example**:
```matlab
Id = im2double(imread('moon.tif'));
f = fspecial('laplacian', 0);      % center coefficient is negative
I_filt = imfilter(Id, f);
imshow(I_filt, []);                % scale dynamic range for viewing
I_sharp = imsubtract(Id, I_filt);  % subtract because center < 0
```

---

## 4. Unsharp Masking & High-Boost Filtering

Here **"unsharp" means blurred**. Sharpening is achieved by subtracting a blurred version of the image from the original to isolate high-frequency edges, then adding that mask back.

### Algorithm
1. **Blur** the original image $f(x, y)$ (using a Gaussian or averaging low-pass filter) to obtain $\bar{f}(x, y)$.
2. **Compute the unsharp mask**:
   $$g_{\text{mask}}(x, y) = f(x, y) - \bar{f}(x, y)$$
3. **Add weighted mask back to the original**:
   $$g(x, y) = f(x, y) + k \cdot g_{\text{mask}}(x, y)$$
   - **$k = 1$**: Standard **unsharp masking**.
   - **$k > 1$**: **High-boost filtering** (emphasizes edges more strongly; especially useful when the original image is **darker than desired**).
   - **$k < 1$**: Reduces the contribution of the unsharp mask.

### Single-Pass High-Boost Convolution Masks ($A \ge 1$)
Combining $A \cdot f(x,y) - \bar{f}(x,y)$ or $f + (A-1)f - \nabla^2 f$ yields two $3\times 3$ masks (4-neighbor and 8-neighbor):
$$\begin{bmatrix} 0 & -1 & 0 \\ -1 & A+4 & -1 \\ 0 & -1 & 0 \end{bmatrix}, \qquad \begin{bmatrix} -1 & -1 & -1 \\ -1 & A+8 & -1 \\ -1 & -1 & -1 \end{bmatrix}$$
- When $A = 1$, the center is $5$ (or $9$), producing standard Laplacian sharpening.
- As $A$ increases significantly, the central weight dominates and the output begins to resemble multiplying the original image by the constant $A$ (`immultiply(I, A)`).

**MATLAB Commands**:
- Step-by-step: `I_blur = imfilter(I, fspecial('average', 5)); I_mask = imsubtract(I, I_blur); I_sharp = imadd(I, I_mask);`
- Built-in kernel: `f_unsharp = fspecial('unsharp'); I_sharp = imfilter(I, f_unsharp);`

---

## 5. Region of Interest (ROI) Processing

When filtering should apply only to a selected sub-region of an image:
1. Create a binary ROI polygon mask with `BW = roipoly(I, c, r)` (`1` inside ROI, `0` outside).
2. Filter only inside the ROI with `J = roifilt2(H, I, BW)` (pixels where `BW == 0` remain unchanged).
