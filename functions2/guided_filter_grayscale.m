function q = guided_filter_grayscale(img, guidance, r, epsilon)
%GUIDED_FILTER_GRAYSCALE Performs grayscale guided image filtering.
%   Q = GUIDED_FILTER_GRAYSCALE(IMG, GUIDANCE, R, EPSILON) applies a guided
%   image filter to the input grayscale image 'img' using 'guidance' image.
%
%   Inputs:
%     img:      The input grayscale image to be filtered (MxN).
%     guidance: The grayscale guidance image (MxN), typically the original image's grayscale.
%     r:        Radius of the filtering window.
%     epsilon:  Regularization parameter.
%
%   Output:
%     q: The filtered output grayscale image (MxN).

    if ~isa(img, 'double')
        img = double(img);
    end
    if ~isa(guidance, 'double')
        guidance = double(guidance);
    end

    % Mean filters
    mean_I = imboxfilt(guidance, 2*r+1);
    mean_p = imboxfilt(img, 2*r+1);

    % Correlation and variance
    corr_I = imboxfilt(guidance .* guidance, 2*r+1);
    corr_Ip = imboxfilt(guidance .* img, 2*r+1);

    var_I = corr_I - mean_I .* mean_I;
    cov_Ip = corr_Ip - mean_I .* mean_p;

    % Linear coefficients a and b
    a = cov_Ip ./ (var_I + epsilon);
    b = mean_p - a .* mean_I;

    % Mean of a and b
    mean_a = imboxfilt(a, 2*r+1);
    mean_b = imboxfilt(b, 2*r+1);

    % Filtered output
    q = mean_a .* guidance + mean_b;

end