function q = guided_filter_color(img, guidance, r, epsilon)
%GUIDED_FILTER_COLOR Performs color guided image filtering.
%   Q = GUIDED_FILTER_COLOR(IMG, GUIDANCE, R, EPSILON) applies a guided
%   image filter to the input image 'img' using 'guidance' image.
%   This is a color version, filtering each channel independently.
%
%   Inputs:
%     img:      The input image to be filtered (MxNx3).
%     guidance: The guidance image (MxNx3), typically the original image.
%     r:        Radius of the filtering window.
%     epsilon:  Regularization parameter.
%
%   Output:
%     q: The filtered output image (MxNx3).

    if ~isa(img, 'double')
        img = double(img);
    end
    if ~isa(guidance, 'double')
        guidance = double(guidance);
    end

    [rows, cols, ~] = size(img);
    q = zeros(rows, cols, 3, 'double');

    for k = 1:3 % Process each color channel independently
        p_channel = img(:,:,k);
        I_channel = guidance(:,:,k); % Use corresponding guidance channel

        % Mean filters
        mean_I = imboxfilt(I_channel, 2*r+1);
        mean_p = imboxfilt(p_channel, 2*r+1);

        % Correlation and variance
        corr_I = imboxfilt(I_channel .* I_channel, 2*r+1);
        corr_Ip = imboxfilt(I_channel .* p_channel, 2*r+1);

        var_I = corr_I - mean_I .* mean_I;
        cov_Ip = corr_Ip - mean_I .* mean_p;

        % Linear coefficients a and b
        a = cov_Ip ./ (var_I + epsilon);
        b = mean_p - a .* mean_I;

        % Mean of a and b
        mean_a = imboxfilt(a, 2*r+1);
        mean_b = imboxfilt(b, 2*r+1);

        % Filtered output for the channel
        q(:,:,k) = mean_a .* I_channel + mean_b;
    end
end