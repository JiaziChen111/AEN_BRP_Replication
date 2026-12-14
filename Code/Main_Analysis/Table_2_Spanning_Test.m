%% 1961M6-2019M10, Bauer and Hamiltoon(2018,RFS)
% parametric bootstrap process: Andreasen et al.(2020,RFS) appendix
% small-sample distortions in return regression
% Insample predictive regressions
% Narrative weights
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;
addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);
T = length(yields);% 1961M6-2019M10
%% VAR model for bootstrap
[Wpca,Xpca] = pca(yields,'NumComponents',3,'Centered',false);% 1961M6-2019M10,1M-60M
resPCA      = yields-Xpca*Wpca';
select      = isnan(resPCA);
sigmaError  = std(resPCA(select==0));
% Xpca=[Xpca(:,1),-Xpca(:,2),Xpca(:,3)];
[B,OMEGA]   = Var1(Xpca);
% Bias-correcting the VAR
numBoot=5000; %number of bootstraps
[h0Adj,hxAdj] = bootstrapVAR(Xpca',B(:,4),B(1:3,1:3),chol(OMEGA,'lower'),numBoot,1);
B = [hxAdj h0Adj];


% AR(1) equation for NW
NW_h1=data_nw(:,2:end-2);
beta_nw = nan(2,14);
Y_NW_h1=NW_h1(2:end,:);
X_NW_h1=NW_h1(1:end-1,:);
for i=1:14
    results = nwest(Y_NW_h1(:,i),[ones(T-3,1), X_NW_h1(:,i)],1);
    beta_nw(:,i)=[results.beta(1);results.beta(2)]; 
end

%% The Var model: [PCA1;PCA2;PCA3;NW]
hx_pc          = zeros(3,3);
hx_pc(1:3,1:3) = B(1:3,1:3);
hx_nw  = zeros(14,14);
for j=1:14
    hx_nw(j,j) = beta_nw(2,j);
end

h0_pc          = B(:,4); % 3 by 1
h0_nw          = beta_nw(1,:)'; % 14 by 1
nx_pc          = 3;
nx_nw          = 14;
factors_pc     = Xpca'; % 3 by T
factors_nw     = NW_h1'; % 14 by T-2
residuals_pc   = zeros(size(factors_pc));  % 3 by T
residuals_nw   = zeros(size(factors_nw)); % 14 by T-2
for t=2:T
    residuals_pc(:,t) =  factors_pc(:,t) - (h0_pc + hx_pc*factors_pc(:,t-1));
end

for tt=2:T-2
    residuals_nw(:,tt) =  factors_nw(:,tt) - (h0_nw + hx_nw*factors_nw(:,tt-1));
end
%% The regression on empirical data
[~,score_transi_orig,~] = pca(yields(1:end-12,3:60),'Centered',false); % 1961M6-2018M10, Maturity:3M-60M
pc_transi_orig=PC_std(score_transi_orig,3);

% NW-PLS: 1961M6-2018M10, Mean and 2Y-5Y
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns([1:207,210:end],2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T-h-2,size(y_temp,2)); % 
nw_t = data_nw(1:T-h-2,2:end-2); % 1961M6-2018M10, 14 individual NW
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % NW_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T-h-2
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%% In-sample predictive regression: Actual data
nw_pls = zscore(nw_pls);
factor_orig_std=[pc_transi_orig([1:207,210:end],1),-pc_transi_orig([1:207,210:end],2),pc_transi_orig([1:207,210:end],3),nw_pls];
% PC1, PC2, PC3 + AEN
[tat_h12_ave]=lin_reg_bh(factor_orig_std(:,1:4),mean(data_all.h12.returns([1:207,210:end],2:5),2),1); % Average
[tat_h12_2y]=lin_reg_bh(factor_orig_std(:,[1:3,5]),data_all.h12.returns([1:207,210:end],2),1); % 2Y
[tat_h12_3y]=lin_reg_bh(factor_orig_std(:,[1:3,6]),data_all.h12.returns([1:207,210:end],3),1);% 3Y
[tat_h12_4y]=lin_reg_bh(factor_orig_std(:,[1:3,7]),data_all.h12.returns([1:207,210:end],4),1); % 4Y
[tat_h12_5y]=lin_reg_bh(factor_orig_std(:,[1:3,8]),data_all.h12.returns([1:207,210:end],5),1); % 5Y

t_orig_nw=[tat_h12_ave(4,2);tat_h12_2y(4,2);tat_h12_3y(4,2);...
        tat_h12_4y(4,2); tat_h12_5y(4,2)];
p_orig_nw=[tat_h12_ave(4,3);tat_h12_2y(4,3);tat_h12_3y(4,3);...
          tat_h12_4y(4,3);tat_h12_5y(4,3)];
%% The bootstrap
numYields=5; % Average, 2Y, 3Y, 4Y, 5Y

pca_draws=nan(numYields,3,numBoot);    % bootstrapped coefficients for pca
nw_draws=nan(numYields,numBoot);       % bootstrapped coefficients for AEN
t_pca_draws=nan(numYields,3,numBoot);  % bootstrapped t-statistic for pca
t_nw_draws=nan(numYields,numBoot);     % bootstrapped t-statistic for AEN
p_pca_draws=nan(numYields,3,numBoot);  % bootstrapped p values for pca
p_nw_draws=nan(numYields,numBoot);     % bootstrapped p values for AEN

b = 1;
idx = 0;
tic
while b<=numBoot
  idx = idx +1;
   if mod(b,50) == 0 
       disp(['Draws so far: ',num2str(b)]);
   end
   
  % Bootstrapping the factors
   rng(idx,'twister')
   indexBoot_pc          = randi(T-1,1,T)+1; 
   factorsBoot_pc        = zeros(nx_pc,T);  % 3 by T
   factorsBoot_pc(:,1)   = factors_pc(:,1); % as in Bauer and Hamilton(2018,RFS)

   for s=2:T
       factorsBoot_pc(:,s) = h0_pc + hx_pc*factorsBoot_pc(:,s-1) + residuals_pc(:,indexBoot_pc(1,s));
   end
   
   
   indexBoot_nw          = randi(T-2,1,T-2); 
   factorsBoot_nw        = zeros(nx_nw,T-2);  % 14 by T-2
   factorsBoot_nw(:,1)   = factors_nw(:,1); % as in Bauer and Hamilton(2018,RFS)

   for ss=2:T-2
       factorsBoot_nw(:,ss) = h0_nw + hx_nw*factorsBoot_nw(:,ss-1) + residuals_nw(:,indexBoot_nw(1,ss));
   end


       % Yields in bootstrap: 1961M6-2019M10, 1M-60M
       yieldsBoot = factorsBoot_pc(1:3,:)'*Wpca'; 
       yieldsBoot = yieldsBoot+repmat(sigmaError,size(yieldsBoot)).*randn(size(yieldsBoot));
       
       % The forecast regressions 
       hValue=12; % hold-priod is 12-month
       resBoot = reg_forBoot_h12_PLS1(yieldsBoot,factorsBoot_nw,hValue);
       
       % Saving results
       pca_draws(:,:,b)=resBoot.pcacoef;
       nw_draws(:,b)=resBoot.nwcoef;
       % The t-stats
       t_pca_draws(:,:,b)=resBoot.pcat;
       t_nw_draws(:,b)=resBoot.nwt;
       % The p values
       p_pca_draws(:,:,b)=resBoot.pcap;
       p_nw_draws(:,b)=resBoot.nwp;       
       
 b = b + 1;
end
toc % 342 secs

%% Analyzing the results
% caculate the bootstrapped p-values as the fraction of samples in which
% bootstrapped |t| > original |t|, and reject the null if this is less
% than, say, 5%
p_boot_nw=NaN(numYields,1); % Average, 2Y, 3Y, 4Y, 5Y

p_boot_nw(1,1)=sum(abs(t_nw_draws(1,:))>abs(t_orig_nw(1,1)))./numBoot; % Average
p_boot_nw(2,1)=sum(abs(t_nw_draws(2,:))>abs(t_orig_nw(2,1)))./numBoot; % 2Y
p_boot_nw(3,1)=sum(abs(t_nw_draws(3,:))>abs(t_orig_nw(3,1)))./numBoot; % 3Y
p_boot_nw(4,1)=sum(abs(t_nw_draws(4,:))>abs(t_orig_nw(4,1)))./numBoot; % 4Y
p_boot_nw(5,1)=sum(abs(t_nw_draws(5,:))>abs(t_orig_nw(5,1)))./numBoot; % 5Y


    % 0.0116   Average
    % 0.0488   2Y
    % 0.0254   3Y
    % 0.0094   4Y
    % 0.0066   5Y

%% Save results
table_save = nan(1,16);
for i =1:4
    table_save(1,4*i)=p_boot_nw(i+1,1);
end


cellTable = num2cell(table_save); 
for j = 1:size(table_save,2)
     if ~isnan(table_save(1, j)) 
            cellTable{1, j} = ['[', num2str(table_save(1, j), '%.3f'), ']']; 
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_2', 'Range', 'A6');
