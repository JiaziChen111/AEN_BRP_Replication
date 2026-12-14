%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%        Transaction cost: 20 bps 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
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
rx_all_drf = data_all.h12.returns([1:207,210:355,357:end],:);

% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);
mats = (1:60)';

% Riskfree rates  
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

%%  Hyper-parameter
TABLE = nan(9*2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% NW vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without ANE utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(2,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(1,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(1,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% PC+NW vs. PC
for_all = [Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(3,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_pc_pcnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(4,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(2,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(2,:) = turnover_ave(5:end)./turnover_ave(1:4);
%% FB+NW vs. FB
for_all = [Rec_FB_1990M12_h12_US_LW,Rec_FB_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(5,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_fb_fbnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(6,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(3,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(3,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% CP+NW vs. CP
for_all = [Rec_CP_1990M12_h12_US_LW,Rec_CP_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(7,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_cp_cpnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(8,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(4,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(4,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% LN+NW vs. LN
for_all = [Rec_LN_1990M12_h12_US_LW,Rec_LN_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(9,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_ln_lnnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(10,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(5,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(5,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% CPo+NW vs. CPo
for_all = [Rec_CPo_1990M12_h12_US_LW,Rec_CPo_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(11,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_cpo_cponw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(12,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(6,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(6,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% DRF+NW vs. DRF
for_all = [Rec_DRF_1990M12_h12_US_LW,Rec_DRF_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all_drf(339:638,2:end),1,2)/100,risk_free_drf/100,for_all,repmat(frcst_vol([1:25,27:301],:),1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(13,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),300,1)).^2;

dcru_drf_drfnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(14,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(7,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(7,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% EPU+NW vs. EPU (1990M12-2019M10)
for_all = [Rec_EPU_1990M12_h12_US_LW,Rec_EPU_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(15,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_epu_epunw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(16,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(8,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(8,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% ISPLS+NW vs. ISPLS
for_all = [Rec_IS_1990M12_h12_US_LW,Rec_IS_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,sharperatio,~,~,portfolio_ret,turnover] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2],20);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(17,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_ispls_isplsnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)));

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(18,:) = pDM;

% Ratio of Sharpe ratio: 
TABLE_Sharpe(9,:)=sharperatio(5:end)./sharperatio(1:4);

% Turnover
turnover_ave = mean(turnover);
TABLE_Turnover(9,:) = turnover_ave(5:end)./turnover_ave(1:4);

%% Save results
TABLE_save = TABLE;

[rows, cols] = size(TABLE_save);
cellTable = num2cell(TABLE_save); 
rowsToProcess = [2, 4,6,8,10,12,14,16,18];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_save(rowIdx, j))
            cellTable{rowIdx, j} = ['[', num2str(TABLE_save(rowIdx, j), '%.3f'), ']'];
        end
    end
end

% Table_B2
writecell(cellTable, 'Appendix_Results.xlsx', 'Sheet', 'Table_B2', 'Range', 'B3');

% Table_B3
writematrix(TABLE_Turnover, 'Appendix_Results.xlsx', 'Sheet', 'Table_B3', 'Range', 'B4');
writematrix(TABLE_Sharpe, 'Appendix_Results.xlsx', 'Sheet', 'Table_B3', 'Range', 'B14');
