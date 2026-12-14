%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% In-sample predictive regressions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% US (LW): 1961M6-2019M10, Insample predictive regressions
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

T = size(data_nw,1);
h = 1; % 1-month holding/investing horizon
y_temp = data_all.h1.returns(:,3:6);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T-h,size(y_temp,2)); % 
nw_t = data_nw(1:T-h,2:end-2); % 1961M6-2019M9, 16 individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-1: 1961M6-2019M8;  rx_t,n: 1961M7-2019M9
        beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T-h
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end

%% 1961M6-2019M10    1-month holding period, In-sample predictive regressions
nw_std_h1 = zscore(nw_pls);

%  AEN only
[tat_h1_2y_nw]=lin_reg(nw_std_h1(:,2),data_all.h1.returns(:,3)*12/1,1); % 2Y
[tat_h1_3y_nw]=lin_reg(nw_std_h1(:,3),data_all.h1.returns(:,4)*12/1,1); % 3Y
[tat_h1_4y_nw]=lin_reg(nw_std_h1(:,4),data_all.h1.returns(:,5)*12/1,1); % 4Y
[tat_h1_5y_nw]=lin_reg(nw_std_h1(:,5),data_all.h1.returns(:,6)*12/1,1); % 5Y

TABLE_SAVE = nan(3,4);
TABLE_SAVE(:,1) = [tat_h1_2y_nw(1,1:2)';tat_h1_2y_nw(1,4)*100];
TABLE_SAVE(:,2) = [tat_h1_3y_nw(1,1:2)';tat_h1_3y_nw(1,4)*100];
TABLE_SAVE(:,3) = [tat_h1_4y_nw(1,1:2)';tat_h1_4y_nw(1,4)*100];
TABLE_SAVE(:,4) = [tat_h1_5y_nw(1,1:2)';tat_h1_5y_nw(1,4)*100];

%% Save results (Panel A, h=1)
[~, cols] = size(TABLE_SAVE);
cellTable_h1_save = num2cell(TABLE_SAVE); 
rowsToProcess = 2;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_SAVE(rowIdx, j)) 
            cellTable_h1_save{rowIdx, j} = ['(', num2str(TABLE_SAVE(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_h1_save, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C4');

%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h3.returns = data_all.h3.returns([1:207,210:end],:);
data_all.h3.PC3_std = data_all.h3.PC3_std([1:207,210:end],:);
data_all.h3.PC3_std_all = data_all.h3.PC3_std_all([1:207,210:end],:);

T = size(data_nw,1);
h = 3; % 3-month holding/investing horizon
y_temp = data_all.h3.returns(:,3:6);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-3: 1961M6-2019M4;  rx_t,n: 1961M9-2019M7
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end

%% 1961M7-2019M7    3-month holding period  In-sample predictive regressions
% Wei and Wright(2013,JAE): Reverse Regression Delta Method 

nw_std_h3=zscore(nw_pls(1:end-3,:));
nw_std_h3_all=zscore(nw_pls(1:end,:));

% AEN only
clc
[tat_h3_1y_nw]=lin_reg_RRDM(nw_std_h3(:,1),data_all.h3.returns(:,2)*12/3,...
    nw_std_h3_all(:,1),[NaN;data_all.h1.returns(:,2)],3); % 1Y
[tat_h3_2y_nw]=lin_reg_RRDM(nw_std_h3(:,2),data_all.h3.returns(:,3)*12/3,...
    nw_std_h3_all(:,2),[NaN;data_all.h1.returns(:,3)],3); % 2Y
[tat_h3_3y_nw]=lin_reg_RRDM(nw_std_h3(:,3),data_all.h3.returns(:,4)*12/3,...
    nw_std_h3_all(:,3),[NaN;data_all.h1.returns(:,4)],3); % 3Y
[tat_h3_4y_nw]=lin_reg_RRDM(nw_std_h3(:,4),data_all.h3.returns(:,5)*12/3,...
    nw_std_h3_all(:,4),[NaN;data_all.h1.returns(:,5)],3); % 4Y
[tat_h3_5y_nw]=lin_reg_RRDM(nw_std_h3(:,5),data_all.h3.returns(:,6)*12/3,...
    nw_std_h3_all(:,5),[NaN;data_all.h1.returns(:,6)],3); % 5Y


TABLE_SAVE = nan(3,4);
TABLE_SAVE(:,1) = [tat_h3_2y_nw(1,1:2)';tat_h3_2y_nw(1,4)*100];
TABLE_SAVE(:,2) = [tat_h3_3y_nw(1,1:2)';tat_h3_3y_nw(1,4)*100];
TABLE_SAVE(:,3) = [tat_h3_4y_nw(1,1:2)';tat_h3_4y_nw(1,4)*100];
TABLE_SAVE(:,4) = [tat_h3_5y_nw(1,1:2)';tat_h3_5y_nw(1,4)*100];

%% Save results (Panel C, h = 3)

[~, cols] = size(TABLE_SAVE);
cellTable_h3_save = num2cell(TABLE_SAVE); 
rowsToProcess = 2;


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_SAVE(rowIdx, j)) 
            cellTable_h3_save{rowIdx, j} = ['(', num2str(TABLE_SAVE(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_h3_save, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C13');

%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h6.returns = data_all.h6.returns([1:207,210:end],:);
data_all.h6.PC3_std = data_all.h6.PC3_std([1:207,210:end],:);
data_all.h6.PC3_std_all = data_all.h6.PC3_std_all([1:207,210:end],:);

T = size(data_nw,1);
h = 6; % 6-month holding/investing horizon
y_temp = data_all.h6.returns(:,3:6);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-6: 1961M6-2018M10;  rx_t,n: 1961M12-2019M4
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end

%% 1961M6-2019M10    6-month holding period  In-sample predictive regressions
% Wei and Wright(2013,JAE): Reverse Regression Delta Method 

nw_std_h6=zscore(nw_pls(1:end-6,:));
nw_std_h6_all=zscore(nw_pls(1:end,:));

% AEN only
clc
[tat_h6_1y_nw]=lin_reg_RRDM(nw_std_h6(:,1),data_all.h6.returns(:,2)*12/6,...
    nw_std_h6_all(:,1),[NaN;data_all.h1.returns(:,2)],6); % 1Y
[tat_h6_2y_nw]=lin_reg_RRDM(nw_std_h6(:,2),data_all.h6.returns(:,3)*12/6,...
    nw_std_h6_all(:,2),[NaN;data_all.h1.returns(:,3)],6); % 2Y
[tat_h6_3y_nw]=lin_reg_RRDM(nw_std_h6(:,3),data_all.h6.returns(:,4)*12/6,...
    nw_std_h6_all(:,3),[NaN;data_all.h1.returns(:,4)],6); % 3Y
[tat_h6_4y_nw]=lin_reg_RRDM(nw_std_h6(:,4),data_all.h6.returns(:,5)*12/6,...
    nw_std_h6_all(:,4),[NaN;data_all.h1.returns(:,5)],6); % 4Y
[tat_h6_5y_nw]=lin_reg_RRDM(nw_std_h6(:,5),data_all.h6.returns(:,6)*12/6,...
    nw_std_h6_all(:,5),[NaN;data_all.h1.returns(:,6)],6); % 5Y


TABLE_SAVE = nan(3,4);
TABLE_SAVE(:,1) = [tat_h6_2y_nw(1,1:2)';tat_h6_2y_nw(1,4)*100];
TABLE_SAVE(:,2) = [tat_h6_3y_nw(1,1:2)';tat_h6_3y_nw(1,4)*100];
TABLE_SAVE(:,3) = [tat_h6_4y_nw(1,1:2)';tat_h6_4y_nw(1,4)*100];
TABLE_SAVE(:,4) = [tat_h6_5y_nw(1,1:2)';tat_h6_5y_nw(1,4)*100];

%%  Save results (Panel E, h = 6)

[~, cols] = size(TABLE_SAVE);
cellTable_h6_save = num2cell(TABLE_SAVE); 
rowsToProcess = 2;


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_SAVE(rowIdx, j)) 
            cellTable_h6_save{rowIdx, j} = ['(', num2str(TABLE_SAVE(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_h6_save, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C22');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%    R_{OOS}^{2}, h=1, Panle B
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');

%% Load forecasting results
load Rec_Actual_1990M1_h1_US_LW.mat
load Rec_EH_1990M1_h1_US_LW.mat
load Rec_NW_1990M1_h1_US_LW.mat
%% R_{OOS}^{2}, CW test
TABLE = nan(2,4);

[~,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test_modified(Rec_Actual_1990M1_h1_US_LW,Rec_EH_1990M1_h1_US_LW,Rec_NW_1990M1_h1_US_LW,'CW',2);

%% Save results
TABLE(1,:) = Roos_nw_eh; 
TABLE(2,:) = CWp_nw_eh;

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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C8');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%    R_{OOS}^{2}, h=3, Panle D
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');

%% Load forecasting results
load Rec_Actual_1990M3_h3_US_LW.mat
load Rec_EH_1990M3_h3_US_LW.mat
load Rec_NW_1990M3_h3_US_LW.mat
%% R_{OOS}^{2}, CW-test
TABLE = nan(2,4);

[~,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test_modified(Rec_Actual_1990M3_h3_US_LW,Rec_EH_1990M3_h3_US_LW,Rec_NW_1990M3_h3_US_LW,'CW',3);

%% Save results
TABLE(1,:) = Roos_nw_eh; 
TABLE(2,:) = CWp_nw_eh;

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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C17');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%     R_{OOS}^{2}, h=3, Panle F     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
%% Load forecasting results
load Rec_Actual_1990M6_h6_US_LW.mat
load Rec_EH_1990M6_h6_US_LW.mat
load Rec_NW_1990M6_h6_US_LW.mat
%% R_{OOS}^{2}, CW-test
TABLE = nan(2,4);

[~,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test_modified(Rec_Actual_1990M6_h6_US_LW,Rec_EH_1990M6_h6_US_LW,Rec_NW_1990M6_h6_US_LW,'CW',6);

%% Save results
TABLE(1,:) = Roos_nw_eh; 
TABLE(2,:) = CWp_nw_eh;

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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C26');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%      CER gains, (h=1)   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
% 1978M9-1978M10, narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);
rx_all = data_all.h1.returns(:,[1,3:6]); % 1961M6-2019M10, 2Y,3Y,4Y,5Y

% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);

% Riskfree rates  
risk_free = yields(1:end-1,1)*1/12; % 1961M6-2019M9
%% Load forecasting results
load Rec_Actual_1990M1_h1_US_LW.mat
load Rec_EH_1990M1_h1_US_LW.mat
load Rec_NW_1990M1_h1_US_LW.mat

%%  Hyper-paramter
TABLE = nan(2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 5 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(340:end-1,:).^2;  % 1989M12-2019M9, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% NW vs. EH
for_all = [Rec_EH_1990M1_h1_US_LW,Rec_NW_1990M1_h1_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),358,1)).^2;

% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(2,:) = pDM;


%%  Save results
TABLE_save = TABLE;
[~, cols] = size(TABLE_save);
cellTable = num2cell(TABLE_save);
rowsToProcess = 2;


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_save(rowIdx, j)) 
            cellTable{rowIdx, j} = ['(', num2str(TABLE_save(rowIdx, j), '%.3f'), ')'];
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C10');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%         CER gains (h=3)   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('Data')
addpath('Results');
%% Load data

load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
% 1978M9-1978M10, narratives missing
data_all.h3.returns = data_all.h3.returns([1:207,210:end],:);
rx_all = data_all.h3.returns(:,[1,3:6]); % 1961M9-2019M10, 2Y,3Y,4Y,5Y

% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);

% Riskfree rates  
risk_free = yields(1:end-3,1)*3/12; % 1961M6-2019M7
%% Load forecasting results
load Rec_Actual_1990M3_h3_US_LW.mat
load Rec_EH_1990M3_h3_US_LW.mat
load Rec_NW_1990M3_h3_US_LW.mat
%% Hyper-parameter
TABLE = nan(2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(338:end-3,:).^2;  % 1989M12-2019M7, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% AEN vs. EH
for_all = [Rec_EH_1990M3_h3_US_LW,Rec_NW_1990M3_h3_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),356,1)).^2;

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(2,:) = pDM;

%% Save results
TABLE_save = TABLE;

[~, cols] = size(TABLE_save);
cellTable = num2cell(TABLE_save); 
rowsToProcess = 2;


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_save(rowIdx, j)) 
            cellTable{rowIdx, j} = ['(', num2str(TABLE_save(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C19');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%  CER gains (h=6)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
% 1978M9-1978M10, narratives missing
data_all.h6.returns = data_all.h6.returns([1:207,210:end],:);
rx_all = data_all.h6.returns(:,[1,3:6]); % 1961M9-2019M10, 2Y,3Y,4Y,5Y

% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);
mats = (1:60)';

% Riskfree rates  
risk_free = yields(1:end-6,1)*6/12; % 1961M6-2019M4
%% Load forecasting results
load Rec_Actual_1990M6_h6_US_LW.mat
load Rec_EH_1990M6_h6_US_LW.mat
load Rec_NW_1990M6_h6_US_LW.mat
%% Hyper-parameter
TABLE = nan(2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(335:end-6,:).^2;  % 1989M12-2019M4, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% NW vs. EH
for_all = [Rec_EH_1990M6_h6_US_LW,Rec_NW_1990M6_h6_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),353,1)).^2;

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(2,:) = pDM;

%% Save results
TABLE_save = TABLE;

[rows, cols] = size(TABLE_save);
cellTable = num2cell(TABLE_save);
rowsToProcess = 2;


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i);
    for j = 1:cols
        if ~isnan(TABLE_save(rowIdx, j)) 
            cellTable{rowIdx, j} = ['(', num2str(TABLE_save(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_10', 'Range', 'C28');