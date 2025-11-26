function Lw = calculate_image_key(V_channel, epsilon)
%CALCULATE_IMAGE_KEY Calculates the image key (Lw) for tone mapping.
%   Lw = CALCULATE_IMAGE_KEY(V_CHANNEL, EPSILON) computes the image key
%   based on the geometric mean of the luminance (V_channel) values,
%   as described in Equation 5 of the paper.
%
%   Inputs:
%     V_channel: The Value (luminance) component of the image (MxN matrix).
%     epsilon:   A small value to avoid logarithm of zero (e.g., 1e-6).
%
%   Output:
%     Lw: The calculated image key (scalar).

    if nargin < 2
        epsilon = 1e-6; % Default epsilon value
    end

    if ~isa(V_channel, 'single') && ~isa(V_channel, 'double')
        V_channel = double(V_channel);
    end

    % Flatten the V_channel and add epsilon
    L_i_plus_epsilon = V_channel(:) + epsilon;

    % Calculate the sum of logarithms
    sum_log_L = sum(log(L_i_plus_epsilon));

    % Get the number of pixels
    N = numel(V_channel);

    % Calculate Lw using Equation 5
    Lw = exp(sum_log_L / N);

end