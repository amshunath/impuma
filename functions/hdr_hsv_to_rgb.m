function ldr_rgb_image = hdr_hsv_to_rgb(H, S, V)
%HDR_HSV_TO_RGB Converts HSV components back to an RGB image.
%   LDR_RGB_IMAGE = HDR_HSV_TO_RGB(H, S, V) converts the Hue (H),
%   Saturation (S), and Value (V) components back to an RGB image.
%   This function is suitable for converting the tone-mapped HSV
%   values back to an LDR RGB image.
%
%   Inputs:
%     H: Hue component (MxN matrix), typically in [0, 1].
%     S: Saturation component (MxN matrix), typically in [0, 1].
%     V: Value (Brightness) component (MxN matrix), which has been
%        tone-mapped and should be in LDR range (e.g., [0, 255] or [0, 1]).
%
%   Output:
%     ldr_rgb_image: An MxNx3 matrix representing the LDR RGB image.
%                    Values will be in the range of V (e.g., [0, 255] or [0, 1]).

    if ~isa(H, 'single') && ~isa(H, 'double')
        H = double(H); S = double(S); V = double(V);
    end

    % Ensure H is in [0, 1) range for calculations
    H = mod(H, 1);

    Hi = floor(H * 6); % Sector 0 to 5
    f = H * 6 - Hi;   % Fractional part of Hi

    p = V .* (1 - S);
    q = V .* (1 - f .* S);
    t = V .* (1 - (1 - f) .* S);

    R = zeros(size(H));
    G = zeros(size(H));
    B = zeros(size(H));

    % Case 0: Hi = 0 (0 <= H < 1/6)
    idx0 = (Hi == 0);
    R(idx0) = V(idx0);
    G(idx0) = t(idx0);
    B(idx0) = p(idx0);

    % Case 1: Hi = 1 (1/6 <= H < 2/6)
    idx1 = (Hi == 1);
    R(idx1) = q(idx1);
    G(idx1) = V(idx1);
    B(idx1) = p(idx1);

    % Case 2: Hi = 2 (2/6 <= H < 3/6)
    idx2 = (Hi == 2);
    R(idx2) = p(idx2);
    G(idx2) = V(idx2);
    B(idx2) = t(idx2);

    % Case 3: Hi = 3 (3/6 <= H < 4/6)
    idx3 = (Hi == 3);
    R(idx3) = p(idx3);
    G(idx3) = q(idx3);
    B(idx3) = V(idx3);

    % Case 4: Hi = 4 (4/6 <= H < 5/6)
    idx4 = (Hi == 4);
    R(idx4) = t(idx4);
    G(idx4) = p(idx4);
    B(idx4) = V(idx4);

    % Case 5: Hi = 5 (5/6 <= H < 1)
    idx5 = (Hi == 5);
    R(idx5) = V(idx5);
    G(idx5) = p(idx5);
    B(idx5) = q(idx5);

    ldr_rgb_image = cat(3, R, G, B);

end