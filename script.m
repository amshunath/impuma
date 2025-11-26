addpath("functions\")
hdr_image_file = "hdr_images\Desk_oBA2.hdr";
a_parameter = 10.0; % As suggested for Flash in the paper
output_range = 255; % For an 8-bit PNG output

ldr_image = apply_flash_operator(hdr_image_file, a_parameter, output_range);

% Display the LDR image
imshow(uint8(ldr_image));
title('LDR Image after Flash Operator');

% Save the LDR image as a PNG
imwrite(uint8(ldr_image), 'my_ldr_image.png');
disp('LDR image saved as my_ldr_image.png');