%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     CER gains with different risk aversion parameters   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data

load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
% 1978M9-1978M10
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

%% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

%% NW vs. EH
TABLE_NW_EH=nan(2,4,9); % CER gains and p-value, four maturities, risk aversion parameter range from 2 to 9

for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

for risk_aversion=2:10

    % Performing asset allocation
    [avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

    TABLE_NW_EH(1,:,risk_aversion-1) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

    % Computing time-series of realized utility
    realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

    % Computing Diebold-Mariano p-values against without NS utility benchmark
    [~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
    TABLE_NW_EH(2,:,risk_aversion-1) = pDM;

end

%% PC+NW vs. PC
TABLE_PCNW_PC=nan(2,4,9); % CER gains and p-value, four maturities, risk aversion parameter range from 2 to 9

for_all = [Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW]/100;

for risk_aversion=2:10

    % Performing asset allocation
    [avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

    TABLE_PCNW_PC(1,:,risk_aversion-1) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

    % Computing time-series of realized utility
    realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

    % Computing Diebold-Mariano p-values against without NS utility benchmark
    [~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
    TABLE_PCNW_PC(2,:,risk_aversion-1) = pDM;

end
%% Save results: ANE vs. EH

TABLE = nan(2*9,4);
for i=1:9
    TABLE(2*(i-1)+1:2*i,:) = TABLE_NW_EH(:,:,i);
end


[~, cols] = size(TABLE);
cellTable = num2cell(TABLE);
rowsToProcess = [2, 4, 6, 8, 10, 12, 14, 16, 18];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable(1:2,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C4');
writecell(cellTable(3:4,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C6');
writecell(cellTable(5:6,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C8');
writecell(cellTable(7:8,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C10');
writecell(cellTable(9:10,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C12');
writecell(cellTable(11:12,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C14');
writecell(cellTable(13:14,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C16');
writecell(cellTable(15:16,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C18');
writecell(cellTable(17:18,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'C20');

%% Save results: PCs+ANE vs. PCs

TABLE = nan(2*9,4);
for i=1:9
    TABLE(2*(i-1)+1:2*i,:) = TABLE_PCNW_PC(:,:,i);
end

[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = [2, 4, 6, 8, 10, 12, 14, 16, 18];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable(1:2,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H4');
writecell(cellTable(3:4,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H6');
writecell(cellTable(5:6,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H8');
writecell(cellTable(7:8,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H10');
writecell(cellTable(9:10,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H12');
writecell(cellTable(11:12,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H14');
writecell(cellTable(13:14,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H16');
writecell(cellTable(15:16,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H18');
writecell(cellTable(17:18,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B9', 'Range', 'H20');