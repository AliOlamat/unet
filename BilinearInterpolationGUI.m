classdef BilinearInterpolationGUI < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                matlab.ui.Figure
        GridLayout              matlab.ui.container.GridLayout

        % Left panel - Original Image and Matrix
        LeftPanel               matlab.ui.container.Panel
        OriginalImageAxes       matlab.ui.control.UIAxes
        OriginalMatrixButton    matlab.ui.control.Button
        OriginalMatrixLabel     matlab.ui.control.Label

        % Right panel - Interpolated Image and Matrix
        RightPanel              matlab.ui.container.Panel
        InterpolatedImageAxes   matlab.ui.control.UIAxes
        InterpolatedMatrixButton matlab.ui.control.Button
        InterpolatedMatrixLabel  matlab.ui.control.Label

        % Control panel
        ControlPanel            matlab.ui.container.Panel
        ScaleFactorLabel        matlab.ui.control.Label
        ScaleFactorSpinner      matlab.ui.control.NumericEditField
        InterpolateButton       matlab.ui.control.Button
        StepSlider              matlab.ui.control.Slider
        StepLabel               matlab.ui.control.Label
        StepValueLabel          matlab.ui.control.Label

        % Display panels for step-by-step process
        ProcessPanel            matlab.ui.container.Panel
        ProcessAxes             matlab.ui.control.UIAxes
        ProcessInfoLabel        matlab.ui.control.Label

        % Data
        OriginalImage
        InterpolatedImage
        ScaleFactor = 2
        CurrentStep = 0
        MaxSteps = 0
    end

    % Callback properties
    properties (Access = private)
        InterpolationData
    end

    methods (Access = public)
        function app = BilinearInterpolationGUI()
            createUIComponents(app);
            createLayout(app);
            initializeApp(app);
        end
    end

    methods (Access = private)
        function createUIComponents(app)
            % Create UIFigure
            app.UIFigure = uifigure('Name', 'Bilinear Interpolation Educational Simulator', ...
                'NumberTitle', 'off', ...
                'Position', [100 100 1400 800], ...
                'CloseRequestFcn', @(src,event)closeApp(app));

            % Create Grid Layout
            app.GridLayout = uigridlayout(app.UIFigure);
            app.GridLayout.RowHeight = {'1x', '200px', '100px'};
            app.GridLayout.ColumnWidth = {'1x', '1x'};
            app.GridLayout.Padding = [10 10 10 10];
            app.GridLayout.RowSpacing = 10;
            app.GridLayout.ColumnSpacing = 10;

            % Left Panel - Original Image
            app.LeftPanel = uipanel(app.GridLayout, ...
                'Title', 'Original Image', ...
                'FontWeight', 'bold', ...
                'FontSize', 12);
            app.LeftPanel.Layout.Row = 1;
            app.LeftPanel.Layout.Column = 1;

            % Create axes for original image
            app.OriginalImageAxes = uiaxes(app.LeftPanel);
            app.OriginalImageAxes.Position = [10 60 app.LeftPanel.Position(3)-20 app.LeftPanel.Position(4)-80];

            % Original Image controls
            app.OriginalMatrixLabel = uilabel(app.LeftPanel, ...
                'Text', 'Original Matrix Values:', ...
                'Position', [10 35 150 20]);

            app.OriginalMatrixButton = uibutton(app.LeftPanel, 'push', ...
                'Text', 'Display Matrix', ...
                'Position', [160 35 100 25], ...
                'ButtonPushedFcn', @(src,event)displayOriginalMatrix(app));

            % Right Panel - Interpolated Image
            app.RightPanel = uipanel(app.GridLayout, ...
                'Title', 'Interpolated Image', ...
                'FontWeight', 'bold', ...
                'FontSize', 12);
            app.RightPanel.Layout.Row = 1;
            app.RightPanel.Layout.Column = 2;

            % Create axes for interpolated image
            app.InterpolatedImageAxes = uiaxes(app.RightPanel);
            app.InterpolatedImageAxes.Position = [10 60 app.RightPanel.Position(3)-20 app.RightPanel.Position(4)-80];

            % Interpolated Image controls
            app.InterpolatedMatrixLabel = uilabel(app.RightPanel, ...
                'Text', 'Interpolated Matrix Values:', ...
                'Position', [10 35 150 20]);

            app.InterpolatedMatrixButton = uibutton(app.RightPanel, 'push', ...
                'Text', 'Display Matrix', ...
                'Position', [160 35 100 25], ...
                'ButtonPushedFcn', @(src,event)displayInterpolatedMatrix(app));

            % Process Visualization Panel
            app.ProcessPanel = uipanel(app.GridLayout, ...
                'Title', 'Step-by-Step Process Visualization', ...
                'FontWeight', 'bold', ...
                'FontSize', 12);
            app.ProcessPanel.Layout.Row = 2;
            app.ProcessPanel.Layout.Column = [1 2];

            app.ProcessAxes = uiaxes(app.ProcessPanel);
            app.ProcessAxes.Position = [10 40 app.ProcessPanel.Position(3)-20 140];

            app.ProcessInfoLabel = uilabel(app.ProcessPanel, ...
                'Text', 'Select an image to begin', ...
                'Position', [10 10 400 25], ...
                'FontSize', 10, ...
                'WordWrap', 'on');

            % Control Panel
            app.ControlPanel = uipanel(app.GridLayout, ...
                'Title', 'Controls', ...
                'FontWeight', 'bold', ...
                'FontSize', 12);
            app.ControlPanel.Layout.Row = 3;
            app.ControlPanel.Layout.Column = [1 2];

            % Scale Factor
            app.ScaleFactorLabel = uilabel(app.ControlPanel, ...
                'Text', 'Scale Factor:', ...
                'Position', [10 60 80 20]);

            app.ScaleFactorSpinner = uinumericeditfield(app.ControlPanel, 'integer', ...
                'Value', 2, ...
                'Limits', [2 4], ...
                'Position', [95 60 60 20]);

            % Interpolate Button
            app.InterpolateButton = uibutton(app.ControlPanel, 'push', ...
                'Text', 'Perform Interpolation', ...
                'Position', [170 60 150 25], ...
                'ButtonPushedFcn', @(src,event)performInterpolation(app));

            % Step Slider
            app.StepLabel = uilabel(app.ControlPanel, ...
                'Text', 'Step:', ...
                'Position', [10 30 30 20]);

            app.StepSlider = uislider(app.ControlPanel, ...
                'Position', [45 35 250 3], ...
                'Limits', [0 100], ...
                'Value', 0, ...
                'MajorTicks', [], ...
                'ValueChangedFcn', @(src,event)updateStep(app));

            app.StepValueLabel = uilabel(app.ControlPanel, ...
                'Text', '0/0', ...
                'Position', [305 30 50 20]);
        end

        function createLayout(app)
            % Add load image button at top
            loadImageBtn = uibutton(app.UIFigure, 'push', ...
                'Text', 'Load Image / Use Sample', ...
                'Position', [20 app.UIFigure.Position(4)-40 150 30], ...
                'ButtonPushedFcn', @(src,event)loadImage(app));

            helpBtn = uibutton(app.UIFigure, 'push', ...
                'Text', 'About Bilinear Interpolation', ...
                'Position', [180 app.UIFigure.Position(4)-40 180 30], ...
                'ButtonPushedFcn', @(src,event)showHelp(app));
        end

        function initializeApp(app)
            % Create a sample image
            app.OriginalImage = uint8([
                50  100  150  200;
                75  125  175  225;
                100 150  200  240;
                125 175  220  255
            ]);

            app.ScaleFactor = 2;
            displayOriginalImage(app);
        end

        function displayOriginalImage(app)
            cla(app.OriginalImageAxes);
            imagesc(app.OriginalImageAxes, app.OriginalImage);
            colormap(app.OriginalImageAxes, 'gray');
            colorbar(app.OriginalImageAxes);
            axis(app.OriginalImageAxes, 'image');
            title(app.OriginalImageAxes, sprintf('Original Image (%d x %d)', ...
                size(app.OriginalImage, 1), size(app.OriginalImage, 2)));

            % Draw grid points
            hold(app.OriginalImageAxes, 'on');
            [m, n] = size(app.OriginalImage);
            plot(app.OriginalImageAxes, 1:n, ones(1,n), 'r.', 'MarkerSize', 8);
            plot(app.OriginalImageAxes, ones(1,m), 1:m, 'r.', 'MarkerSize', 8);
            for i = 1:m
                for j = 1:n
                    plot(app.OriginalImageAxes, j, i, 'r.', 'MarkerSize', 10);
                end
            end
            hold(app.OriginalImageAxes, 'off');
        end

        function displayInterpolatedImage(app)
            if isempty(app.InterpolatedImage)
                return;
            end
            cla(app.InterpolatedImageAxes);
            imagesc(app.InterpolatedImageAxes, app.InterpolatedImage);
            colormap(app.InterpolatedImageAxes, 'gray');
            colorbar(app.InterpolatedImageAxes);
            axis(app.InterpolatedImageAxes, 'image');
            title(app.InterpolatedImageAxes, sprintf('Interpolated Image (%d x %d)', ...
                size(app.InterpolatedImage, 1), size(app.InterpolatedImage, 2)));
        end

        function displayOriginalMatrix(app)
            % Create a new figure for displaying the matrix
            fig = figure('Name', 'Original Image Matrix Values', 'NumberTitle', 'off');

            % Create table
            t = uitable(fig, 'Position', [20 20 fig.Position(3)-40 fig.Position(4)-40]);
            t.Data = app.OriginalImage;
            t.ColumnName = cellstr(num2str((1:size(app.OriginalImage,2))'));
            t.RowName = cellstr(num2str((1:size(app.OriginalImage,1))'));

            % Display values in each cell
            for i = 1:size(app.OriginalImage, 1)
                for j = 1:size(app.OriginalImage, 2)
                    fprintf('Position [%d,%d] = %d\n', i, j, app.OriginalImage(i,j));
                end
            end
        end

        function displayInterpolatedMatrix(app)
            if isempty(app.InterpolatedImage)
                uialert(app.UIFigure, 'Please perform interpolation first', 'No Data');
                return;
            end

            % Create a new figure for displaying the matrix
            fig = figure('Name', 'Interpolated Image Matrix Values', 'NumberTitle', 'off', ...
                'Position', [200 200 600 400]);

            % Create table
            t = uitable(fig, 'Position', [20 20 fig.Position(3)-40 fig.Position(4)-40]);
            t.Data = app.InterpolatedImage;

            % Limit columns displayed
            maxCols = min(10, size(app.InterpolatedImage, 2));
            t.ColumnName = cellstr(num2str((1:maxCols)'));
            t.RowName = cellstr(num2str((1:size(app.InterpolatedImage,1))'));

            fprintf('\nInterpolated Image Matrix (%d x %d):\n', ...
                size(app.InterpolatedImage, 1), size(app.InterpolatedImage, 2));
        end

        function loadImage(app)
            % Create a dialog to choose between sample and load
            selection = uiconfirm(app.UIFigure, ...
                'Would you like to use a larger sample image or load your own?', ...
                'Image Selection', ...
                'Options', {'Sample (4x4)', 'Larger Sample (8x8)', 'Load Image'}, ...
                'DefaultOption', 1);

            switch selection
                case 'Sample (4x4)'
                    app.OriginalImage = uint8([
                        50  100  150  200;
                        75  125  175  225;
                        100 150  200  240;
                        125 175  220  255
                    ]);
                case 'Larger Sample (8x8)'
                    % Create a 8x8 gradient image
                    [x, y] = meshgrid(1:8, 1:8);
                    app.OriginalImage = uint8(50 + (x-1)*25 + (y-1)*25);
                case 'Load Image'
                    [file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Image Files'});
                    if isequal(file, 0)
                        return;
                    end
                    img = imread(fullfile(path, file));
                    if size(img, 3) == 3
                        app.OriginalImage = rgb2gray(img);
                    else
                        app.OriginalImage = img;
                    end
                    % Resize to smaller size for easier visualization
                    if max(size(app.OriginalImage)) > 32
                        app.OriginalImage = imresize(app.OriginalImage, [32 32]);
                    end
            end

            app.InterpolatedImage = [];
            cla(app.InterpolatedImageAxes);
            app.StepSlider.Value = 0;
            app.MaxSteps = 0;
            displayOriginalImage(app);
            app.ProcessInfoLabel.Text = 'Image loaded. Ready to perform interpolation.';
        end

        function performInterpolation(app)
            app.ScaleFactor = app.ScaleFactorSpinner.Value;

            % Perform bilinear interpolation
            [m, n] = size(app.OriginalImage);
            newM = m * app.ScaleFactor;
            newN = n * app.ScaleFactor;

            app.InterpolatedImage = zeros(newM, newN, 'uint8');
            app.InterpolationData = [];

            % For each point in the new image
            for i = 1:newM
                for j = 1:newN
                    % Map new coordinates to original image coordinates
                    yOrig = (i - 1) / app.ScaleFactor + 1;
                    xOrig = (j - 1) / app.ScaleFactor + 1;

                    % Find the four surrounding pixels
                    y1 = floor(yOrig);
                    y2 = ceil(yOrig);
                    x1 = floor(xOrig);
                    x2 = ceil(xOrig);

                    % Clamp to image bounds
                    y1 = max(1, min(y1, m));
                    y2 = max(1, min(y2, m));
                    x1 = max(1, min(x1, n));
                    x2 = max(1, min(x2, n));

                    % Get the four surrounding pixel values
                    f11 = double(app.OriginalImage(y1, x1));
                    f21 = double(app.OriginalImage(y1, x2));
                    f12 = double(app.OriginalImage(y2, x1));
                    f22 = double(app.OriginalImage(y2, x2));

                    % Calculate weights
                    dx = xOrig - x1;
                    dy = yOrig - y1;

                    % Prevent division by zero
                    if x1 == x2
                        dx = 0;
                    end
                    if y1 == y2
                        dy = 0;
                    end

                    % Bilinear interpolation formula
                    f_interp = f11*(1-dx)*(1-dy) + f21*dx*(1-dy) + ...
                               f12*(1-dx)*dy + f22*dx*dy;

                    app.InterpolatedImage(i, j) = uint8(round(f_interp));

                    % Store data for visualization
                    if mod(i, app.ScaleFactor) == 1 && mod(j, app.ScaleFactor) == 1
                        app.InterpolationData = [app.InterpolationData; ...
                            i, j, yOrig, xOrig, y1, x1, y2, x2, ...
                            f11, f21, f12, f22, dx, dy, f_interp];
                    end
                end
            end

            displayInterpolatedImage(app);

            % Update step slider
            app.MaxSteps = length(app.InterpolationData);
            app.StepSlider.Limits = [0 app.MaxSteps];
            app.StepSlider.Value = 0;

            app.ProcessInfoLabel.Text = sprintf('Interpolation complete! %d new pixels calculated. Use slider to see details.', ...
                newM * newN);
        end

        function updateStep(app)
            if app.MaxSteps == 0
                return;
            end

            stepNum = round(app.StepSlider.Value);
            app.StepValueLabel.Text = sprintf('%d/%d', stepNum, app.MaxSteps);

            cla(app.ProcessAxes);

            if stepNum == 0
                title(app.ProcessAxes, 'Select a step to view details');
                return;
            end

            data = app.InterpolationData(stepNum, :);
            i = data(1);
            j = data(2);
            yOrig = data(3);
            xOrig = data(4);
            y1 = data(5);
            x1 = data(6);
            y2 = data(7);
            x2 = data(8);
            f11 = data(9);
            f21 = data(10);
            f12 = data(11);
            f22 = data(12);
            dx = data(13);
            dy = data(14);
            f_interp = data(15);

            % Visualize the interpolation process
            hold(app.ProcessAxes, 'on');

            % Draw the original image grid around this point
            axis(app.ProcessAxes, [x1-1 x2+1 y1-1 y2+1]);
            set(app.ProcessAxes, 'YDir', 'reverse');

            % Draw grid
            plot(app.ProcessAxes, [x1-0.5 x2+0.5], [y1-0.5 y1-0.5], 'k--', 'LineWidth', 1);
            plot(app.ProcessAxes, [x1-0.5 x2+0.5], [y2+0.5 y2+0.5], 'k--', 'LineWidth', 1);
            plot(app.ProcessAxes, [x1-0.5 x1-0.5], [y1-0.5 y2+0.5], 'k--', 'LineWidth', 1);
            plot(app.ProcessAxes, [x2+0.5 x2+0.5], [y1-0.5 y2+0.5], 'k--', 'LineWidth', 1);

            % Plot the four corner pixels
            plot(app.ProcessAxes, x1, y1, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
            plot(app.ProcessAxes, x2, y1, 'go', 'MarkerSize', 12, 'MarkerFaceColor', 'g');
            plot(app.ProcessAxes, x1, y2, 'bo', 'MarkerSize', 12, 'MarkerFaceColor', 'b');
            plot(app.ProcessAxes, x2, y2, 'mo', 'MarkerSize', 12, 'MarkerFaceColor', 'm');

            % Plot the interpolation point
            plot(app.ProcessAxes, xOrig, yOrig, 'k*', 'MarkerSize', 15);

            hold(app.ProcessAxes, 'off');

            % Create info text
            infoText = sprintf(['Step %d: Interpolating New Pixel at (%.1f, %.1f)\n\n' ...
                'Corner Pixels:\n' ...
                'f11(%.0f,%.0f) = %d (Red)\n' ...
                'f21(%.0f,%.0f) = %d (Green)\n' ...
                'f12(%.0f,%.0f) = %d (Blue)\n' ...
                'f22(%.0f,%.0f) = %d (Magenta)\n\n' ...
                'Weights: dx=%.3f, dy=%.3f\n\n' ...
                'Formula: f = f11(1-dx)(1-dy) + f21·dx(1-dy) + f12(1-dx)·dy + f22·dx·dy\n' ...
                'Result: %.1f ≈ %d'], ...
                stepNum, xOrig, yOrig, ...
                x1, y1, f11, ...
                x2, y1, f21, ...
                x1, y2, f12, ...
                x2, y2, f22, ...
                dx, dy, ...
                f_interp, uint8(round(f_interp)));

            app.ProcessInfoLabel.Text = infoText;
            title(app.ProcessAxes, 'Bilinear Interpolation Visualization (★ = New Point, Colored Circles = Corner Pixels)');
            xlabel(app.ProcessAxes, 'X (Column)');
            ylabel(app.ProcessAxes, 'Y (Row)');
        end

        function showHelp(app)
            helpText = ['Bilinear Interpolation Educational Simulator' newline newline ...
                'What is Bilinear Interpolation?' newline ...
                '================================' newline ...
                'Bilinear interpolation is a method to estimate the value of a function at an intermediate point.' newline ...
                'It uses the values of four nearest pixels to calculate the new pixel value.' newline newline ...
                'How it works:' newline ...
                '1. For each new pixel location, find the four surrounding original pixels' newline ...
                '2. Calculate the distance (weights) from the new point to each corner' newline ...
                '3. Use the formula: f(x,y) = f11(1-dx)(1-dy) + f21·dx(1-dy) + f12(1-dx)·dy + f22·dx·dy' newline ...
                '4. The result is a smooth interpolated value' newline newline ...
                'Formula Components:' newline ...
                '- f11, f21, f12, f22: Values at the four corner pixels' newline ...
                '- dx, dy: Fractional distances (0 to 1) from the interpolation point to corners' newline ...
                '- (1-dx), (1-dy): Inverse weights for opposite corners' newline newline ...
                'Use the slider to see step-by-step how each new pixel is calculated!'];

            msgbox(helpText, 'About Bilinear Interpolation', 'help');
        end

        function closeApp(app)
            delete(app.UIFigure);
        end
    end
end

%% Main function to run the app
function BilinearInterpolationGUI
    app = BilinearInterpolationGUI();
end
