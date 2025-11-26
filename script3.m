addpath("functions\")
addpath("functions2\")

% Input and output folders
hdr_folder = 'hdr_images\';
ldr_folder = 'ldr_images3\';

% Create output folder if it doesn't exist
if ~exist(ldr_folder, 'dir')
    mkdir(ldr_folder);
end

% List all HDR files in the input folder
hdr_files = dir(fullfile(hdr_folder, '*.hdr'));

% Parameters for Flash and SLRMSR
flash_a_param = 1.0;
flash_output_range = 255;

slrmsr_N = 1;
slrmsr_n = 4;
slrmsr_kernelSize = 25;
slrmsr_finalFilterSize = 5;
slrmsr_guidedFilter = true;
slrmsr_adjustBrightness = true;
slrmsr_adjustColors = false;
slrmsr_adjustmentExponent = 1.0;
slrmsr_upperBound = 255;

% Process each HDR image
for k = 1:length(hdr_files)
    hdr_file = fullfile(hdr_folder, hdr_files(k).name);
    [~, base_name, ~] = fileparts(hdr_files(k).name); % Get file name without extension
    
    % --- Apply Flash Operator ---
    flash_ldr_image = apply_flash_operator(hdr_file, flash_a_param, flash_output_range);
    
    % --- Apply SLRMSR Operator ---
    input_ldr_for_slrmsr = double(flash_ldr_image);
    slrmsr_output_image = slrmsr(input_ldr_for_slrmsr, ...
                                 slrmsr_N, slrmsr_n, slrmsr_kernelSize, ...
                                 slrmsr_finalFilterSize, slrmsr_guidedFilter, ...
                                 slrmsr_adjustBrightness, slrmsr_adjustColors, ...
                                 slrmsr_adjustmentExponent, slrmsr_upperBound);
    
    % Save final LDR image
    ldr_filename = fullfile(ldr_folder, [base_name, '.png']);
    imwrite(uint8(slrmsr_output_image), ldr_filename);
    disp(['Processed and saved: ', ldr_filename]);
end
