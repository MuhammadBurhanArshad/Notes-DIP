function [bin_img b] = thresh(a); % converts a gray scale image "a" into a binary image
figure, imagesc(a); colormap(gray) ; axis image
 b=graythresh(a); %computes a global threshold (b) that can be used to convert an intensity image to a binary image with im2bw command
bin_img=im2bw(a,b); % convert image to binary image, based on threshold value “b”
 figure, imagesc(bin_img); colormap(gray) ; axis image

