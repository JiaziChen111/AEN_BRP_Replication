%% Panel A: US (GSW): 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_GSW.mat')
data_all=US_regrVar_1961M6_2019M10_GSW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

%% PLS two steps
% 1978M9-1978M10, Narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);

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
        % nw_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n,i) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai(:,i)),1), pai(:,i)]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%% In-sample predictive regressions

nw_std_h12=zscore(nw_pls(1:end-12,:));

% (1) AEN only
clc
[tat_h12_2y_nw]=lin_reg(nw_std_h12(:,2),data_all.h12.returns(:,2)*12/12,12); % 2Y
[tat_h12_3y_nw]=lin_reg(nw_std_h12(:,3),data_all.h12.returns(:,3)*12/12,12); % 3Y
[tat_h12_4y_nw]=lin_reg(nw_std_h12(:,4),data_all.h12.returns(:,4)*12/12,12);% 4Y
[tat_h12_5y_nw]=lin_reg(nw_std_h12(:,5),data_all.h12.returns(:,5)*12/12,12); % 5Y

TABLE =  nan(3,4);
TABLE(:,1) =  [tat_h12_2y_nw(1,1:2)';tat_h12_2y_nw(1,end)*100];
TABLE(:,2) =  [tat_h12_3y_nw(1,1:2)';tat_h12_3y_nw(1,end)*100];
TABLE(:,3) =  [tat_h12_4y_nw(1,1:2)';tat_h12_4y_nw(1,end)*100];
TABLE(:,4) =  [tat_h12_5y_nw(1,1:2)';tat_h12_5y_nw(1,end)*100];

%% Save results (Panel A)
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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_9', 'Range', 'B4');

%% Panel B: US (FB): 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_FB.mat')
data_all=US_regrVar_1961M6_2019M10_FB;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

%% PLS two steps
% 1978M9-1978M10, Narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);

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
        % nw_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n,i) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai(:,i)),1), pai(:,i)]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%% In-sample predictive regression

nw_std_h12=zscore(nw_pls(1:end-12,:));

% (1) AEN only
clc
[tat_h12_2y_nw]=lin_reg(nw_std_h12(:,2),data_all.h12.returns(:,2)*12/12,12); % 2Y
[tat_h12_3y_nw]=lin_reg(nw_std_h12(:,3),data_all.h12.returns(:,3)*12/12,12); % 3Y
[tat_h12_4y_nw]=lin_reg(nw_std_h12(:,4),data_all.h12.returns(:,4)*12/12,12);% 4Y
[tat_h12_5y_nw]=lin_reg(nw_std_h12(:,5),data_all.h12.returns(:,5)*12/12,12); % 5Y

TABLE =  nan(3,4);
TABLE(:,1) =  [tat_h12_2y_nw(1,1:2)';tat_h12_2y_nw(1,end)*100];
TABLE(:,2) =  [tat_h12_3y_nw(1,1:2)';tat_h12_3y_nw(1,end)*100];
TABLE(:,3) =  [tat_h12_4y_nw(1,1:2)';tat_h12_4y_nw(1,end)*100];
TABLE(:,4) =  [tat_h12_5y_nw(1,1:2)';tat_h12_5y_nw(1,end)*100];

%% Save results (Panel B)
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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_9', 'Range', 'G4');

%%  Panels C and D: Out-of-sample R_{OOS}^{2}
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
%% Load forecasting results
load Rec_Actual_1990M12_h12_US_GSW.mat
load Rec_EH_1990M12_h12_US_GSW.mat
load Rec_NW_1990M12_h12_US_GSW.mat

load Rec_Actual_1990M12_h12_US_FB.mat
load Rec_EH_1990M12_h12_US_FB.mat
load Rec_NW_1990M12_h12_US_FB.mat
%% R_{OOS}^{2}, CW test
TABLE = nan(2,9);

[CWt_nw_eh_gsw,CWp_nw_eh_gsw,Roos_nw_eh_gsw] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_GSW,Rec_EH_1990M12_h12_US_GSW,Rec_NW_1990M12_h12_US_GSW,'CW');

[CWt_nw_eh_fb,CWp_nw_eh_fb,Roos_nw_eh_fb] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_FB,Rec_EH_1990M12_h12_US_FB,Rec_NW_1990M12_h12_US_FB,'CW');

TABLE(1,1:4) =  Roos_nw_eh_gsw;
TABLE(2,1:4) =  CWp_nw_eh_gsw;

TABLE(1,6:9) =  Roos_nw_eh_fb;
TABLE(2,6:9) =  CWp_nw_eh_fb;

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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_9', 'Range', 'B8');

%% Panle C: GSW, CER gains
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data

load('US_regrVar_1961M6_2019M10_GSW.mat')
data_all=US_regrVar_1961M6_2019M10_GSW;
% 1978M9-1978M10, narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
rx_all = data_all.h12.returns; % 1962M6-2019M10, 2Y,3Y,4Y,5Y

% Bond yield
data_GSW=readmatrix('GSW_monthly.xlsx','Sheet','NSS_smoothed','Range','A2:BI702'); % 1961M6-2019M10, 1M-60M
yields = data_GSW(:,2:61);
mats = (1:60)';

% Riskfree rates  
risk_free = yields(1:end-12,mats==12); % 1961M6-2018M10
%% Load forecasting results
load Rec_Actual_1990M12_h12_US_GSW.mat
load Rec_EH_1990M12_h12_US_GSW.mat
load Rec_NW_1990M12_h12_US_GSW.mat

%% Hyper-parameters
TABLE = nan(2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120);
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% AEN vs. EH
for_all = [Rec_EH_1990M12_h12_US_GSW,Rec_NW_1990M12_h12_US_GSW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(2,:) = pDM;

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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_9', 'Range', 'B10');

%% Panel D: FB, CER gains
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data')
addpath('forecast_results');
%% Load data
load('US_regrVar_1961M6_2019M10_FB.mat')
data_all=US_regrVar_1961M6_2019M10_FB;
% 1978M9-1978M10, narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
rx_all = data_all.h12.returns; % 1962M6-2019M10, 2Y,3Y,4Y,5Y

%Bond yield
data_FB=readmatrix('FB_monthly.xlsx','Sheet','Sheet1','Range','A2:F702'); % 1961M6-2019M10, 1Y-5Y
yields = data_FB(:,2:6);
mats = (12:12:60)';

%Riskfree rates  
risk_free = yields(1:end-12,mats==12); % 1961M6-2018M10

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_FB.mat
load Rec_EH_1990M12_h12_US_FB.mat
load Rec_NW_1990M12_h12_US_FB.mat

%% Hyper-parameters
TABLE = nan(2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% AEN vs. EH
for_all = [Rec_EH_1990M12_h12_US_FB,Rec_NW_1990M12_h12_US_FB]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(2,:) = pDM;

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

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_9', 'Range', 'G10');
