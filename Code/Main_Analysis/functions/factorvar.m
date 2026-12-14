% This program estimates factor dynamics a VAR(1) with intercept=0 in companion format by LS

function [mutrans,PI,V,SIGMA]=factorvar1(X);

[k,t]=size(X);
X1=X(:,2:t);
X0=[ones(1,size(X1,2));X(:,1:t-1)];
% ones(size(rx,2),1)

PI=(X1*X0')/(X0*X0');
V=X1-PI*X0;
mutrans=PI(:,1);
PI=PI(:,2:end);
%SIGMA=V*V'/(t-1-1*k-1);
SIGMA=V*V'/(t+1);