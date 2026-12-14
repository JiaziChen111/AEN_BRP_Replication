%% US (LW): 1961M6-2019M10, Insample predictive regressions, Panel A
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");
%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);
data_all.h1.PC3_std = data_all.h1.PC3_std([1:207,210:end],:);

data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
data_all.h12.PC3_std = data_all.h12.PC3_std([1:207,210:end],:);
data_all.h12.PC3_std_all = data_all.h12.PC3_std_all([1:207,210:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
pai = nan(N,size(y_temp,2));

for i = 1:size(y_temp,2)
    
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-1: 1961M6-2017M10;  rx_t,n: 1961M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n,i) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai(:,i)),1), pai(:,i)]);
        nw_pls(t,i) = beta_temp(end);
    end
end


%% 1986M1-2023M9    12-month holding period
% Wei and Wright(2013,JAE): Reverse Regression Delta Method 

% (1) PLS
nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));

clc
[tat_h12_2y_nw]=lin_reg_RRDM(nw_std_h12(:,2),data_all.h12.returns(:,2)*12/12,...
    nw_std_h12_all(:,2),[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_nw]=lin_reg_RRDM(nw_std_h12(:,3),data_all.h12.returns(:,3)*12/12,...
    nw_std_h12_all(:,3),[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_nw]=lin_reg_RRDM(nw_std_h12(:,4),data_all.h12.returns(:,4)*12/12,...
    nw_std_h12_all(:,4),[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_nw]=lin_reg_RRDM(nw_std_h12(:,5),data_all.h12.returns(:,5)*12/12,...
    nw_std_h12_all(:,5),[NaN;data_all.h1.returns(:,6)],12); % 5Y

% (2) PCA
[~,score_pca,~] = pca(data_nw(1:end-12,2:end-2));
[~,score_pca_all,~] = pca(data_nw(:,2:end-2));
nw_std_h12_pca=zscore(score_pca(:,1));
nw_std_h12_all_pca=zscore(score_pca_all(:,1));


clc
[tat_h12_2y_nw_pca]=lin_reg_RRDM(nw_std_h12_pca,data_all.h12.returns(:,2)*12/12,...
    nw_std_h12_all_pca,[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_nw_pca]=lin_reg_RRDM(nw_std_h12_pca,data_all.h12.returns(:,3)*12/12,...
    nw_std_h12_all_pca,[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_nw_pca]=lin_reg_RRDM(nw_std_h12_pca,data_all.h12.returns(:,4)*12/12,...
    nw_std_h12_all_pca,[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_nw_pca]=lin_reg_RRDM(nw_std_h12_pca,data_all.h12.returns(:,5)*12/12,...
    nw_std_h12_all_pca,[NaN;data_all.h1.returns(:,6)],12); % 5Y


% (3) EW
nw_std_h12_ew=zscore(mean(data_nw(1:end-12,2:end-2),2));
nw_std_h12_all_ew=zscore(mean(data_nw(:,2:end-2),2));


clc
[tat_h12_2y_nw_ew]=lin_reg_RRDM(nw_std_h12_ew,data_all.h12.returns(:,2)*12/12,...
    nw_std_h12_all_ew,[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_nw_ew]=lin_reg_RRDM(nw_std_h12_ew,data_all.h12.returns(:,3)*12/12,...
    nw_std_h12_all_ew,[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_nw_ew]=lin_reg_RRDM(nw_std_h12_ew,data_all.h12.returns(:,4)*12/12,...
    nw_std_h12_all_ew,[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_nw_ew]=lin_reg_RRDM(nw_std_h12_ew,data_all.h12.returns(:,5)*12/12,...
    nw_std_h12_all_ew,[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE = nan(3,15);
TABLE(:,1)=[tat_h12_2y_nw(1,1:2)';tat_h12_2y_nw(1,4)*100];
TABLE(:,5)=[tat_h12_3y_nw(1,1:2)';tat_h12_3y_nw(1,4)*100];
TABLE(:,9)=[tat_h12_4y_nw(1,1:2)';tat_h12_4y_nw(1,4)*100];
TABLE(:,13)=[tat_h12_5y_nw(1,1:2)';tat_h12_5y_nw(1,4)*100];

TABLE(:,2)=[tat_h12_2y_nw_pca(1,1:2)';tat_h12_2y_nw_pca(1,4)*100];
TABLE(:,6)=[tat_h12_3y_nw_pca(1,1:2)';tat_h12_3y_nw_pca(1,4)*100];
TABLE(:,10)=[tat_h12_4y_nw_pca(1,1:2)';tat_h12_4y_nw_pca(1,4)*100];
TABLE(:,14)=[tat_h12_5y_nw_pca(1,1:2)';tat_h12_5y_nw_pca(1,4)*100];

TABLE(:,3)=[tat_h12_2y_nw_ew(1,1:2)';tat_h12_2y_nw_ew(1,4)*100];
TABLE(:,7)=[tat_h12_3y_nw_ew(1,1:2)';tat_h12_3y_nw_ew(1,4)*100];
TABLE(:,11)=[tat_h12_4y_nw_ew(1,1:2)';tat_h12_4y_nw_ew(1,4)*100];
TABLE(:,15)=[tat_h12_5y_nw_ew(1,1:2)';tat_h12_5y_nw_ew(1,4)*100];

%% Save results
[~, cols] = size(TABLE);
cellTable = num2cell(TABLE);
rowsToProcess = 2;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['(', num2str(TABLE(rowIdx, j), '%.3f'), ')']; 
        end
    end
end


writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_11', 'Range', 'B5');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                     Out-of-sample forecast:  PCA                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: NW
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
dates=data_LW(:,1);
yields = data_LW(:,2:61);
mats = (1:60)';
     
annMats = mats/12;

% risk-free rates
rf12 = yields(1:end-12,mats==12);

T = length(yields(:,1));

regrVar=[];

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


vecn = (24:12:60)'; % n = 24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_12 = ismember(mats,vecn-12);


regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    

% 1978M9-1978M10
regrVar.h12.returns = regrVar.h12.returns([1:207,210:end],:);
%% NW forecast
for_nw_pca = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
      
     [~,nw_t_pca,~] = pca(nw_t);
     nw_med= zscore(nw_t_pca(:,1));


      for m=1:4
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-h,1),1,'Skip',1);
          for_nw_pca(i,m) = [1,nw_med(end,1)]*bnw_m;
      end
  
end
%% Save the results
Rec_NWPCA_1990M12_h12_US_LW=for_nw_pca;
save('.\forecast_results\Rec_NWPCA_1990M12_h12_US_LW','Rec_NWPCA_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Out-of-sample forecast: EW                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: NW
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
dates=data_LW(:,1);
yields = data_LW(:,2:61);
mats = (1:60)';
     
annMats = mats/12;

% risk-free rates
rf12 = yields(1:end-12,mats==12);

T = length(yields(:,1));

regrVar=[];

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


vecn = (24:12:60)'; % n = 24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_12 = ismember(mats,vecn-12);


regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    

% 1978M9-1978M10
regrVar.h12.returns = regrVar.h12.returns([1:207,210:end],:);
%% NW forecast
for_nw_ew = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
      
     nw_t_ew = mean(nw_t,2);
     nw_med= zscore(nw_t_ew);


      for m=1:4
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-h,1),1,'Skip',1);
          for_nw_ew(i,m) = [1,nw_med(end,1)]*bnw_m;
      end
  
end
%% Save the results
Rec_NWEW_1990M12_h12_US_LW=for_nw_ew;
save('.\forecast_results\Rec_NWEW_1990M12_h12_US_LW','Rec_NWEW_1990M12_h12_US_LW');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%          R_{OOS}^{2}, Panle B
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_NWPCA_1990M12_h12_US_LW.mat
load Rec_NWEW_1990M12_h12_US_LW.mat

%% R_{OOS}^{2}, CW-test
[CWt_nw_eh,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');

[CWt_nwpca_eh,CWp_nwpca_eh,Roos_nwpca_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NWPCA_1990M12_h12_US_LW,'CW');

[CWt_nwew_eh,CWp_nwew_eh,Roos_nwew_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NWEW_1990M12_h12_US_LW,'CW');


TABLE = nan(2,15);
TABLE(1,1) = Roos_nw_eh(1,1); TABLE(1,5) = Roos_nw_eh(1,2);
TABLE(1,9) = Roos_nw_eh(1,3); TABLE(1,13) = Roos_nw_eh(1,4);

TABLE(2,1) = CWp_nw_eh(1,1); TABLE(2,5) = CWp_nw_eh(1,2);
TABLE(2,9) = CWp_nw_eh(1,3); TABLE(2,13) = CWp_nw_eh(1,4);

TABLE(1,2) = Roos_nwpca_eh(1,1); TABLE(1,6) = Roos_nwpca_eh(1,2);
TABLE(1,10) = Roos_nwpca_eh(1,3); TABLE(1,14) = Roos_nwpca_eh(1,4);

TABLE(2,2) = CWp_nwpca_eh(1,1); TABLE(2,6) = CWp_nwpca_eh(1,2);
TABLE(2,10) = CWp_nwpca_eh(1,3); TABLE(2,14) = CWp_nwpca_eh(1,4);

TABLE(1,3) = Roos_nwew_eh(1,1); TABLE(1,7) = Roos_nwew_eh(1,2);
TABLE(1,11) = Roos_nwew_eh(1,3); TABLE(1,15) = Roos_nwew_eh(1,4);

TABLE(2,3) = CWp_nwew_eh(1,1); TABLE(2,7) = CWp_nwew_eh(1,2);
TABLE(2,11) = CWp_nwew_eh(1,3); TABLE(2,15) = CWp_nwew_eh(1,4);

%% Save results
[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = 2;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet','Table_11', 'Range', 'B9');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%        CER gains,  Panle B
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data

load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
% 1978M9-1978M10, narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
rx_all = data_all.h12.returns; % 1962M6-2019M10, 2Y,3Y,4Y,5Y

% Bond yield

data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);
mats = (1:60)';

% Riskfree rates  
risk_free = yields(1:end-12,mats==12); % 1961M6-2018M10

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_NWPCA_1990M12_h12_US_LW.mat
load Rec_NWEW_1990M12_h12_US_LW.mat
%%  Hyper-parameter
TABLE = nan(2,15);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120);
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)
%% NW_PLS vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
cer_nw_eh = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;


% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
p_nw_eh = pDM;

%% NW_PCA vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NWPCA_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
cer_nwpca_eh = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;


% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
p_nwpca_eh = pDM;

%% NWEW vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NWEW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
cer_nwew_eh = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;


% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
p_nwew_eh = pDM;
%% Save results
TABLE(1,1) = cer_nw_eh(1,1); TABLE(1,5) = cer_nw_eh(1,2);
TABLE(1,9) = cer_nw_eh(1,3); TABLE(1,13) = cer_nw_eh(1,4);

TABLE(2,1) = p_nw_eh(1,1); TABLE(2,5) = p_nw_eh(1,2);
TABLE(2,9) = p_nw_eh(1,3); TABLE(2,13) = p_nw_eh(1,4);

TABLE(1,2) = cer_nwpca_eh(1,1); TABLE(1,6) = cer_nwpca_eh(1,2);
TABLE(1,10) = cer_nwpca_eh(1,3); TABLE(1,14) = cer_nwpca_eh(1,4);

TABLE(2,2) = p_nwpca_eh(1,1); TABLE(2,6) = p_nwpca_eh(1,2);
TABLE(2,10) = p_nwpca_eh(1,3); TABLE(2,14) = p_nwpca_eh(1,4);

TABLE(1,3) = cer_nwew_eh(1,1); TABLE(1,7) = cer_nwew_eh(1,2);
TABLE(1,11) = cer_nwew_eh(1,3); TABLE(1,15) = cer_nwew_eh(1,4);

TABLE(2,3) = p_nwew_eh(1,1); TABLE(2,7) = p_nwew_eh(1,2);
TABLE(2,11) = p_nwew_eh(1,3); TABLE(2,15) = p_nwew_eh(1,4);


[rows, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = 2;


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']'];
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet','Table_11', 'Range', 'B11');