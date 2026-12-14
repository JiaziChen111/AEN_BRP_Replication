% This fuction produce extimated excess returns

function [BETA]=olsc(y);
XX1 = y';
XX0 = [ones(1, size(y,1))];
BETA = (XX1*XX0')/(XX0*XX0');
exr_e = BETA*XX0(:,:);