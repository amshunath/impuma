addpath("functions\")
addpath("functions2\")

% --- Part 1: Apply Flash Operator ---
hdr_image_file = 'hdr_images\Desk_oBA2.hdr'; % Replace with your HDR image file
flash_a_param = 10.0; % 'a' parameter for Flash
flash_output_range = 255; % Output range for the LDR image after Flash

flash_ldr_image = apply_flash_operator(hdr_image_file, flash_a_param, flash_output_range);

% Save the Flash output as a PNG (or keep in memory for direct passing)
imwrite(uint8(flash_ldr_image), 'flash_ldr_output.png');
disp('Flash LDR image saved as flash_ldr_output.png');

% --- Part 2: Apply SLRMSR Operator ---
% Load the LDR image produced by Flash
input_ldr_for_slrmsr = imread('flash_ldr_output.png'); 
input_ldr_for_slrmsr = double(input_ldr_for_slrmsr); % Convert to double for calculations

% SLRMSR Parameters (from C++ main.txt defaults or paper suggestions)
slrmsr_N = 1; % N for illumination estimation
slrmsr_n = 4; % Spray size 'n'
slrmsr_kernelSize = 25; % Kernel size for initial illumination filtering
slrmsr_finalFilterSize = 5; % Kernel size for final brightness adjustment filtering
slrmsr_guidedFilter = true; % Use guided filter (gif = 1 in C++ main)
slrmsr_adjustBrightness = true; % Apply brightness adjustment (ba = 1 in C++ main)
slrmsr_adjustColors = false; % Apply color correction (cc = 0 in C++ main)
slrmsr_adjustmentExponent = 1.0; % 'r' in C++ main, used as adjustmentExponent
slrmsr_upperBound = 255; % Max value of the LDR image

slrmsr_output_image = slrmsr(input_ldr_for_slrmsr, ...
                             slrmsr_N, slrmsr_n, slrmsr_kernelSize, ...
                             slrmsr_finalFilterSize, slrmsr_guidedFilter, ...
                             slrmsr_adjustBrightness, slrmsr_adjustColors, ...
                             slrmsr_adjustmentExponent, slrmsr_upperBound);

% Display the final SLRMSR output image
%figure;
%imshow(uint8(slrmsr_output_image));
%title('LDR Image after Flash + SLRMSR');

% Save the final output
imwrite(uint8(slrmsr_output_image), 'final_slrmsr_output.png');
disp('Final SLRMSR LDR image saved as final_slrmsr_output.png');

