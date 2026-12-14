% This fuction produce extimated excess returns

function [p_cw]=p_cw(y);
XX1 = y';
XX0 = [ones(1, size(y,1))];
% Let T=sample size and v=number of coefficients
[T,v] = size(XX0');
% Regression coefficients and residuals
Bhat = (XX1*XX0')/(XX0*XX0');
exr_e = Bhat*XX0(:,:)';
err=y-exr_e;
% Estimated variance of the disturbance term
sigma=err'*err/(T-v);
% Variance-covariance matrix ov bhat
BETAcov=sigma*(1/T);
% Variance-covariance matrix of BETA
BETAstd=sqrt(BETAcov);
% Calcualte the t values of bhat
tBETA=Bhat/BETAstd;
% P-value using one-sided (upper tail) test with standard normal dist.
p_cw=1-normcdf(tBETA,0,1);



