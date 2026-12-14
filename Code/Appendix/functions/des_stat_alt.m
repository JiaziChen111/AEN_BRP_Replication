function [yy] = des_stat_alt(rx)
% Descriptive statistic
%  Input: rx, excess bond returns, T by 1 vector
%  Output: yy, 7 by 1 vector, mean, std, max, min, skewness,
%  kurtosis, ac(1)

yy=NaN(1,7);
yy(1)=mean(rx);
yy(2)=std(rx);
yy(3)=max(rx);
yy(4)=min(rx);
yy(5)=skewness(rx);
yy(6)=kurtosis(rx);
aa=autocorr(rx,2);
yy(7)=aa(2,1);

end
