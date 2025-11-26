function ldr_rgb_image = apply_flash_operator(hdr_image_path, a_param, output_range)
%APPLY_FLASH_OPERATOR Applies the Flash tone mapping operator to an HDR image.
%   LDR_RGB_IMAGE = APPLY_FLASH_OPERATOR(HDR_IMAGE_PATH, A_PARAM, OUTPUT_RANGE)
%   converts an HDR image from the given path to an LDR image using the
%   Flash operator (Naka-Rushton equation on the V channel of HSV).
%
%   Inputs:
%     hdr_image_path: Path to the input HDR image (.hdr file).
%     a_param:        The scaling parameter 'a' for the Naka-Rushton equation (Equation 4).
%                     A value of 10.0 is suggested in the paper for Flash.
%     output_range:   The desired maximum value for the LDR output image
%                     (e.g., 255 for 8-bit images, 1 for normalized float).
%
%   Output:
%     ldr_rgb_image: The tone-mapped LDR RGB image (MxNx3 matrix).

    if nargin < 3
        output_range = 255; % Default output range for 8-bit images
    end
    if nargin < 2
        a_param = 10.0; % Default 'a' parameter as suggested in the paper for Flash
    end

    % 1. Read the HDR image
    hdr_rgb_image = hdrread(hdr_image_path);

    % Ensure the image is double for calculations
    hdr_rgb_image = double(hdr_rgb_image);

    % 2. Convert HDR RGB to HSV
    [H, S, V_hdr] = hdr_rgb_to_hsv(hdr_rgb_image);

    % 3. Calculate the image key (Lw) from the V channel
    % The paper uses V channel as luminance for Flash
    epsilon_lw = 1e-6; % Small value to avoid log(0)
    Lw = calculate_image_key(V_hdr, epsilon_lw);

    % 4. Apply the Naka-Rushton equation (Equation 4) to the V channel
    % L' = (L / Lw) / (a + (L / Lw))
    % Here, L is V_hdr
    V_normalized = V_hdr / Lw;
    V_ldr = V_normalized ./ (a_param + V_normalized);

    % 5. Rescale the RGB channels based on the ratio of new V to old V
    % The paper states: P' = P * (L' / L)
    % Here, P is the original RGB, L is V_hdr, L' is V_ldr
    
    % Avoid division by zero for original V_hdr
    V_hdr_safe = V_hdr;
    V_hdr_safe(V_hdr_safe == 0) = epsilon_lw; % Use a small value for zero V

    scaling_factor = V_ldr ./ V_hdr_safe;
    
    % Apply scaling factor to each RGB channel
    % Note: The paper implies scaling original RGB by the V channel's transformation.
    % However, the C++ code scales the original RGB by the ratio of new V (V_ldr)
    % to the *initial V* *after normalization by Lw* (V_normalized).
    % Let's follow the C++ code's logic for consistency with the provided reference.
    
    % C++ logic: point *= v_new / initialV_normalized
    % where initialV_normalized = V_hdr / Lw
    % and v_new = initialV_normalized / (a + initialV_normalized)
    % So, scaling_factor_cpp = ( (V_hdr/Lw) / (a + V_hdr/Lw) ) / (V_hdr/Lw)
    % which simplifies to 1 / (a + V_hdr/Lw)
    
    % Let's use the simplified C++ scaling factor for the V channel
    scaling_factor_cpp_V = 1 ./ (a_param + V_hdr / Lw);

    % Apply this scaling to each original RGB channel
    ldr_rgb_image = hdr_rgb_image;
    ldr_rgb_image(:,:,1) = ldr_rgb_image(:,:,1) .* scaling_factor_cpp_V;
    ldr_rgb_image(:,:,2) = ldr_rgb_image(:,:,2) .* scaling_factor_cpp_V;
    ldr_rgb_image(:,:,3) = ldr_rgb_image(:,:,3) .* scaling_factor_cpp_V;

    % 6. Normalize the LDR image to the desired output range
    % Find the maximum value in the resulting LDR image
    max_val = max(ldr_rgb_image(:));
    if max_val > 0
        ldr_rgb_image = (ldr_rgb_image / max_val) * output_range;
    end
    
    % Ensure values are non-negative
    ldr_rgb_image(ldr_rgb_image < 0) = 0;

end