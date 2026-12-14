function [gammaf,beta1]=ols4(y,x);
XX1 = y';
XX0 = [ones(1, size(y,1)); x'];
BETA = (XX1*XX0')/(XX0*XX0');
beta1 = BETA(:,2:end);
gammaf = beta1*XX0(2:end,:);