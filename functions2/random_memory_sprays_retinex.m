function reflectance = random_memory_sprays_retinex(source_image, N, n, rFactor, upperBound)
%RANDOM_MEMORY_SPRAYS_RETINEX Performs the core RSR reflectance estimation.
%   REFLECTANCE = RANDOM_MEMORY_SPRAYS_RETINEX(SOURCE_IMAGE, N, n, RFACTOR, UPPERBOUND)
%   estimates the reflectance component of the source image using the
%   Random Memory Sprays Retinex algorithm.
%
%   Inputs:
%     source_image: The input LDR RGB image (MxNx3 matrix), values e.g., [0, 255].
%     N:            Number of sprays (e.g., 1 in C++ code for illumination estimation).
%     n:            Spray size (number of pixels in each spray).
%     rFactor:      Factor for calculating the maximum spray radius R.
%                   R = rFactor * sqrt(rows^2 + cols^2).
%     upperBound:   The maximum possible value in the input image (e.g., 255).
%
%   Output:
%     reflectance: The estimated reflectance image (MxNx3 matrix), normalized.

    if ~isa(source_image, 'double')
        source_image = double(source_image);
    end

    [rows, cols, ~] = size(source_image);

    % Normalize input image to [0, 1] range for Retinex calculations
    normalized_source = source_image / upperBound;

    reflectance = zeros(rows, cols, 3, 'double');

    % Calculate maximum spray radius R
    R_max = rFactor * sqrt(rows^2 + cols^2);

    % Pre-allocate for CartesianTree (simulated with a simple max-finding approach for MATLAB)
    % In MATLAB, a direct Cartesian tree is complex. For this context,
    % we'll simulate the "max in spray" by storing spray values and finding max.
    
    rng('shuffle'); % Initialize random number generator

    for r = 1:rows
        for c = 1:cols
            current_pixel = squeeze(normalized_source(r, c, :)); % [R; G; B]

            final_point_sum = zeros(3, 1);

            for i = 1:N % For each spray
                spray_values = zeros(n, 3); % Store n pixels for R, G, B channels

                for k_spray = 1:n % Collect n random pixels for the spray
                    angle = 2 * pi * rand(); % Random angle
                    r_rand = R_max * rand(); % Random radius within R_max

                    new_row = round(r + r_rand * sin(angle));
                    new_col = round(c + r_rand * cos(angle));

                    % Ensure coordinates are within image bounds
                    new_row = max(1, min(rows, new_row));
                    new_col = max(1, min(cols, new_col));
                    
                    spray_values(k_spray, :) = squeeze(normalized_source(new_row, new_col, :))';
                end

                % Find the maximum value for each channel within the current spray
                max_in_spray = max(spray_values, [], 1)'; % [maxR; maxG; maxB]
                
                % Avoid division by zero if max_in_spray is 0 for a channel
                max_in_spray(max_in_spray == 0) = 1e-6; 

                % Accumulate the reflectance contribution for current pixel
                final_point_sum = final_point_sum + (current_pixel ./ max_in_spray);
            end

            % Average the contributions from all sprays
            final_point_avg = final_point_sum / N;

            % Ensure values do not exceed 1 (after normalization)
            final_point_avg(final_point_avg > 1) = 1;

            reflectance(r, c, :) = final_point_avg;
        end
    end
    
    % The C++ code's RandomMemorySpraysRetinexPerformWhiteBalance does a final scaling:
    % destination = destination * scaleFactor - 1;
    % This implies a range adjustment. Let's apply it here too.
    % The -1 seems to shift the range. If reflectance is [0,1], then *255-1 is [-1, 254].
    % For a proper LDR output, we usually want [0, 255].
    % Let's adjust based on the typical output of Retinex: it's often normalized reflectance.
    % The C++ code then scales by `upperBound - 1` in `ApplyIllumination`
    % Let's keep the reflectance as normalized [0,1] for now, as it's an intermediate.
    % The C++ code does `destination = destination * scaleFactor - 1;` where scaleFactor = upperBound
    % So, `reflectance = reflectance * upperBound - 1;`
    % This means the output range could be `[-1, upperBound-1]`.
    % We'll clamp to `[0, upperBound-1]` for practical LDR.
    reflectance = reflectance * upperBound - 1;
    reflectance(reflectance < 0) = 0;
    reflectance(reflectance > (upperBound - 1)) = upperBound - 1;

end