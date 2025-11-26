hdr_dir = 'hdr_images/';
ldr_dir = 'ldr_images3/';

hdr_files = dir(fullfile(hdr_dir, '*.hdr'));
results = [];

for i = 1:length(hdr_files)
    name = hdr_files(i).name;
    hdr_path = fullfile(hdr_dir, name);
    ldr_path = fullfile(ldr_dir, [name(1:end-4) '.png']); % or .jpg etc.
    
    if ~isfile(ldr_path)
        fprintf('No matching LDR for %s\n', name);
        continue;
    end

    hdr = hdrread(hdr_path);
    ldr = im2double(imread(ldr_path));
    
    % Convert to same size
    ldr = imresize(ldr, [size(hdr,1) size(hdr,2)]);

    % Compute average FSITM-TMQI across RGB
    Q_vals = zeros(1,3);
    for ch = 1:3
        Q_vals(ch) = FSITM_TMQI(hdr, ldr, ch);
    end
    Q_mean = mean(Q_vals);

    fprintf('%s -> FSITM_TMQI = %.4f\n', name, Q_mean);
    results = [results; {name, Q_mean}];
end
