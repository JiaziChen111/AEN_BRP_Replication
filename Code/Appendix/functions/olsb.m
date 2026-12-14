% This fuction produce extimated excess returns

function [BETA]=ols(y,x);
XX1 = y';
XX0 = [ones(1, size(y,1)); x'];
BETA = (XX1*XX0')/(XX0*XX0');
exr_e = BETA*XX0(:,:);