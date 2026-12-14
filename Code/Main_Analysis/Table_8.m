%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  Corr(DCSPE, CFNAI)      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW.mat
load Rec_FB_1990M12_h12_US_LW.mat
load Rec_FB_NW_1990M12_h12_US_LW.mat
load Rec_CP_1990M12_h12_US_LW.mat
load Rec_CP_NW_1990M12_h12_US_LW.mat
load Rec_LN_1990M12_h12_US_LW.mat
load Rec_LN_NW_1990M12_h12_US_LW.mat
load Rec_CPo_1990M12_h12_US_LW.mat
load Rec_CPo_NW_1990M12_h12_US_LW.mat
load Rec_DRF_1990M12_h12_US_LW.mat
load Rec_DRF_NW_1990M12_h12_US_LW.mat
load Rec_EPU_1990M12_h12_US_LW.mat
load Rec_EPU_NW_1990M12_h12_US_LW.mat
load Rec_IS_1990M12_h12_US_LW.mat
load Rec_IS_NW_1990M12_h12_US_LW.mat
%% DCSPE
dcspe_eh_nw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW);

dcspe_pc_pcnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW);

dcspe_fb_fbnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_FB_1990M12_h12_US_LW,Rec_FB_NW_1990M12_h12_US_LW);

dcspe_cp_cpnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_CP_1990M12_h12_US_LW,Rec_CP_NW_1990M12_h12_US_LW);

dcspe_ln_lnnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_LN_1990M12_h12_US_LW,Rec_LN_NW_1990M12_h12_US_LW);

dcspe_cpo_cponw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_CPo_1990M12_h12_US_LW,Rec_CPo_NW_1990M12_h12_US_LW);

dcspe_drf_drfnw = DCSPE(Rec_Actual_1990M12_h12_US_LW([1:25,27:301],:),Rec_DRF_1990M12_h12_US_LW,Rec_DRF_NW_1990M12_h12_US_LW);

dcspe_epu_epunw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_EPU_1990M12_h12_US_LW,Rec_EPU_NW_1990M12_h12_US_LW);

dcspe_is_isnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_IS_1990M12_h12_US_LW,Rec_IS_NW_1990M12_h12_US_LW);
%% contemporaneous correlations between relative portfolio performance and the real economy (CFNAI)
data_cfnai=readmatrix('cfnai-realtime-3-xlsx.xlsx','Sheet','cfnai_realtime','Range','T287:T633'); % 1990M12-2019M10
TABLE_cfnai = nan(9,4);
TABLE_cfnai(1,:) = corr(data_cfnai,dcspe_eh_nw)*100;
TABLE_cfnai(2,:) = corr(data_cfnai,dcspe_pc_pcnw)*100;
TABLE_cfnai(3,:) = corr(data_cfnai,dcspe_fb_fbnw)*100;
TABLE_cfnai(4,:) = corr(data_cfnai,dcspe_cp_cpnw)*100;
TABLE_cfnai(5,:) = corr(data_cfnai,dcspe_ln_lnnw)*100;
TABLE_cfnai(6,:) = corr(data_cfnai,dcspe_cpo_cponw)*100;
TABLE_cfnai(7,:) = corr(data_cfnai([1:25,27:301]),dcspe_drf_drfnw)*100;
TABLE_cfnai(8,:) = corr(data_cfnai,dcspe_epu_epunw)*100;
TABLE_cfnai(9,:) = corr(data_cfnai,dcspe_is_isnw)*100;

writematrix(TABLE_cfnai, 'Main_Results.xlsx', 'Sheet', 'Table_8', 'Range', 'B4');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%   Corr(DCRU,CFNAI)    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
% 1978M9-1978M10, Narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
rx_all = data_all.h12.returns; % 1962M6-2019M10, 2Y,3Y,4Y,5Y
rx_all_drf = data_all.h12.returns([1:207,210:355,357:end],:);

% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);
mats = (1:60)';

%Riskfree rates  
risk_free = yields(1:end-12,mats==12); % 1961M6-2018M10
risk_free_drf = risk_free([343:367,369:643],1);

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW.mat
load Rec_FB_1990M12_h12_US_LW.mat
load Rec_FB_NW_1990M12_h12_US_LW.mat
load Rec_CP_1990M12_h12_US_LW.mat
load Rec_CP_NW_1990M12_h12_US_LW.mat
load Rec_LN_1990M12_h12_US_LW.mat
load Rec_LN_NW_1990M12_h12_US_LW.mat
load Rec_CPo_1990M12_h12_US_LW.mat
load Rec_CPo_NW_1990M12_h12_US_LW.mat
load Rec_DRF_1990M12_h12_US_LW.mat
load Rec_DRF_NW_1990M12_h12_US_LW.mat
load Rec_EPU_1990M12_h12_US_LW.mat
load Rec_EPU_NW_1990M12_h12_US_LW.mat
load Rec_IS_1990M12_h12_US_LW.mat
load Rec_IS_NW_1990M12_h12_US_LW.mat
%%  Hyper-parameters

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% AEN vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_eh_nw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% PC+AEN vs. PC
for_all = [Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_pc_pcnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% FB+AEN vs. FB
for_all = [Rec_FB_1990M12_h12_US_LW,Rec_FB_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;
dcru_fb_fbnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% CP+AEN vs. CP
for_all = [Rec_CP_1990M12_h12_US_LW,Rec_CP_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_cp_cpnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% LN+AEN vs. LN
for_all = [Rec_LN_1990M12_h12_US_LW,Rec_LN_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_ln_lnnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% CPo+AEN vs. CPo
for_all = [Rec_CPo_1990M12_h12_US_LW,Rec_CPo_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_cpo_cponw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% DRF+AEN vs. DRF
for_all = [Rec_DRF_1990M12_h12_US_LW,Rec_DRF_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all_drf(339:638,2:end),1,2)/100,risk_free_drf/100,for_all,repmat(frcst_vol([1:25,27:301],:),1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),300,1)).^2;

dcru_drf_drfnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% EPU+AEN vs. EPU (1990M12-2019M10)
for_all = [Rec_EPU_1990M12_h12_US_LW,Rec_EPU_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_epu_epunw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

%% IS+AEN vs. IS
for_all = [Rec_IS_1990M12_h12_US_LW,Rec_IS_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_ispls_isplsnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));


%% contemporaneous correlations between relative portfolio performance and the real economy (CFNAI)
data_cfnai=readmatrix('cfnai-realtime-3-xlsx.xlsx','Sheet','cfnai_realtime','Range','T287:T633'); % 1990M12-2019M10
TABLE_cfnai = nan(9,4);
TABLE_cfnai(1,:) = corr(data_cfnai,dcru_eh_nw)*100;
TABLE_cfnai(2,:) = corr(data_cfnai,dcru_pc_pcnw)*100;
TABLE_cfnai(3,:) = corr(data_cfnai,dcru_fb_fbnw)*100;
TABLE_cfnai(4,:) = corr(data_cfnai,dcru_cp_cpnw)*100;
TABLE_cfnai(5,:) = corr(data_cfnai,dcru_ln_lnnw)*100;
TABLE_cfnai(6,:) = corr(data_cfnai,dcru_cpo_cponw)*100;
TABLE_cfnai(7,:) = corr(data_cfnai([1:25,27:301]),dcru_drf_drfnw)*100;
TABLE_cfnai(8,:) = corr(data_cfnai,dcru_epu_epunw)*100;
TABLE_cfnai(9,:) = corr(data_cfnai,dcru_ispls_isplsnw)*100;

writematrix(TABLE_cfnai, 'Main_Results.xlsx', 'Sheet', 'Table_8', 'Range', 'B14');
