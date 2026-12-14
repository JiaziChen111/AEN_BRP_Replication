function [yy] = des_stat(rx)
% Descriptive statistic
%  Input: rx, excess bond returns, T by 1 vector
%  Output: yy, 9 by 1 vector, mean, median, max, min, std, skewness,
%  kurtosis, ac(1), ac(5)

yy=NaN(9,1);
yy(1,1)=mean(rx);
yy(2,1)=median(rx);
yy(3,1)=max(rx);
yy(4,1)=min(rx);
yy(5,1)=std(rx);
yy(6,1)=skewness(rx);
yy(7,1)=kurtosis(rx);
aa=autocorr(rx,5);
yy(8:9,1)=aa([2,6],1);

end

