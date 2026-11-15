function [view]=imgview(a);
%this function determine whether input grayscale image is a lateral view image or APview
%image.

b = max(max(double(a)));        % this will get the maximum value of graylevel within the image
c = b - double(a);              % this inverts the image
thval = max(max(c));
final_th = 4*(thval - ((9*thval)/10) ); %i.e. 4/10 of maximum value as thresholded value
Otsu_th=graythresh(a);  %i.e. Otsu method
Otsu_th=(Otsu_th*255);
thval_diff=abs(final_th-Otsu_th);
if (thval_diff > 5)
   final_th=Otsu_th;
end
xx= im2bw(a,final_th/255);  %thresholded image with holes being white objects

[labeled,num] = bwlabel(xx); %returns num of labeleed objects, as it counts only white objects, 
%now to see that labelled image
%pseudo_color = label2rgb(labeled, @spring, 'c', 'shuffle');imtool(pseudo_color); 
%Now to identify two distal holes within the labeled image on the basis of area , as 2nd & 3rd largest area will always be of two distal holes
imagedata = regionprops(labeled,'All'); %
i=1;j=1;
for i=1:num
objarea(i)=(imagedata(j).Area);   %area of all labelled objects
j=j+1;
i=i+1;
end
%now sorting in decending order, i.e. from largest area to lowest area, as two distal holes are always 2nd and 3rd following background
B=sort(objarea,'descend');
%B=oneout(B);
lenb=length(B);
%first element of "B" is background, followed by two distal holes in
%lateral view or some noise in AP view.
%However, if the nail is fully across the lateral image, then, there will
%be 4 objects, with first two representing, the upper and lower white
%background, therefore,
if (num==4) & (lenb >= 4)
    refmarker1=B(3);refmarker2=B(4);
else
refmarker1=B(2);refmarker2=B(3);
end

addref=(refmarker1+refmarker2);
diffref=abs(refmarker1-refmarker2);

if (addref > 250) & (diffref < 200)
    view=1; %i.e. it is lateral view image
else
    view=2; %i.e. it is AP view image
end
hold on