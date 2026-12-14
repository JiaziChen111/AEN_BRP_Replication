% This program estimates Excess Return equation

function [a,c,BETA,beta,betas,E,sigma]=rxequation(rx,V,X,k);

global k n;
%k = 4;
%k = 5;
n = size(rx,1);
Z = [ones(size(rx,2),1),V',X(:,1:end-1)']';
BETA = (rx*Z')/(Z*Z'); % n by (2k+1) matrix
a = BETA(:,1);
beta = BETA(:,2:k+1)'; % k by n matrix
betas = zeros(k^2,size(rx,1)); % k^2 by n matrix
for i = 1:n
 betak = beta(:,i)*beta(:,i)';% k by k matrix
 betas(:,i) = betak(:); 
end;
betas = betas'; 
c = BETA(:,k+2:end);
E = rx-BETA*Z; % n by T matrix
sigma = trace(E*E')/(size(rx,1)*size(rx,2));