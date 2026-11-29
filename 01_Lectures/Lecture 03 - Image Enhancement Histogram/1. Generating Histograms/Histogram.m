clear, clc, close all

% Load test image
img = imread('bay.jpg');
[counts, index] = imhist(img);

% Plot histogram
subplot(1, 2, 1), bar(index, counts);
set(gca, 'FontSize', 20);
xlim([0 255]);
xlabel('Gray level'), ylabel('# pixels');

% Show image
subplot(1, 2, 2), imshow(img);
title('Original image');
saveas(gca, 'Histogram.png');
