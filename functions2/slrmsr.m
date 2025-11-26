function ldr_output_image = slrmsr(input_image, N, n, kernelSize, finalFilterSize, guidedFilter, adjustBrightness, adjustColors, adjustmentExponent, upperBound)
%SLRMSR Applies the Smart Light Random Memory Sprays Retinex operator.
%   LDR_OUTPUT_IMAGE = SLRMSR(INPUT_IMAGE, N, n, KERNELSIZE, FINALFILTERSIZE, GUIDEDFILTER, ADJUSTBRIGHTNESS, ADJUSTCOLORS, ADJUSTMENTEXPONENT, UPPERBOUND)
%   applies the full SLRMSR algorithm to an LDR input image.
%
%   Inputs:
%     input_image:      The input LDR RGB image (MxNx3 matrix), values e.g., [0, 255].
%     N:                Number of sprays (e.g., 1 for illumination estimation).
%     n:                Spray size.
%     kernelSize:       Kernel size for initial illumination filtering (e.g., 25).
%     finalFilterSize:  Kernel size for final brightness adjustment filtering (e.g., 5).
%     guidedFilter:     Boolean, true to use guided filter, false for box filter.
%     adjustBrightness: Boolean, true to apply brightness adjustment.
%     adjustColors:     Boolean, true to apply color correction (normalization).
%     adjustmentExponent: Exponent for gray map in brightness adjustment (e.g., 1.0).
%     upperBound:       The maximum possible value in the input image (e.g., 255).
%
%   Output:
%     ldr_output_image: The tone-mapped LDR RGB image (MxNx3 matrix).

    if ~isa(input_image, 'double')
        input_image = double(input_image);
    end

    % Default rFactor for RSR (from C++ code, used in LRSR)
    rFactor = 1.0; 

    % 1. Estimate local illumination using LRSR
    illumination = light_random_memory_sprays_retinex(input_image, N, n, kernelSize, guidedFilter, upperBound, rFactor);

    ldr_output_image = input_image; % Initialize output with input image

    if adjustBrightness
        % Apply illumination to get initial reflectance-like image (lrsr in C++ code)
        % This is `lrsr = source / illumination` in C++
        % The C++ code also has `if (check[i]>=upperBound){ check[i]=upperBound-1; }`
        % Let's divide and clamp.
        illumination_safe = illumination;
        illumination_safe(illumination_safe == 0) = 1e-6; % Avoid division by zero
        lrsr_intermediate = input_image ./ illumination_safe;
        lrsr_intermediate(lrsr_intermediate >= upperBound) = upperBound - 1;

        % Convert to grayscale for mapping (lrsrGray and gray in C++)
        gray_input = rgb2gray(input_image / upperBound); % Normalized to [0,1]
        gray_lrsr = rgb2gray(lrsr_intermediate / upperBound); % Normalized to [0,1]

        % Calculate factor 'f' (f = lrsrGray / gray)
        f_factor = gray_lrsr ./ (gray_input + 1e-6); % Add epsilon to prevent div by zero

        % Apply f_factor to original image to get result1
        result1 = input_image;
        for k = 1:3
            result1(:,:,k) = input_image(:,:,k) .* f_factor;
        end
        
        % Create gray map for CombineImages (grayMap in C++)
        gray_map = gray_input;
        gray_map = gray_map.^adjustmentExponent; % pow(grayMap, adjustmentExponent, grayMap);

        % CombineImages equivalent in MATLAB
        % pr = p1*f + p2*(1-f); where p1=source, p2=result1, f=grayMap
        combined_img = input_image .* repmat(gray_map, [1 1 3]) + result1 .* repmat(1 - gray_map, [1 1 3]);

        % Final brightness adjustment (result2 in C++)
        gray1_final = rgb2gray(input_image);
        gray2_final = rgb2gray(combined_img);

        f2_factor = gray2_final ./ (gray1_final + 1e-6);
        
        if guidedFilter
            epsilon_filter = (30)^2; % From C++ code for final filter
            % f2_factor is a grayscale image, so use guided_filter_grayscale
            f2_factor = guided_filter_grayscale(f2_factor, rgb2gray(input_image), finalFilterSize, epsilon_filter);
        else
            f2_factor = imboxfilt(f2_factor, 2*finalFilterSize+1);
        end
        
        % Apply f2_factor to original image
        ldr_output_image = input_image;
        for k = 1:3
            ldr_output_image(:,:,k) = ldr_output_image(:,:,k) .* f2_factor;
        end
    end

    if adjustColors
        % Normalize illumination (as per C++ `Normalize` function)
        % This is done by dividing each channel of illumination by the average of its 3 channels.
        avg_illum = mean(illumination, 3); % Average across R,G,B channels
        avg_illum_safe = avg_illum;
        avg_illum_safe(avg_illum_safe == 0) = 1e-6;

        normalized_illumination = illumination;
        for k = 1:3
            normalized_illumination(:,:,k) = illumination(:,:,k) ./ avg_illum_safe;
        end

        % Divide the current LDR image by the normalized illumination
        normalized_illumination_safe = normalized_illumination;
        normalized_illumination_safe(normalized_illumination_safe == 0) = 1e-6;

        ldr_output_image = ldr_output_image ./ normalized_illumination_safe;
        
        % Clamp values to upperBound
        ldr_output_image(ldr_output_image >= upperBound) = upperBound;
    end
    
    % Ensure final output is within [0, upperBound] and convert to appropriate type
    ldr_output_image(ldr_output_image < 0) = 0;
    ldr_output_image(ldr_output_image > upperBound) = upperBound;

end