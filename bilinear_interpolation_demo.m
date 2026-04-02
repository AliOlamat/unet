%% Bilinear Interpolation - Educational Step-by-Step Demonstration
% This script demonstrates bilinear interpolation with detailed visualizations
% Perfect for teaching and understanding the algorithm

clear all; close all; clc;

%% STEP 1: Create or Load Original Image
fprintf('========== BILINEAR INTERPOLATION DEMONSTRATION ==========\n\n');

% Create a sample 4x4 image with clear gradient values
original_image = uint8([
    50   100  150  200;
    75   125  175  225;
    100  150  200  240;
    125  175  220  255
]);

fprintf('STEP 1: Original Image (4x4)\n');
fprintf('==============================\n');
disp(original_image);
fprintf('\n');

%% STEP 2: Display Original Image
scale_factor = 2;  % Enlarge by 2x (4x4 becomes 8x8)
fprintf(['STEP 2: Interpolation Parameters\n' ...
    '================================\n' ...
    'Scale Factor: %d (Image size will be %dx%d -> %dx%d)\n\n'], ...
    scale_factor, 4, 4, 4*scale_factor, 4*scale_factor);

% Create figure for visualization
fig = figure('Position', [100 100 1500 900]);

% Display original image
subplot(2, 3, 1);
imagesc(original_image);
colormap('gray');
colorbar;
title('Original Image (4×4)', 'FontSize', 12, 'FontWeight', 'bold');
axis image;
grid on;
hold on;
% Mark grid points
for i = 1:4
    for j = 1:4
        plot(j, i, 'r.', 'MarkerSize', 10);
        text(j+0.1, i+0.1, num2str(original_image(i,j)), 'Color', 'white', 'FontSize', 8);
    end
end
hold off;

%% STEP 3: Explain the Algorithm
fprintf(['STEP 3: Bilinear Interpolation Algorithm\n' ...
    '==========================================\n' ...
    'For each new pixel at position (x_new, y_new):\n\n' ...
    '1. Map to original coordinates:\n' ...
    '   x_orig = (x_new - 1) / scale_factor + 1\n' ...
    '   y_orig = (y_new - 1) / scale_factor + 1\n\n' ...
    '2. Find four surrounding pixels:\n' ...
    '   (x1,y1), (x2,y1), (x1,y2), (x2,y2)\n\n' ...
    '3. Get pixel values:\n' ...
    '   f11 = I(x1,y1), f21 = I(x2,y1)\n' ...
    '   f12 = I(x1,y2), f22 = I(x2,y2)\n\n' ...
    '4. Calculate weights (fractional parts):\n' ...
    '   dx = x_orig - x1\n' ...
    '   dy = y_orig - y1\n\n' ...
    '5. Apply bilinear formula:\n' ...
    '   f(x,y) = f11*(1-dx)*(1-dy) + f21*dx*(1-dy) +\n' ...
    '            f12*(1-dx)*dy + f22*dx*dy\n\n']);

%% STEP 4: Perform Interpolation
[m, n] = size(original_image);
new_m = m * scale_factor;
new_n = n * scale_factor;

interpolated_image = zeros(new_m, new_n, 'uint8');
interpolation_details = {};
detail_idx = 1;

fprintf(['STEP 4: Performing Interpolation\n' ...
    '==================================\n' ...
    'Calculating %d new pixels...\n\n'], new_m * new_n);

% Store details for selected points
selected_points = [2, 3; 3, 4; 5, 6; 6, 7];  % Some example new pixel positions

for i = 1:new_m
    for j = 1:new_n
        % Map new coordinates to original coordinates
        y_orig = (i - 1) / scale_factor + 1;
        x_orig = (j - 1) / scale_factor + 1;

        % Find the four surrounding pixels
        y1 = floor(y_orig);
        y2 = ceil(y_orig);
        x1 = floor(x_orig);
        x2 = ceil(x_orig);

        % Clamp to image bounds
        y1 = max(1, min(y1, m));
        y2 = max(1, min(y2, m));
        x1 = max(1, min(x1, n));
        x2 = max(1, min(x2, n));

        % Get the four surrounding pixel values
        f11 = double(original_image(y1, x1));
        f21 = double(original_image(y1, x2));
        f12 = double(original_image(y2, x1));
        f22 = double(original_image(y2, x2));

        % Calculate weights
        dx = x_orig - x1;
        dy = y_orig - y1;

        % Handle edge cases
        if x1 == x2, dx = 0; end
        if y1 == y2, dy = 0; end

        % Bilinear interpolation formula
        f_interp = f11*(1-dx)*(1-dy) + f21*dx*(1-dy) + ...
                   f12*(1-dx)*dy + f22*dx*dy;

        interpolated_image(i, j) = uint8(round(f_interp));

        % Store details for selected points
        for k = 1:size(selected_points, 1)
            if i == selected_points(k, 1) && j == selected_points(k, 2)
                interpolation_details{detail_idx} = struct(...
                    'new_i', i, 'new_j', j, ...
                    'y_orig', y_orig, 'x_orig', x_orig, ...
                    'y1', y1, 'x1', x1, 'y2', y2, 'x2', x2, ...
                    'f11', f11, 'f21', f21, 'f12', f12, 'f22', f22, ...
                    'dx', dx, 'dy', dy, 'f_interp', f_interp);
                detail_idx = detail_idx + 1;
            end
        end
    end
end

%% STEP 5: Display Interpolated Image
subplot(2, 3, 4);
imagesc(interpolated_image);
colormap('gray');
colorbar;
title(sprintf('Interpolated Image (%d×%d)', new_m, new_n), ...
    'FontSize', 12, 'FontWeight', 'bold');
axis image;

%% STEP 6: Show Detailed Examples
fprintf(['STEP 5: Example Calculations (Selected Points)\n' ...
    '==============================================\n\n']);

for idx = 1:min(2, length(interpolation_details))
    details = interpolation_details{idx};

    fprintf(['Example %d: New Pixel at Position [%d, %d]\n' ...
        '--------------------------------------------\n'], idx, details.new_i, details.new_j);

    fprintf('a) Map to original coordinates:\n');
    fprintf('   x_orig = (%d - 1) / %d + 1 = %.3f\n', ...
        details.new_j, scale_factor, details.x_orig);
    fprintf('   y_orig = (%d - 1) / %d + 1 = %.3f\n\n', ...
        details.new_i, scale_factor, details.y_orig);

    fprintf('b) Surrounding pixels and values:\n');
    fprintf('   Corner (%.0f,%.0f): f11 = %d\n', details.x1, details.y1, uint8(details.f11));
    fprintf('   Corner (%.0f,%.0f): f21 = %d\n', details.x2, details.y1, uint8(details.f21));
    fprintf('   Corner (%.0f,%.0f): f12 = %d\n', details.x1, details.y2, uint8(details.f12));
    fprintf('   Corner (%.0f,%.0f): f22 = %d\n\n', details.x2, details.y2, uint8(details.f22));

    fprintf('c) Calculate weights:\n');
    fprintf('   dx = %.3f - %.0f = %.3f\n', details.x_orig, details.x1, details.dx);
    fprintf('   dy = %.3f - %.0f = %.3f\n\n', details.y_orig, details.y1, details.dy);

    % Calculate each term
    term1 = details.f11 * (1 - details.dx) * (1 - details.dy);
    term2 = details.f21 * details.dx * (1 - details.dy);
    term3 = details.f12 * (1 - details.dx) * details.dy;
    term4 = details.f22 * details.dx * details.dy;

    fprintf('d) Apply bilinear formula:\n');
    fprintf('   f(x,y) = f11*(1-dx)*(1-dy) + f21*dx*(1-dy) + f12*(1-dx)*dy + f22*dx*dy\n\n');

    fprintf('   Term 1: %d × (%.3f) × (%.3f) = %.3f\n', ...
        uint8(details.f11), 1-details.dx, 1-details.dy, term1);
    fprintf('   Term 2: %d × (%.3f) × (%.3f) = %.3f\n', ...
        uint8(details.f21), details.dx, 1-details.dy, term2);
    fprintf('   Term 3: %d × (%.3f) × (%.3f) = %.3f\n', ...
        uint8(details.f12), 1-details.dx, details.dy, term3);
    fprintf('   Term 4: %d × (%.3f) × (%.3f) = %.3f\n\n', ...
        uint8(details.f22), details.dx, details.dy, term4);

    result = term1 + term2 + term3 + term4;
    fprintf('e) Final Result:\n');
    fprintf('   Sum = %.3f ≈ %d (rounded)\n', result, uint8(round(result)));
    fprintf('   Interpolated Image[%d, %d] = %d\n\n', ...
        details.new_i, details.new_j, interpolated_image(details.new_i, details.new_j));
end

%% STEP 7: Visualize interpolation process
subplot(2, 3, 2);
if ~isempty(interpolation_details)
    details = interpolation_details{1};

    hold on;
    % Draw the grid cell
    x = [details.x1, details.x2, details.x2, details.x1, details.x1];
    y = [details.y1, details.y1, details.y2, details.y2, details.y1];
    plot(x, y, 'k-', 'LineWidth', 2);

    % Plot corner pixels
    plot(details.x1, details.y1, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
    plot(details.x2, details.y1, 'go', 'MarkerSize', 12, 'MarkerFaceColor', 'g');
    plot(details.x1, details.y2, 'bo', 'MarkerSize', 12, 'MarkerFaceColor', 'b');
    plot(details.x2, details.y2, 'mo', 'MarkerSize', 12, 'MarkerFaceColor', 'm');

    % Plot the new point
    plot(details.x_orig, details.y_orig, 'k*', 'MarkerSize', 20);

    % Add labels
    text(details.x1-0.15, details.y1-0.15, num2str(uint8(details.f11)), ...
        'Color', 'red', 'FontSize', 10, 'FontWeight', 'bold');
    text(details.x2+0.05, details.y1-0.15, num2str(uint8(details.f21)), ...
        'Color', 'green', 'FontSize', 10, 'FontWeight', 'bold');
    text(details.x1-0.15, details.y2+0.05, num2str(uint8(details.f12)), ...
        'Color', 'blue', 'FontSize', 10, 'FontWeight', 'bold');
    text(details.x2+0.05, details.y2+0.05, num2str(uint8(details.f22)), ...
        'Color', 'magenta', 'FontSize', 10, 'FontWeight', 'bold');

    hold off;
    title('Interpolation Grid (Example 1)', 'FontSize', 12, 'FontWeight', 'bold');
    axis([details.x1-0.5, details.x2+0.5, details.y1-0.5, details.y2+0.5]);
    set(gca, 'YDir', 'reverse');
    grid on;
    xlabel('X (Column)');
    ylabel('Y (Row)');
end

%% STEP 8: Show comparison
subplot(2, 3, 3);
diff_image = imresize(original_image, [new_m, new_n], 'nearest');
subplot(2, 3, 5);
imagesc(diff_image);
colormap('gray');
colorbar;
title(sprintf('Nearest Neighbor (for comparison)'), 'FontSize', 12, 'FontWeight', 'bold');
axis image;

%% STEP 9: Show the interpolated image matrix (partial)
subplot(2, 3, 6);
axis off;

matrix_text = sprintf(['Interpolated Matrix (8×8):\n\n']);
for i = 1:min(8, new_m)
    for j = 1:min(8, new_n)
        matrix_text = [matrix_text, sprintf('%3d ', interpolated_image(i,j))];
    end
    matrix_text = [matrix_text, sprintf('\n')];
end

text(0.1, 0.5, matrix_text, 'FontName', 'Monospaced', 'FontSize', 10, ...
    'VerticalAlignment', 'middle', 'Interpreter', 'none');
title('Interpolated Values Matrix', 'FontSize', 12, 'FontWeight', 'bold');

%% STEP 10: Display full matrices in command window
fprintf(['\nSTEP 6: Interpolated Image Matrix (8×8)\n' ...
    '========================================\n']);
disp(interpolated_image);

fprintf(['\nSTEP 7: Key Insights\n' ...
    '====================\n' ...
    '1. Bilinear interpolation uses 4 neighboring pixels\n' ...
    '2. The weights (dx, dy) determine each pixel contribution\n' ...
    '3. Pixels on edges have less weight (0 < weight < 1)\n' ...
    '4. The result is a smooth, continuous transition\n' ...
    '5. More natural looking than nearest neighbor interpolation\n\n']);

fprintf('✓ Bilinear Interpolation Demonstration Complete!\n');
fprintf('See the figure for visualizations.\n');

%% Optional: Save the interpolated image
fprintf(['\nResult Summary:\n' ...
    '- Original image size: %d × %d\n' ...
    '- Interpolated image size: %d × %d\n' ...
    '- Scale factor: %d\n' ...
    '- Total new pixels: %d\n'], ...
    m, n, new_m, new_n, scale_factor, new_m * new_n);
