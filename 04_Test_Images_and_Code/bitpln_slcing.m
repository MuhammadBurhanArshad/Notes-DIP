function [c] = bitpln_slcing(a);
%bit plane slicing
%------------------
%   This functions reads a gray scale image i.e. a, and then analyze each
%   pixel uisng its gray level value to isolate the various bit planes.

figure,imagesc(a);colormap('gray');axis image
[x y] = size(a);
c = cell(1,8); %creates an 1-by-8 cell array of empty matrices, that will contain each bit's info,
%Note: each pixel in 256-level gray-scale image is composed of 8 bits (i.e. one byte)

for i = 1:x
for j = 1:y
b = a(i,j);      %reading image pixel by pixel horizontally
if ( b >= 128)  %implying belongs to bit plane 8
b = b-128; c{1,1}(i,j) = 1;
else
c{1,1}(i,j) = 0;
end
if (b >= 64) %implying belongs to bit plane 7
b = b - 64; c{1,2}(i,j) = 1;
else
c{1,2}(i,j) = 0;
end
if (b >= 32) %implying belongs to bit plane 6
b = b - 32; c{1,3}(i,j) = 1;
else
c{1,3}(i,j) = 0;
end
if (b >= 16) %implying belongs to bit plane 5
b = b - 16; c{1,4}(i,j) = 1;
else
c{1,4}(i,j) = 0;
end
if (b >= 8) %implying belongs to bit plane 4
b = b - 8; c{1,5}(i,j) = 1;
else
c{1,5}(i,j) = 0;
end
if (b >= 4) %implying belongs to bit plane 3
b = b - 4; c{1,6}(i,j) = 1;
else
c{1,6}(i,j) = 0;
end
if (b >= 2) %implying belongs to bit plane 2
b = b - 2; c{1,7}(i,j) = 1;
else
c{1,3}(i,j) = 0;
end
if (b >= 1) %implying belongs to bit plane 1
b = b - 1; c{1,8}(i,j) = 1;
else
c{1,8}(i,j) = 0;
end
end
end
a1 = c{1,1}; a2 = c{1,2}; a3 = c{1,3}; a4 = c{1,4};
a5 = c{1,5}; a6 = c{1,6}; a7 = c{1,7}; a8 = c{1,8};
figure,imagesc(a1),title('Bit-Plane 8');colormap('gray');axis image;
figure,imagesc(a2),title('Bit-Plane 7');colormap('gray');axis image;
figure,imagesc(a3),title('Bit-Plane 6');colormap('gray');axis image;
figure,imagesc(a4),title('Bit-Plane 5');colormap('gray');axis image;
figure,imagesc(a5),title('Bit-Plane 4');colormap('gray');axis image;
figure,imagesc(a6),title('Bit-Plane 3');colormap('gray');axis image;
figure,imagesc(a7),title('Bit-Plane 2');colormap('gray');axis image;
figure,imagesc(a8),title('Bit-Plane 1');colormap('gray');axis image;

end

