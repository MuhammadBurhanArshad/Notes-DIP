function [thval]=meanthreshold(I);

%now doin basic global thresholding
imgmax=max(max(I));
imgmin=min(min(I));
maxmindiff=(imgmax-imgmin)/2;
ist_thval=(imgmin+maxmindiff);
ideal_thval=1;
while (ideal_thval >0)
%now findng the sum of all gray levels > then ist_thval in thresholded image
[x1 y1]=find(I>ist_thval);
xx1=[x1 y1];
len1=length(xx1);
xx11=xx1(:,1);xx12=xx1(:,2);
i=1;
for i=1:len1
    sum1(i)=I(xx11(i),xx12(i));  
    i=i+1;
end
graylevelsum1=(sum(sum1));
avg1=(graylevelsum1/len1);
sum1=0; %i.e. initializing it again
%now findng the sum of all gray levels < then ist_thval in thresholded image
[x2 y2]=find(I<=ist_thval);
xx2=[x2 y2];
len2=length(xx2);
xx21=xx2(:,1);xx22=xx2(:,2);
j=1;
for j=1:len2
    sum2(j)=I(xx21(j),xx22(j));  
    j=j+1;
end
graylevelsum2=(sum(sum2));
avg2=(graylevelsum2/len2);
sum2=0; %i.e. initializing it again
new_thval=((avg1+avg2)/2);
if (new_thval <= ist_thval)   
ideal_thval=abs(ist_thval-new_thval);
ist_thval=new_thval;
else
    %new_thval=ist_thval; %i.e. the calculated value nearest to Otsu METHOD
    ideal_thval=0; %so that while loop can finish
end

end  % end of while loop
real_thval=new_thval;
thval=real_thval;

% %now just to compare computed threshold with Otsu's METHOD
% thval_frac= graythresh(I);    %uses Otsu's method, which chooses the threshold to minimize the intraclass variance 
%                                %of the black and white pixels.
% mat_thval=(thval_frac*255);
% thvaldiff=abs(mat_thval-real_thval);
% if (thvaldiff < 2)
%     thval=real_thval;
% else
%     thval=mat_thval;
% end