function [ beta_h_reverse, sebv_reverse_delta, t_h_reverse_delta, p_h_reverse_delta] = Hodrick92v2_RR(x,y,h,testWeights_regs)
% [beta_h_frw, sebv_Hodrick, testStat_Hodrick, pval_Hodrick, sebv_reverse,testStat_reverse, pval_reverse,beta_h_reverse_padded, sebv_reverse_delta_padded, testStat_reverse_delta, pval_reverse_delta]
% PURPOSE: generates data matrices needed for VAR estimation 
% -----------------------------------------------------
% USAGE: [beta_h_frw, testStat_Hodrick, pval_Hodrick, testStat_reverse, pval_reverse, beta_h_reverse_padded, testStat_reverse_delta, pval_reverse_delta] = Hodrick92(x,y,h,testWeights_regs)
% where: 
% x     = regressors (nobs x p) ,right hand variable data 
% y     = regressand (nobs x 1), left  hand variable data,
% h
% testWeights_regs
% NOTE#1: no dimension checks imposed
% NOTE#2: NO CONSTANT SHOULD BE INCLUDED in x; the program makes one column of rhv a vector of ones automatically. 
% Note: testWeights_regs must be a matrix that accoutns for constant
% -----------------------------------------------------
% RETURNS: 
% beta_h_frw, sebv_Hodrick                   = (forward regression estimate)     a (p+1) x 1 vector of coefficients & Hodrick standard errors 1B
% testStat_Hodrick, pval_Hodrick             =  Wald statistics based on the forward regression with                  Hodrick standard errors 1B
% testStat_reverse, pval_reverse             =  Wald statistics based on the reverse regression 
% -------------------- Reverse regression delta method --------------------
% beta_h_reverse,                            = (reverse regression delta method) a (p+1) x 1 vector of coefficients
% testStat_reverse_delta, pval_reverse_delta = Wald statistics based on the reverse regression delta method
% -----------------------------------------------------
% written by:
% Andrea Tamoni
% a.g.tamoni@lse.ac.uk
% ? Dec 2018
%projectdir   = 'C:\Users\at1106\Box';
%if ~ismember(fullfile(projectdir,'\Backup\Desktop\SW\MyMatLib\MagnusNeudeckerMatLib'), strsplit(path, pathsep))
%     addpath(fullfile(projectdir,'\Backup\Desktop\SW\MyMatLib\MagnusNeudeckerMatLib'))
%end
% if ~ismember('D:\Backup\Matlab\MFE Toolbox\MFEToolbox\utility', strsplit(path, pathsep))
%      addpath('D:\Backup\Matlab\MFE Toolbox\MFEToolbox\utility');
% end
if nargin<4; testWeights_regs = NaN; end
T     =    size(y,1);
% y_bar = nanmean(y,1);          % sample mean of returns over the full sample
  y_bar = nanmean(y(h+1:end,1)); % sample mean of returns - I follow the implementation of Bauer and Hamilton (RFS, 2018)
  %       nanmean eturns the sample mean of X, treating NaNs as missing values
p     = size(x,2);    % # of right hand variable data 
%-------------------------- Forward regression ---------------------------%
y_h = chgfreq(y, h, 1, 0);
FRW_REGRESSAND_REGRESSORS = [y_h(h+1:end) x(1:end-h,:)];
OKforFRWReg = isfinite(FRW_REGRESSAND_REGRESSORS(:,1)) & isfinite(FRW_REGRESSAND_REGRESSORS(:,2));
% regressions 
beta_h_frw = [ones(sum(OKforFRWReg,1),1) FRW_REGRESSAND_REGRESSORS(OKforFRWReg,2:end)]\[FRW_REGRESSAND_REGRESSORS(OKforFRWReg,1)]; 

%% - Wald stat for hypothesis \Beta_h=0 using Hodrick standard errors 1B -%

dim_test = size(testWeights_regs, 2); 

% 
% average lagged regressors over months t-(h-1) to t.  
%
AvgRegressors = [NaN*zeros(h-1,p); zeros(T-(h-1), p)];
for i = 0:h-1
  AvgRegressors(h:end,:) = AvgRegressors(h:end,:) + x((1+i):(end-(h-1)+i),:);
end
% AvgRegressors = AvgRegressors/h;
  lagAvgRegressors= [NaN*zeros(1,p); AvgRegressors(1:(end-1),:)            ]; 
  lagRegressorsEQ1= [NaN*zeros(1,p);             x(1: end-h ,:); NaN(h-1,p)]; % I follow the implementation of Bauer and Hamilton (RFS, 2018)
% lagRegressorsEQ1= [NaN*zeros(1,p);             x(1: end-1 ,:)            ]; 

X_tilde_reverse = [ones(T,1)*h lagAvgRegressors]; % you need to sum the constant as well !!!
X_tilde         = [ones(T,1)   lagRegressorsEQ1];

OKforReg    = isfinite( lagAvgRegressors(:,1));          % Essentialy it should be h+1,...,T
OKforRegEQ1 = isfinite( lagRegressorsEQ1(:,1));
T_eff       = size(     lagAvgRegressors(OKforReg,:),1); % T-h
  
  V_xx_h      = (1/T_eff) * detrend(lagAvgRegressors(OKforReg   ,:),0)' * detrend(lagAvgRegressors(OKforReg   ,:),0); V_xx_h = (V_xx_h + V_xx_h')/2;
  V_xx        = (1/T_eff) * detrend(lagRegressorsEQ1(OKforRegEQ1,:),0)' * detrend(lagRegressorsEQ1(OKforRegEQ1,:),0); V_xx   = (V_xx   + V_xx'  )/2; % V_xx = V_xx*T_eff/(T_eff-1); == cov(x(1:end-h,:))
% XprimeX_inv =  inv(X_tilde(OKforRegEQ1,:)'*X_tilde(OKforRegEQ1,:)); 
  XprimeX_inv =     (X_tilde(OKforRegEQ1,:)'*X_tilde(OKforRegEQ1,:))\eye(size(X_tilde(OKforRegEQ1,:),2),size(X_tilde(OKforRegEQ1,:),2));

  moments_Hodrick = repmat((y-y_bar),1,p+1).*X_tilde_reverse; % it is w_{t+1} in Wei and Wright (2013) notation
  W = (1/T_eff)*(moments_Hodrick(OKforReg,:))'*moments_Hodrick(OKforReg,:);
% ------------------------------------------------------------------------%  
% EQUIVALENT TO ...
% errt1t = y-y_bar;
% rhvhodrick92 = [ones(T,1) x];
% inner = 0;
%     for tt=h+1:T 
%         wkt= errt1t(tt,:)*sum(rhvhodrick92(tt-h:tt-1,:),1);
%         inner = inner + wkt'*wkt;
%     end  
%     inner = inner/T_eff;
% # CHECK [W-inner]
% ------------------------------------------------------------------------%

  beta_vcv_Hodrick = T_eff * (XprimeX_inv*W*XprimeX_inv);
  sebv_Hodrick = sqrt(diag(beta_vcv_Hodrick));
  
% p-value of a Wald test 
if ~isnan(testWeights_regs)
    tmp = beta_h_frw' * testWeights_regs; % size(testWeights_regs,1)=p+1,p is number of regressors
    testStat_Hodrick = tmp * inv(testWeights_regs' * beta_vcv_Hodrick * testWeights_regs) * tmp';
        pval_Hodrick = 1.0 - chi2cdf(testStat_Hodrick, dim_test); 
else
    testStat_Hodrick = NaN;
        pval_Hodrick = NaN;
end
  
%% ----------------- reverse regression Wald statistic -------------------%
[gamma_h, ~, resids] = regress(y(OKforReg,:), X_tilde_reverse(OKforReg,:)); 
% #CHECK : [inv(V_xx)*V_xx_h*gamma_h(2:end) beta_h_frw(2:end)]


XprimeX_inv_reverse =     (X_tilde_reverse(OKforReg,:)'*X_tilde_reverse(OKforReg,:))\eye(size(X_tilde_reverse(OKforReg,:),2),size(X_tilde_reverse(OKforReg,:),2));

 moments = repmat(resids, 1, p+1) .* X_tilde_reverse(OKforReg,:);
%
% Estimate of covariance matrix of contemporaneous moments.
%
S = (1/T_eff) * (moments' * moments); 
beta_vcv_reverse = T_eff * (XprimeX_inv_reverse * S * XprimeX_inv_reverse); 
sebv_reverse     = sqrt(diag(beta_vcv_reverse));
% p-value of a Wald test 
if ~isnan(testWeights_regs)
    tmp = gamma_h' * testWeights_regs; % size(testWeights_regs,1)=p+1,p is number of regressors
    testStat_reverse = tmp * inv(testWeights_regs' * beta_vcv_reverse * testWeights_regs) * tmp';
        pval_reverse = 1.0 - chi2cdf(testStat_reverse, dim_test); 
else
    testStat_reverse = NaN;
        pval_reverse = NaN;
end
    
%% ----- Wald statistic based on the reverse regression delta method -----%
theta_1     = ((1/T_eff) *(y(OKforReg,:)-y_bar)'*detrend(X_tilde_reverse(OKforReg,2:end),0))';
theta_2     =  V_xx; 
theta_2_inv =  theta_2\eye(size(V_xx));
beta_h_reverse  =  theta_2_inv*theta_1; beta_h_reverse_padded = [NaN          ; beta_h_reverse];
%                                       beta_h_reverse_padded = [beta_h_frw(1); beta_h_reverse];
% #CHECK : [inv(V_xx)*V_xx_h*gamma_h(2:end) inv(theta_2)*theta_1] 
%          [inv(V_xx)*V_xx_h*gamma_h(2:end)  theta_2_inv*theta_1] 
% theta = ([theta_1',vech(theta_2)']');

D_p = duplication(p);
D_beta_d_theta = [theta_2_inv -kron((theta_1'*theta_2_inv),theta_2_inv)*D_p];

% ------------------------------------------------------------------------%
ct = 0;
e = [];
for i = 1:p
  for j = i:p
      ct = ct + 1;
      e1 = detrend(X_tilde(OKforRegEQ1,i+1),0).*detrend(X_tilde(OKforRegEQ1,j+1),0); % I follow the implementation of Bauer and Hamilton (RFS, 2018)
%     e1 = detrend(X_tilde(OKforReg   ,i+1),0).*detrend(X_tilde(OKforReg   ,j+1),0); 
      e = [e e1];
  end
end
clear e1 i j 
% % EQUIVALENT TO CODE FROM Bauer and Hamilton (RFS, 2018)
% xbar = mean(x(1:T-h,:));
% g2t  = NaN(T-h,p*(p+1)/2);
% for tt=1:T-h
%     xxp = (x(tt,:)-xbar)'*(x(tt,:)-xbar);
%     g2t(tt,:) = vech(xxp)';
% end
% pp=1,...,p*(p+1)/2; plot([e(:,pp) g2t(:,pp) e(:,pp)-g2t(:,pp)])
% ------------------------------------------------------------------------%
% Newey-West covariance with h lags
DATA =[repmat(y(OKforReg,:)-y_bar,1,p).*detrend(X_tilde_reverse(OKforReg,2:end),0) e];
%-------------------------------------------------------------------------%
% [V] = covnw(DATA,h,0);
%        should the covariance matrix estimate take out sample means? I.e.
% [V] = covnw(DATA,h,1);
%  V = V/T_eff;
%-------------------------------------------------------------------------%
V_NW = long_run_variance(DATA,h);
S0   = V_NW/T_eff;
%-------------------------------------------------------------------------%
beta_vcv_reverse_delta = (D_beta_d_theta*S0*D_beta_d_theta'); 
sebv_reverse_delta = sqrt(diag(beta_vcv_reverse_delta)); sebv_reverse_delta_padded = [NaN            ; sebv_reverse_delta];
%                                                        sebv_reverse_delta_padded = [sebv_Hodrick(1); sebv_reverse_delta];

t_h_reverse_delta=beta_h_reverse./sebv_reverse_delta; 
df=T-h-p-1;
p_h_reverse_delta=(1-tcdf(abs(t_h_reverse_delta),df))*2;


% p-value of a Wald test 
if ~isnan(testWeights_regs)
    tmp = beta_h_reverse' * testWeights_regs(2:end,:);% size(testWeights_regs,1)=p+1,p is number of regressors
    testStat_reverse_delta = tmp * inv(testWeights_regs(2:end,:)'*beta_vcv_reverse_delta*testWeights_regs(2:end,:)) * tmp';
        pval_reverse_delta = 1.0 - chi2cdf(testStat_reverse_delta, dim_test-1); 
else
    testStat_reverse_delta = NaN;
        pval_reverse_delta = NaN;
end
end

