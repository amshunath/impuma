function [H, S, V] = hdr_rgb_to_hsv(hdr_rgb_image)
%HDR_RGB_TO_HSV Converts an HDR RGB image to HSV color space.
%   [H, S, V] = HDR_RGB_TO_HSV(HDR_RGB_IMAGE) converts the input HDR
%   RGB image (MxNx3 matrix) to its Hue (H), Saturation (S), and Value (V)
%   components. The V channel is typically used for tone mapping.
%
%   Input:
%     hdr_rgb_image: An MxNx3 matrix representing the HDR RGB image.
%                    Values can be greater than 1.
%
%   Outputs:
%     H: Hue component (MxN matrix), typically in [0, 1] or [0, 360].
%     S: Saturation component (MxN matrix), typically in [0, 1].
%     V: Value (Brightness) component (MxN matrix), representing the
%        maximum of the R, G, B channels for each pixel. This will
%        retain the high dynamic range.

    if ~isa(hdr_rgb_image, 'single') && ~isa(hdr_rgb_image, 'double')
        warning('Input image is not single or double. Converting to double.');
        hdr_rgb_image = double(hdr_rgb_image);
    end

    R = hdr_rgb_image(:,:,1);
    G = hdr_rgb_image(:,:,2);
    B = hdr_rgb_image(:,:,3);

    % Get the maximum and minimum of the RGB channels
    Cmax = max(max(R, G), B);
    Cmin = min(min(R, G), B);
    Delta = Cmax - Cmin;

    % Calculate Hue (H)
    H = zeros(size(R));
    idx_R = (Cmax == R) & (Delta ~= 0);
    H(idx_R) = mod((G(idx_R) - B(idx_R)) ./ Delta(idx_R), 6);

    idx_G = (Cmax == G) & (Delta ~= 0);
    H(idx_G) = ((B(idx_G) - R(idx_G)) ./ Delta(idx_G)) + 2;

    idx_B = (Cmax == B) & (Delta ~= 0);
    H(idx_B) = ((R(idx_B) - G(idx_B)) ./ Delta(idx_B)) + 4;

    H = H / 6; % Normalize H to [0, 1]

    % Calculate Saturation (S)
    S = zeros(size(R));
    idx_S = (Cmax ~= 0);
    S(idx_S) = Delta(idx_S) ./ Cmax(idx_S);

    % Value (V) is simply Cmax
    V = Cmax;

end