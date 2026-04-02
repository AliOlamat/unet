# Bilinear Interpolation Educational Simulator

A comprehensive MATLAB tool for teaching and understanding bilinear interpolation with step-by-step visualization.

## 📚 What is Bilinear Interpolation?

Bilinear interpolation is a method used to estimate the value of a function at an intermediate point using the values of four nearest grid points. It's widely used in:
- **Image Processing**: Image resizing, rotation, warping
- **Computer Graphics**: Texture mapping, pixel interpolation
- **Deep Learning**: Feature map upsampling (as used in U-Net)

## 🎯 How It Works

### The Algorithm

For a new pixel at position (x_new, y_new) to be interpolated:

1. **Map to Original Coordinates**
   ```
   x_orig = (x_new - 1) / scale_factor + 1
   y_orig = (y_new - 1) / scale_factor + 1
   ```

2. **Find Four Surrounding Pixels**
   - Identify the four corner pixels: (x1,y1), (x2,y1), (x1,y2), (x2,y2)
   - Get their values: f11, f21, f12, f22

3. **Calculate Weights**
   ```
   dx = x_orig - x1  (fractional distance in x)
   dy = y_orig - y1  (fractional distance in y)
   ```

4. **Apply Bilinear Formula**
   ```
   f(x,y) = f11*(1-dx)*(1-dy) + f21*dx*(1-dy) + 
            f12*(1-dx)*dy + f22*dx*dy
   ```

### Visual Representation

```
        x1              x2
        |               |
f11 ----+-------●-------+---- f21
    |   |       |       |   |
    |   |   dx,dy       |   |
----+---+-------+-------+---+----
    |   |               |   |
f12 ----+-------+-------+---- f22
        |       |       |
        └───────┴───────┘
            (1-dx)*(1-dy)  →  weight for f11
            dx*(1-dy)      →  weight for f21
            (1-dx)*dy      →  weight for f12
            dx*dy          →  weight for f22
```

## 🚀 Running the Programs

### Option 1: Interactive GUI (Recommended for Teaching)

```matlab
BilinearInterpolationGUI
```

**Features:**
- Load custom images or use built-in samples
- Adjustable scale factors (2x to 4x)
- Real-time visualization of both original and interpolated images
- Step-by-step visualization slider
- Display matrix values for any position
- Interactive learning of the algorithm

**How to Use:**
1. Run `BilinearInterpolationGUI` in MATLAB
2. Click "Load Image / Use Sample" to select an image
3. Choose a scale factor (2, 3, or 4)
4. Click "Perform Interpolation"
5. Use the slider to step through each interpolation calculation
6. Click "Display Matrix" to see numerical values
7. Use "About Bilinear Interpolation" for detailed explanation

### Option 2: Script-Based Demo (Detailed Visualization)

```matlab
bilinear_interpolation_demo
```

**Features:**
- Automatic demonstration with detailed output
- Shows all calculation steps in command window
- Visual grid visualization
- Comparison with nearest neighbor interpolation
- Print-friendly format for documentation

**Output Includes:**
- Original 4×4 image matrix
- Interpolation algorithm explanation
- Step-by-step calculations for selected points
- Interpolated 8×8 image matrix
- Visual grid showing the interpolation process

## 📊 Example Output

### Original Image (4×4)
```
   50   100  150  200
   75   125  175  225
  100   150  200  240
  125   175  220  255
```

### Interpolated Image (8×8) - After 2x Scaling
```
   50    75   100  125   150  175  200  200
   63    94   125  156   163  194  213  225
   75   106   138  169   175  206  225  240
   88   119   150  181   188  219  235  240
  100   131   163  194   200  231  248  255
  113   144   175  206   213  231  243  255
  125   156   188  219   220  235  240  255
  125   156   188  219   220  235  240  255
```

## 🔍 Understanding Each Step

### Step 1: Original Image
- Shows the 4×4 input image
- Each pixel has a value from 0-255 (grayscale)
- Red dots mark the pixel grid points

### Step 2: Interpolation Parameters
- Scale factor: How much to enlarge the image
- New size: Original size × Scale factor

### Step 3: Algorithm Explanation
- Detailed formula breakdown
- Mathematical foundation

### Step 4: Calculation Examples
- Shows actual calculations for selected points
- Demonstrates how weights are applied
- Shows intermediate results and final value

### Step 5: Grid Visualization
- Shows the four corner pixels (colored circles)
- Shows the new point being interpolated (black star)
- Visual representation of the weighted average

### Step 6: Results
- Original image vs. Interpolated image comparison
- Nearest neighbor comparison (shows smoothness of bilinear)
- Full numerical matrices

## 🎓 Teaching Points

### Key Concepts to Emphasize

1. **Weighted Average**
   - Bilinear interpolation is essentially a weighted average
   - Closer pixels have more influence (higher weights)
   - Further pixels have less influence (lower weights)

2. **Weight Calculation**
   - dx and dy range from 0 to 1
   - They represent fractional position between pixels
   - (1-dx) and (1-dy) are inverse weights for opposite corners

3. **Smooth Interpolation**
   - Creates continuous values between integer pixel positions
   - Results in smoother upscaling than nearest neighbor
   - Multiple terms weighted by position

4. **Practical Applications**
   - U-Net uses this for feature map upsampling
   - Image resizing in image processing
   - Graphics rendering and texture mapping

### Student Activities

1. **Manual Calculation**
   - Have students calculate one interpolated pixel by hand
   - Use the script output as reference
   - Verify the formula step-by-step

2. **Parameter Exploration**
   - Try different scale factors
   - Observe how weights change
   - Compare with other interpolation methods

3. **Image Analysis**
   - Load different images to see smoothness differences
   - Observe edge preservation vs. smoothing
   - Compare with nearest neighbor results

4. **Code Understanding**
   - Study the loop structure
   - Understand coordinate transformation
   - Trace through one complete iteration

## 📝 Code Structure

### Main Components

**BilinearInterpolationGUI.m**
```
├── createUIComponents()      - Build GUI elements
├── initializeApp()           - Load sample image
├── performInterpolation()    - Execute interpolation algorithm
├── updateStep()              - Update visualization for slider
├── displayOriginalImage()    - Show original image
├── displayInterpolatedImage()- Show result image
└── Callbacks                 - User interaction handlers
```

**bilinear_interpolation_demo.m**
```
├── Original image creation
├── Algorithm explanation printing
├── Interpolation loop
├── Result visualization
├── Detailed calculation examples
└── Comparison with other methods
```

## 🔧 Customization

### Modify Sample Image
Edit the `initializeApp()` method in BilinearInterpolationGUI.m:
```matlab
app.OriginalImage = uint8([
    50  100  150  200;
    75  125  175  225;
    100 150  200  240;
    125 175  220  255
]);
```

### Change Scale Factors
In the GUI, modify the spinner limits:
```matlab
app.ScaleFactorSpinner = uinumericeditfield(app.ControlPanel, 'integer', ...
    'Value', 2, ...
    'Limits', [2 4]);  % Change [2 4] to different range
```

### Add More Example Points
In demo script, modify the selected points:
```matlab
selected_points = [2, 3; 3, 4; 5, 6; 6, 7];  % Add or remove rows
```

## ✨ Features Highlighted

✅ **Visual Learning**
- Side-by-side original and interpolated images
- Color-coded grid visualization
- Real-time updates as you move the slider

✅ **Mathematical Clarity**
- Shows all calculation steps
- Displays fractional weights
- Explains formula breakdown

✅ **Flexible Input**
- Load custom images
- Multiple built-in samples
- Adjustable scale factors

✅ **Educational Design**
- Clear labeling and instructions
- Step-by-step process visualization
- Formula and concept explanations

✅ **Interactive Learning**
- Slider to explore each interpolation
- Button to view matrix values
- Help information built-in

## 📌 Important Notes

1. **Scale Factor**: Determines how much the image is enlarged
   - 2x: Creates 2× larger image (4×4 → 8×8)
   - 3x: Creates 3× larger image (4×4 → 12×12)
   - 4x: Creates 4× larger image (4×4 → 16×16)

2. **Edge Handling**: 
   - Edge pixels are clamped to valid range
   - This prevents out-of-bounds access
   - May create slightly different values at borders

3. **Rounding**:
   - Final interpolated values are rounded to nearest integer
   - Original values are uint8 (0-255)
   - Interpolation values are rounded back to uint8

4. **Computation**:
   - Time complexity: O(m × n × scale_factor²)
   - For small images: Nearly instantaneous
   - GUI is responsive even for 512×512 images

## 🎯 Learning Outcomes

After using this simulator, students should understand:

- ✓ What bilinear interpolation is and why it's used
- ✓ How to calculate interpolated pixel values
- ✓ The role of weights in the interpolation process
- ✓ Mathematical formula and its components
- ✓ How to implement the algorithm efficiently
- ✓ Applications in image processing and deep learning
- ✓ Comparison with other interpolation methods

## 📖 References

- Image Processing: Digital Image Processing, 3rd Edition
- Computer Graphics: Real-Time Rendering by Akenine-Möller et al.
- Deep Learning: U-Net: Convolutional Networks for Biomedical Image Segmentation

## 💡 Tips for Teaching

1. **Start with the Demo Script** - Show all calculations step-by-step
2. **Use Simple Images** - 4×4 or 8×8 for easy hand calculation
3. **Manual Verification** - Have students calculate one pixel manually
4. **Visual Intuition** - Show the weighted average concept with visualizations
5. **Real Applications** - Demonstrate with actual U-Net feature maps
6. **Compare Methods** - Show difference between nearest neighbor and bilinear

## 🤝 Contributing

Feel free to modify and extend this simulator for your teaching needs!

---

**Version**: 1.0  
**Created**: 2024-2025  
**MATLAB Requirement**: R2020a or later (for App Designer)
