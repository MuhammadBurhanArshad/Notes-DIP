function [thval]=otsuu(I);

% OTSU thresholds gray-scale image using Otsu's method, which chosses the threshold value to minimize 
%inter-class varience of black and white pixels.Here, input is image I, and output is the threshold value.


% [filename1, pathname1] = uigetfile('*.tif', 'Pick an tif-file');
% filepath = [pathname1 filename1];
% a=imread(filepath);                          %reads an RGB image
% a=rgb2gray(a);                                % converting an RGB image to gray scale image
% figure,imagesc(a)
% colormap('gray')
% hold on
% 
% %user has been ask to crop the region containing oval while avoiding nailedges
% disp('Please crop the region containing oval while avoiding nail edges ')
% [b,rect]=imcrop;
% I=b;
 

%thresholding is done from minimum to maximum vlaue, and threshold is
%chosen where the varience is maximum.
imgmax=max(max(I));imgmin=min(min(I));
imgmax=imgmax-1;
%setting initial varience to zero 
var1=0;
kk=1;

for kk=(imgmin:imgmax)
%now findng the sum of all gray levels > then ist_thval in thresholded image
[x1 y1]=find(I>kk);
xx1=[x1 y1];
len1=length(x1);
xx11=xx1(:,1);xx12=xx1(:,2);
i=1;
for i=1:len1
    sum1(i)=I(xx11(i),xx12(i)); %finding the gray level at which I is > "kk"
end
graylevelsum1=(sum(sum1));
avg1=(graylevelsum1/len1);
avg1=(graylevelsum1/len1);
sum1=0;
%now findng the sum of all gray levels <= then ist_thval in thresholded image
[x2 y2]=find(I<=kk);
xx2=[x2 y2];
len2=length(x2); %as it is possble that "xx2" is 1 by 2, in this case len(xx2)=2, whereas it should be 1.
xx21=xx2(:,1);xx22=xx2(:,2);
j=1;
for j=1:len2
    sum2(j)=I(xx21(j),xx22(j));  
end
graylevelsum2=(sum(sum2));
avg2=(graylevelsum2/len2);
sum2=0;
%Now expressing the avg:gray level value of all the pixels in the image
gp1=(len1*avg1);gp2=(len2*avg2);
avg=((gp1+gp2)/(len1+len2));

%Now the varience between the two groups is calculated as follows:
var=(len1*((avg1-avg)^2))+(len2*((avg2-avg)^2));
%it can also be written as follows:
len=(len1*len2); 
avgdiff=((avg1-avg2)^2);
varian=((len*avgdiff)/(len1+len2));
%Now the threshold value is selected corresponding to maximum varience
%obtained.
   if (var > var1)
    var1=var;
    thval=kk;
   end
end
%toc %i.e. stopping timer
thval=double(thval); %now converting it back into double

th=graythresh(I)*255;
th1=otsu(I);
% figure,imagesc(I);colormap('gray');
    
