% First use colorThresholder to HSV values for this experiment
% Then run this simulation
% Mark 2 positions first at centre and second at 5cm mark on right side of
% the video to let the code know what 5cm mark is in the video for scaling
% Then the code will do image processing to get experimental data and plot
% its graph

% Automated Radial Diffusion Tracker
clear; clc; close all;

%% 1. USER INPUTS
% change file name according to video file name
videoFileName = 'Exp2.mp4'; 

% Final HSV threshold values from Color Thresholder:
h_min = 0.80; h_max = 0.98;
s_min = 0.30; s_max = 1.00;
v_min = 0.48; v_max = 1.00;

timeStep = 2; % Analyze a frame every 2 seconds

%% 2. VIDEO SETUP & CALIBRATION
v = VideoReader(videoFileName);
firstFrame = readFrame(v);

% Calibration UI
figure('Name', 'Spatial Calibration');
imshow(firstFrame);
title('1. Click the EXACT CENTER. 2. Click the 5cm mark on the RIGHT.');
disp('Waiting for user calibration clicks on the image...');

[x_cal, y_cal] = ginput(2);
pixel_dist = sqrt((x_cal(2) - x_cal(1))^2 + (y_cal(2) - y_cal(1))^2);
cm_per_pixel = 5.0 / pixel_dist; 
close;

max_dish_radius_cm = 8.5; % Sets a fence to ignore the glass edges and table
max_dish_radius_pixels = max_dish_radius_cm / cm_per_pixel;
[Xgrid, Ygrid] = meshgrid(1:size(firstFrame,2), 1:size(firstFrame,1));
dishBoundaryMask = sqrt((Xgrid - x_cal(1)).^2 + (Ygrid - y_cal(1)).^2) <= max_dish_radius_pixels;

disp(['Calibration set: 1 pixel = ', num2str(cm_per_pixel), ' cm']);

%% 3. FRAME-BY-FRAME PROCESSING
v.CurrentTime = 0; % Reset video to start
time_raw = [];
radius_raw = [];

disp('Processing video. Please wait...');

while hasFrame(v)
    currentTime = v.CurrentTime;
    frame = readFrame(v);
    
    % Convert to HSV
    hsv_frame = rgb2hsv(frame);
    
    % Create Mask: 1 for Pink, 0 for Everything Else
    pinkMask = (hsv_frame(:,:,1) >= h_min & hsv_frame(:,:,1) <= h_max) & ...
               (hsv_frame(:,:,2) >= s_min & hsv_frame(:,:,2) <= s_max) & ...
               (hsv_frame(:,:,3) >= v_min & hsv_frame(:,:,3) <= v_max);
    clearMask = ~pinkMask & dishBoundaryMask;
    
    % Clean up noise: Keep only the single largest white blob (the clear center)
    clearMask = bwareafilt(clearMask, 1); 
    
    % Calculate Equivalent Radius
    blobStats = regionprops(clearMask, 'Area');
    if ~isempty(blobStats)
        pixelArea = blobStats(1).Area;
        pixelRadius = sqrt(pixelArea / pi);
        cmRadius = pixelRadius * cm_per_pixel;
        
        time_raw = [time_raw, currentTime];
        radius_raw = [radius_raw, cmRadius];
    end
    
    % Skip ahead by timeStep, but stop if we hit the end of the video safely
    nextTime = currentTime + timeStep;
    if nextTime <= v.Duration
        v.CurrentTime = nextTime;
    else
        break; % End of video reached safely
    end
end

%% 4. FILTER DATA FOR r >= 2 cm
% Find the index where the radius first hits or exceeds 2 cm
startIndex = find(radius_raw >= 2, 1, 'first');

if isempty(startIndex)
    disp('Error: Radius never reached 2.0 cm in the video.');
else
    % Filter the arrays
    final_time = time_raw(startIndex:end);
    final_radius = radius_raw(startIndex:end);
    
    % Zero the time at r = 2cm
    final_time = final_time - final_time(1);
    
    % Generate Output Table
    ResultsTable = table(final_time', final_radius', 'VariableNames', {'Time_sec', 'Radius_cm'});
    disp('Processing Complete. First 10 Data Points:');
    disp(head(ResultsTable, 10));

    final_radius = smoothdata(final_radius, 'movmedian', 15);
    
    % Plot the result
    figure('Name', 'Automated Tracking Results');
    plot(final_time, final_radius, 'b-', 'LineWidth', 2);
    xlabel('Time after reaching 2cm (s)');
    ylabel('Equivalent Radius (cm)');
    title('Automated Boundary Tracking');
    grid on;
end