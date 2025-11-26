function illumination = light_random_memory_sprays_retinex(source_image, N, n, kernelSize, guidedFilter, upperBound, rFactor)
%LIGHT_RANDOM_MEMORY_SPRAYS_RETINEX Estimates local illumination using LRSR.
%   ILLUMINATION = LIGHT_RANDOM_MEMORY_SPRAYS_RETINEX(SOURCE_IMAGE, N, n, KERNELSIZE, GUIDEDFILTER, UPPERBOUND, RFACTOR)
%   estimates the local illumination component of the source image.
%
%   Inputs:
%     source_image: The input LDR RGB image (MxNx3 matrix), values e.g., [0, 255].
%     N:            Number of sprays (e.g., 1).
%     n:            Spray size.
%     kernelSize:   Kernel size for filtering (e.g., 25).
%     guidedFilter: Boolean, true to use guided filter, false for box filter.
%     upperBound:   The maximum possible value in the input image (e.g., 255).
%     rFactor:      Factor for calculating the maximum spray radius R.
%
%   Output:
%     illumination: The estimated illumination image (MxNx3 matrix).

    if ~isa(source_image, 'double')
        source_image = double(source_image);
    end

    % 1. Perform core RSR to get reflectance (retinex output)
    retinex_reflectance = random_memory_sprays_retinex(source_image, N, n, rFactor, upperBound);
    
    % Ensure retinex_reflectance is in a reasonable range for division
    % The random_memory_sprays_retinex function outputs in [0, upperBound-1]
    % We need to make sure `inputRetinex` is not too small when dividing.
    input_retinex_safe = retinex_reflectance;
    input_retinex_safe(input_retinex_safe == 0) = 1e-6; % Avoid division by zero

    % 2. Calculate initial illumination estimate: I = Source / Reflectance
    initial_illumination = source_image ./ input_retinex_safe;

    % 3. Apply filtering to the illumination
    if kernelSize > 1
        epsilon_filter = (40)^2; % From C++ code for guided filter

        if guidedFilter
            % Guided filter for illumination
            illumination = guided_filter_color(initial_illumination, source_image, kernelSize, epsilon_filter);
        else
            % Box filter for illumination
            illumination = imboxfilt(initial_illumination, 2*kernelSize+1);
        end
    else
        illumination = initial_illumination;
    end
    
    % Normalize the illumination (as done in C++ `Normalize` function if adjustColors==true)
    % This is for color correction later, but the C++ `Normalize` is separate.
    % Let's keep this function focused on *estimating* illumination.
    % The C++ code's `Normalize` divides each channel by the average of the 3 channels.
    % This is often done to get a "colorless" illuminant.
    % For now, we return the raw estimated illumination.
    % If color correction is desired, it will happen in the main SLRMSR function.

end