%% QUICK START - Bilinear Interpolation Example
% This is the fastest way to see bilinear interpolation in action!

clear; close all; clc;

fprintf('╔════════════════════════════════════════════════════════╗\n');
fprintf('║   Bilinear Interpolation - Quick Start Example         ║\n');
fprintf('╚════════════════════════════════════════════════════════╝\n\n');

%% Create a simple 3x3 image for visualization
fprintf('📷 Creating a simple 3×3 sample image...\n\n');

image_original = uint8([
    0    128  255;
    64   128  192;
    128  192  255
]);

fprintf('Original Image (3×3):\n');
disp(image_original);

%% Perform bilinear interpolation
scale_factor = 2;  % 3x3 becomes 6x6

fprintf(sprintf('🔄 Interpolating with scale factor %d (3×3 → 6×6)...\n\n', scale_factor));

[m, n] = size(image_original);
new_m = m * scale_factor;
new_n = n * scale_factor;

result = zeros(new_m, new_n, 'uint8');

% Perform interpolation
for i = 1:new_m
    for j = 1:new_n
        % Map new coordinates to original image
        y_orig = (i - 1) / scale_factor + 1;
        x_orig = (j - 1) / scale_factor + 1;

        % Find surrounding pixels
        y1 = floor(y_orig);
        y2 = ceil(y_orig);
        x1 = floor(x_orig);
        x2 = ceil(x_orig);

        % Clamp to bounds
        y1 = max(1, min(y1, m));
        y2 = max(1, min(y2, m));
        x1 = max(1, min(x1, n));
        x2 = max(1, min(x2, n));

        % Get pixel values
        f11 = double(image_original(y1, x1));
        f21 = double(image_original(y1, x2));
        f12 = double(image_original(y2, x1));
        f22 = double(image_original(y2, x2));

        % Calculate weights
        dx = x_orig - x1;
        dy = y_orig - y1;

        % Bilinear interpolation formula
        f = f11*(1-dx)*(1-dy) + f21*dx*(1-dy) + f12*(1-dx)*dy + f22*dx*dy;

        result(i, j) = uint8(round(f));
    end
end

fprintf('✅ Interpolation complete!\n\n');

fprintf('Interpolated Image (6×6):\n');
disp(result);

%% Show detailed calculation for one point
fprintf('\n═══════════════════════════════════════════════════════\n');
fprintf('📊 DETAILED CALCULATION EXAMPLE\n');
fprintf('═══════════════════════════════════════════════════════\n\n');

% Example: calculate new pixel at position (2, 3) = row 2, col 3
new_i = 2;
new_j = 3;

y_orig = (new_i - 1) / scale_factor + 1;
x_orig = (new_j - 1) / scale_factor + 1;

y1 = floor(y_orig);
y2 = ceil(y_orig);
x1 = floor(x_orig);
x2 = ceil(x_orig);

y1 = max(1, min(y1, m));
y2 = max(1, min(y2, m));
x1 = max(1, min(x1, n));
x2 = max(1, min(x2, n));

f11 = double(image_original(y1, x1));
f21 = double(image_original(y1, x2));
f12 = double(image_original(y2, x1));
f22 = double(image_original(y2, x2));

dx = x_orig - x1;
dy = y_orig - y1;

fprintf('Interpolating NEW PIXEL at position [%d, %d]:\n\n', new_i, new_j);

fprintf('Step 1: Convert to original coordinates\n');
fprintf('   x_orig = (%d - 1) / %d + 1 = %.3f\n', new_j, scale_factor, x_orig);
fprintf('   y_orig = (%d - 1) / %d + 1 = %.3f\n\n', new_i, scale_factor, y_orig);

fprintf('Step 2: Find four surrounding pixels\n');
fprintf('   (%.0f, %.0f)  →  f11 = %d\n', x1, y1, uint8(f11));
fprintf('   (%.0f, %.0f)  →  f21 = %d\n', x2, y1, uint8(f21));
fprintf('   (%.0f, %.0f)  →  f12 = %d\n', x1, y2, uint8(f12));
fprintf('   (%.0f, %.0f)  →  f22 = %d\n\n', x2, y2, uint8(f22));

fprintf('Step 3: Calculate fractional distances\n');
fprintf('   dx = %.3f - %.0f = %.3f\n', x_orig, x1, dx);
fprintf('   dy = %.3f - %.0f = %.3f\n\n', y_orig, y1, dy);

fprintf('Step 4: Calculate weighted contributions\n');

w11 = (1-dx) * (1-dy);
w21 = dx * (1-dy);
w12 = (1-dx) * dy;
w22 = dx * dy;

term1 = f11 * w11;
term2 = f21 * w21;
term3 = f12 * w12;
term4 = f22 * w22;

fprintf('   Corner 1: %d × %.3f × %.3f = %.2f\n', uint8(f11), 1-dx, 1-dy, term1);
fprintf('   Corner 2: %d × %.3f × %.3f = %.2f\n', uint8(f21), dx, 1-dy, term2);
fprintf('   Corner 3: %d × %.3f × %.3f = %.2f\n', uint8(f12), 1-dx, dy, term3);
fprintf('   Corner 4: %d × %.3f × %.3f = %.2f\n\n', uint8(f22), dx, dy, term4);

final = term1 + term2 + term3 + term4;

fprintf('Step 5: Sum all contributions\n');
fprintf('   %.2f + %.2f + %.2f + %.2f = %.2f\n\n', term1, term2, term3, term4, final);

fprintf('Step 6: Round to integer\n');
fprintf('   %.2f ≈ %d\n\n', final, uint8(round(final)));

fprintf('✓ Result stored in interpolated image[%d, %d] = %d\n\n', ...
    new_i, new_j, result(new_i, new_j));

%% Visualization
fprintf('📈 Creating visualization...\n\n');

figure('Position', [100 100 1200 500], 'Name', 'Bilinear Interpolation Comparison');

% Original image
subplot(1, 3, 1);
imagesc(image_original);
colormap('gray');
colorbar;
title(sprintf('Original (%d×%d)', m, n), 'FontSize', 12, 'FontWeight', 'bold');
axis image;
hold on;
for i = 1:m
    for j = 1:n
        plot(j, i, 'r.', 'MarkerSize', 10);
        text(j+0.05, i+0.05, num2str(image_original(i,j)), 'Color', 'cyan', 'FontSize', 8);
    end
end
hold off;

% Interpolated image
subplot(1, 3, 2);
imagesc(result);
colormap('gray');
colorbar;
title(sprintf('Bilinear (%d×%d)', new_m, new_n), 'FontSize', 12, 'FontWeight', 'bold');
axis image;

% Nearest neighbor comparison
nearest = imresize(image_original, [new_m, new_n], 'nearest');
subplot(1, 3, 3);
imagesc(nearest);
colormap('gray');
colorbar;
title(sprintf('Nearest Neighbor (%d×%d)', new_m, new_n), 'FontSize', 12, 'FontWeight', 'bold');
axis image;

fprintf('═══════════════════════════════════════════════════════\n\n');
fprintf('✨ Quick example complete! Notice the smooth interpolation\n');
fprintf('   compared to nearest neighbor.\n\n');
fprintf('📚 For more details, run: bilinear_interpolation_demo\n');
fprintf('🖥️  For interactive GUI, run: BilinearInterpolationGUI\n\n');
