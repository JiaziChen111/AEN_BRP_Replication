%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% FB and CP  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;


% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");
%% PLS two steps 
% 1978M9-1978M10 narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);
data_all.h1.forwardSpreads = data_all.h1.forwardSpreads([1:207,210:end],:);
data_all.h1.forwardSpreads_all = data_all.h1.forwardSpreads_all([1:207,210:end],:);
data_all.h1.CP = data_all.h1.CP([1:207,210:end],:);
data_all.h1.CP_all = data_all.h1.CP_all([1:207,210:end],:);


data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
data_all.h12.forwardSpreads = data_all.h12.forwardSpreads([1:207,210:end],:);
data_all.h12.forwardSpreads_all = data_all.h12.forwardSpreads_all([1:207,210:end],:);
data_all.h12.CP = data_all.h12.CP([1:207,210:end],:);
data_all.h12.CP_all = data_all.h12.CP_all([1:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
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
        % nw_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%%  In-sample predictive regressions

nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));
fb_std_h12 = zscore(data_all.h12.forwardSpreads(:,2:end));
fb_std_h12_all = zscore(data_all.h12.forwardSpreads_all(:,2:end));
cp_std_h12 = zscore(data_all.h12.CP(:,2));
cp_std_h12_all = zscore(data_all.h12.CP_all(:,2));


% FB
[tat_h12_2y_fb]=lin_reg_RRDM([fb_std_h12(:,1),nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [fb_std_h12_all(:,1),nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_fb]=lin_reg_RRDM([fb_std_h12(:,2),nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [fb_std_h12_all(:,2),nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_fb]=lin_reg_RRDM([fb_std_h12(:,3),nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [fb_std_h12_all(:,3),nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_fb]=lin_reg_RRDM([fb_std_h12(:,4),nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [fb_std_h12_all(:,4),nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


% CP
[tat_h12_2y_cp]=lin_reg_RRDM([cp_std_h12,nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [cp_std_h12_all,nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_cp]=lin_reg_RRDM([cp_std_h12,nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [cp_std_h12_all,nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_cp]=lin_reg_RRDM([cp_std_h12,nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [cp_std_h12_all,nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_cp]=lin_reg_RRDM([cp_std_h12,nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [cp_std_h12_all,nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE_2y = nan(17,2); TABLE_3y = nan(17,2); TABLE_4y = nan(17,2); TABLE_5y = nan(17,2);

TABLE_2y(:,1) = [tat_h12_2y_fb(1,1:2)';nan(6*2,1);tat_h12_2y_fb(2,1:2)';tat_h12_2y_fb(1,4)*100];
TABLE_2y(:,2) = [nan(2,1);tat_h12_2y_cp(1,1:2)';nan(5*2,1);tat_h12_2y_cp(2,1:2)';tat_h12_2y_cp(1,4)*100];

TABLE_3y(:,1) = [tat_h12_3y_fb(1,1:2)';nan(6*2,1);tat_h12_3y_fb(2,1:2)';tat_h12_3y_fb(1,4)*100];
TABLE_3y(:,2) = [nan(2,1);tat_h12_3y_cp(1,1:2)';nan(5*2,1);tat_h12_3y_cp(2,1:2)';tat_h12_3y_cp(1,4)*100];

TABLE_4y(:,1) = [tat_h12_4y_fb(1,1:2)';nan(6*2,1);tat_h12_4y_fb(2,1:2)';tat_h12_4y_fb(1,4)*100];
TABLE_4y(:,2) = [nan(2,1);tat_h12_4y_cp(1,1:2)';nan(5*2,1);tat_h12_4y_cp(2,1:2)';tat_h12_4y_cp(1,4)*100];

TABLE_5y(:,1) = [tat_h12_5y_fb(1,1:2)';nan(6*2,1);tat_h12_5y_fb(2,1:2)';tat_h12_5y_fb(1,4)*100];
TABLE_5y(:,2) = [nan(2,1);tat_h12_5y_cp(1,1:2)';nan(5*2,1);tat_h12_5y_cp(2,1:2)';tat_h12_5y_cp(1,4)*100];


%% Save results

[~, cols] = size(TABLE_2y);

cellTable_2y = num2cell(TABLE_2y); 
cellTable_3y = num2cell(TABLE_3y); 
cellTable_4y = num2cell(TABLE_4y); 
cellTable_5y = num2cell(TABLE_5y); 


rowsToProcess = [2, 4, 16];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_2y(rowIdx, j)) 
            cellTable_2y{rowIdx, j} = ['(', num2str(TABLE_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_3y{rowIdx, j} = ['(', num2str(TABLE_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_4y{rowIdx, j} = ['(', num2str(TABLE_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_5y{rowIdx, j} = ['(', num2str(TABLE_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_2y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'B4');
writecell(cellTable_3y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'J4');
writecell(cellTable_4y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'B22');
writecell(cellTable_5y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'J22');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% LN  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;


% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


% Macro information
data_ln=readmatrix("Updated_LN_Macro_Factors_2024Feb.xlsx","Range","Sheet1","Range","B17:J717");

data_ln_rm = data_ln([1:207,210:end],:);

%% PLS two steps
% 1978M9-1978M10 narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);

data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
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
        % nw_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%%  In-sample predictive regressions

nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));


 % Ludvigson and Ng (2009,RFS)
  rx_h12_ave=mean(data_all.h12.returns(:,2:5),2); % 2Y-5Y average
  LN_h12_reg=fitlm(data_ln_rm(1:end-12,[1,9,3,4,8]),rx_h12_ave);


  LN_h12=LN_h12_reg.Fitted;

  LN_h12_all = [ones(699,1),data_ln_rm(:,[1,9,3,4,8])]*LN_h12_reg.Coefficients.Estimate(:,1);


ln_std_h12 = zscore(LN_h12);
ln_std_h12_all = zscore(LN_h12_all);



[tat_h12_2y_ln]=lin_reg_RRDM([ln_std_h12,nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [ln_std_h12_all,nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_ln]=lin_reg_RRDM([ln_std_h12,nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [ln_std_h12_all,nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_ln]=lin_reg_RRDM([ln_std_h12,nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [ln_std_h12_all,nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_ln]=lin_reg_RRDM([ln_std_h12,nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [ln_std_h12_all,nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE_2y = nan(17,1); TABLE_3y = nan(17,1); TABLE_4y = nan(17,1); TABLE_5y = nan(17,1);

TABLE_2y(:,1) = [nan(4,1);tat_h12_2y_ln(1,1:2)';nan(4*2,1);tat_h12_2y_ln(2,1:2)';tat_h12_2y_ln(1,4)*100];
TABLE_3y(:,1) = [nan(4,1);tat_h12_3y_ln(1,1:2)';nan(4*2,1);tat_h12_3y_ln(2,1:2)';tat_h12_3y_ln(1,4)*100];
TABLE_4y(:,1) = [nan(4,1);tat_h12_4y_ln(1,1:2)';nan(4*2,1);tat_h12_4y_ln(2,1:2)';tat_h12_4y_ln(1,4)*100];
TABLE_5y(:,1) = [nan(4,1);tat_h12_5y_ln(1,1:2)';nan(4*2,1);tat_h12_5y_ln(2,1:2)';tat_h12_5y_ln(1,4)*100];

%% Save results

[~, cols] = size(TABLE_2y);

cellTable_2y = num2cell(TABLE_2y);
cellTable_3y = num2cell(TABLE_3y);
cellTable_4y = num2cell(TABLE_4y); 
cellTable_5y = num2cell(TABLE_5y);

rowsToProcess = [6, 16];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_2y(rowIdx, j))
            cellTable_2y{rowIdx, j} = ['(', num2str(TABLE_2y(rowIdx, j), '%.3f'), ')'];
            cellTable_3y{rowIdx, j} = ['(', num2str(TABLE_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_4y{rowIdx, j} = ['(', num2str(TABLE_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_5y{rowIdx, j} = ['(', num2str(TABLE_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_2y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'D4');
writecell(cellTable_3y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'L4');
writecell(cellTable_4y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'D22');
writecell(cellTable_5y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'L22');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% CPo  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% load data
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
dates=data_LW(:,1);
yields = data_LW(:,2:61);


load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;


% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


% Trend inflation, CPo updated
load('CPo_updated_trend_1961M6_2019M10.mat')

%% PLS two steps
% 1978M9-1978M10 narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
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
        % nw_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end

%% In-sample predictive regressions
CPo_updated_trend_1961M6_2019M10 = CPo_updated_trend_1961M6_2019M10([1:207,210:end],:);
data_LW = data_LW([1:207,210:end],:);

    % maturity-specific cycle caculation: 1961M6-2019M10, detrend
    yield_1Y_5Y=data_LW(:,13:12:61);
    cycle_1Y_5Y=NaN(size(CPo_updated_trend_1961M6_2019M10,1),5);
    for j=1:5
       reg_trend=fitlm(CPo_updated_trend_1961M6_2019M10(:,2),yield_1Y_5Y(1:end,j));
        cycle_1Y_5Y(:,j)=reg_trend.Residuals.Raw;
    end
    % average of duration-standardized excess returns across maturities: 2Y,3Y,...,20Y
    rx_h12=data_all.h12.returns(:,2:5);% 1962M6-1990M12, 2Y-5Y
    dura_ave=[1/2,1/3,1/4,1/5];
    rx_h12_dura_ave=NaN(687,1); % 1962M6-2019M10
    for ii=1:687 % 1962M6-2019M10
         rx_h12_dura_ave(ii,1)=mean(dura_ave.*rx_h12(ii,:));
    end

    cycle_ave=mean(cycle_1Y_5Y(:,2:5),2); % 2-5Y average

    rx_predict=fitlm([cycle_ave(1:end-12,1), cycle_1Y_5Y(1:end-12,1)],rx_h12_dura_ave);

    CPo_cf=rx_predict.Fitted;
    CPo_cf_all =  [ones(699,1),cycle_ave(:,1), cycle_1Y_5Y(:,1)]*rx_predict.Coefficients.Estimate(:,1);


nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));

cpo_std_h12 = zscore(CPo_cf);
cpo_std_h12_all = zscore(CPo_cf_all);


clc
[tat_h12_2y_cpo]=lin_reg_RRDM([cpo_std_h12,nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [cpo_std_h12_all,nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_cpo]=lin_reg_RRDM([cpo_std_h12,nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [cpo_std_h12_all,nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_cpo]=lin_reg_RRDM([cpo_std_h12,nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [cpo_std_h12_all,nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_cpo]=lin_reg_RRDM([cpo_std_h12,nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [cpo_std_h12_all,nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE_2y = nan(17,1); TABLE_3y = nan(17,1); TABLE_4y = nan(17,1); TABLE_5y = nan(17,1);

TABLE_2y(:,1) = [nan(6,1);tat_h12_2y_cpo(1,1:2)';nan(3*2,1);tat_h12_2y_cpo(2,1:2)';tat_h12_2y_cpo(1,4)*100];
TABLE_3y(:,1) = [nan(6,1);tat_h12_3y_cpo(1,1:2)';nan(3*2,1);tat_h12_3y_cpo(2,1:2)';tat_h12_3y_cpo(1,4)*100];
TABLE_4y(:,1) = [nan(6,1);tat_h12_4y_cpo(1,1:2)';nan(3*2,1);tat_h12_4y_cpo(2,1:2)';tat_h12_4y_cpo(1,4)*100];
TABLE_5y(:,1) = [nan(6,1);tat_h12_5y_cpo(1,1:2)';nan(3*2,1);tat_h12_5y_cpo(2,1:2)';tat_h12_5y_cpo(1,4)*100];

%% Save results

[~, cols] = size(TABLE_2y);

cellTable_2y = num2cell(TABLE_2y); 
cellTable_3y = num2cell(TABLE_3y); 
cellTable_4y = num2cell(TABLE_4y); 
cellTable_5y = num2cell(TABLE_5y);


rowsToProcess = [8, 16];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_2y(rowIdx, j)) 
            cellTable_2y{rowIdx, j} = ['(', num2str(TABLE_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_3y{rowIdx, j} = ['(', num2str(TABLE_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_4y{rowIdx, j} = ['(', num2str(TABLE_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_5y{rowIdx, j} = ['(', num2str(TABLE_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_2y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'E4');
writecell(cellTable_3y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'M4');
writecell(cellTable_4y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'E22');
writecell(cellTable_5y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'M22');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% DRF  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% load data

load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;


% Narrative weights: 1961M6-2015M12
data_nw_raw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1739");

% remove 1992M2
data_nw = data_nw_raw([1:365,367:end],:);

% diaster risk weigths
data_drf_raw=readmatrix("nvix_and_categories_timeseries_mar2016.xlsx",'Sheet','news_implied_volatility',"Range","A865:H1519");

% remove 1978M9-1978M10,1992M1
data_drf= data_drf_raw([1:207,210:367,369:end],:);

%% PLS two steps: AEN
% 1978M9-1978M10, 1992M1, missing data
data_all.h1.returns = data_all.h1.returns([1:207,210:366,368:654],:);

data_all.h12.returns = data_all.h12.returns([1:207,210:355,357:643],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2015M12, individual nw
N1 = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai1 = nan(N1,1);
    for n1 = 1:N1
        nw_t_s(:,n1) = winsor(nw_t_s(:,n1),[2,98]);
        x_t1 = nw_t_s(:,n1);
        % nw_i,t-12: 1961M6-2013M12;  rx_t,n: 1962M6-2014M12
        beta1 = regress(x_t1(1:end-h-h),[ones(length(x_t1(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai1(n1) = beta1(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai1),1), pai1]);
        nw_pls(t,i) = beta_temp(end);
    end
end

%% PLS two step: DRF
     drf_pls = nan(T,size(y_temp,2));
     drf_t = data_drf(:,3:end); 
     N2 = size(drf_t,2);
     drf_t_s = zscore(drf_t);
    for j1 = 1:size(y_temp,2)
        pai_drf = nan(N2,1);
         for n2 = 1:N2
               drf_t_s(:,n2) = winsor(drf_t_s(:,n2),[2,98]);
               x_t_drf = drf_t_s(:,n2);
               % NW_i,t-12: 1961M6-2013M12;  rx_t,n: 1962M6-2014M12
               beta_drf = regress(x_t_drf(1:end-h-h),[ones(length(x_t_drf(1:end-h-h)),1),y_temp(1:end-h,j1)]);
               pai_drf(n2) = beta_drf(end);
          end
          for t1 = 1:T
             beta_temp_drf = regress(drf_t_s(t1,:)',[ones(length(pai_drf),1), pai_drf]);
             drf_pls(t1,j1) = beta_temp_drf(end);
          end
     end

%%  In-sample predictive regressions

nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));

drf_std_h12 = zscore(drf_pls(1:end-12,:));
drf_std_h12_all = zscore(drf_pls(1:end,:));


clc
[tat_h12_2y_drf]=lin_reg_RRDM([drf_std_h12(:,2),nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [drf_std_h12_all(:,2),nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_drf]=lin_reg_RRDM([drf_std_h12(:,3),nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [drf_std_h12_all(:,3),nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_drf]=lin_reg_RRDM([drf_std_h12(:,4),nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [drf_std_h12_all(:,4),nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_drf]=lin_reg_RRDM([drf_std_h12(:,5),nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [drf_std_h12_all(:,5),nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE_2y = nan(17,1); TABLE_3y = nan(17,1); TABLE_4y = nan(17,1); TABLE_5y = nan(17,1);

TABLE_2y(:,1) = [nan(8,1);tat_h12_2y_drf(1,1:2)';nan(2*2,1);tat_h12_2y_drf(2,1:2)';tat_h12_2y_drf(1,4)*100];
TABLE_3y(:,1) = [nan(8,1);tat_h12_3y_drf(1,1:2)';nan(2*2,1);tat_h12_3y_drf(2,1:2)';tat_h12_3y_drf(1,4)*100];
TABLE_4y(:,1) = [nan(8,1);tat_h12_4y_drf(1,1:2)';nan(2*2,1);tat_h12_4y_drf(2,1:2)';tat_h12_4y_drf(1,4)*100];
TABLE_5y(:,1) = [nan(8,1);tat_h12_5y_drf(1,1:2)';nan(2*2,1);tat_h12_5y_drf(2,1:2)';tat_h12_5y_drf(1,4)*100];

%% Save results

[~, cols] = size(TABLE_2y);


cellTable_2y = num2cell(TABLE_2y); 
cellTable_3y = num2cell(TABLE_3y); 
cellTable_4y = num2cell(TABLE_4y); 
cellTable_5y = num2cell(TABLE_5y); 


rowsToProcess = [10, 16];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i);
    for j = 1:cols
        if ~isnan(TABLE_2y(rowIdx, j)) 
            cellTable_2y{rowIdx, j} = ['(', num2str(TABLE_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_3y{rowIdx, j} = ['(', num2str(TABLE_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_4y{rowIdx, j} = ['(', num2str(TABLE_4y(rowIdx, j), '%.3f'), ')'];
            cellTable_5y{rowIdx, j} = ['(', num2str(TABLE_5y(rowIdx, j), '%.3f'), ')'];
        end
    end
end

writecell(cellTable_2y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'F4');
writecell(cellTable_3y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'N4');
writecell(cellTable_4y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'F22');
writecell(cellTable_5y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'N22');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% EPU (1961M6-2019M10)  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1961M6-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% EPU: 2026M10-1961M6
data_epu_raw=readmatrix("US_Policy_Uncertainty_Data(Main News Index).csv","Range","A86:C786");

data_epu=nan(size(data_epu_raw,1),3);
for i = 1:size(data_epu_raw,1)
    data_epu(i,:)=data_epu_raw(end-i+1,:);
end

% 1978M9 and 1978M10 removed
data_epu_rm = data_epu([1:207,210:end],:);

% Narrative weights: 1961M6-2019M10
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

%% PLS two steps
% 1978M9-1978M10 narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);

data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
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
        % nw_i,t-12: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%% In-sample predictive regressions
% Wei and Wright (2013) : reverse regression delta method

nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));


epu_std_h12 = zscore(data_epu_rm(1:end-12,3));
epu_std_h12_all = zscore(data_epu_rm(:,3));


clc
[tat_h12_2y_epu]=lin_reg_RRDM([epu_std_h12,nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [epu_std_h12_all,nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_epu]=lin_reg_RRDM([epu_std_h12,nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [epu_std_h12_all,nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_epu]=lin_reg_RRDM([epu_std_h12,nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [epu_std_h12_all,nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_epu]=lin_reg_RRDM([epu_std_h12,nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [epu_std_h12_all,nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE_2y = nan(17,1); TABLE_3y = nan(17,1); TABLE_4y = nan(17,1); TABLE_5y = nan(17,1);

TABLE_2y(:,1) = [nan(10,1);tat_h12_2y_epu(1,1:2)';nan(1*2,1);tat_h12_2y_epu(2,1:2)';tat_h12_2y_epu(1,4)*100];
TABLE_3y(:,1) = [nan(10,1);tat_h12_3y_epu(1,1:2)';nan(1*2,1);tat_h12_3y_epu(2,1:2)';tat_h12_3y_epu(1,4)*100];
TABLE_4y(:,1) = [nan(10,1);tat_h12_4y_epu(1,1:2)';nan(1*2,1);tat_h12_4y_epu(2,1:2)';tat_h12_4y_epu(1,4)*100];
TABLE_5y(:,1) = [nan(10,1);tat_h12_5y_epu(1,1:2)';nan(1*2,1);tat_h12_5y_epu(2,1:2)';tat_h12_5y_epu(1,4)*100];

%% Save the results

[~, cols] = size(TABLE_2y);


cellTable_2y = num2cell(TABLE_2y);
cellTable_3y = num2cell(TABLE_3y); 
cellTable_4y = num2cell(TABLE_4y);
cellTable_5y = num2cell(TABLE_5y); 


rowsToProcess = [12, 16];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_2y(rowIdx, j)) 
            cellTable_2y{rowIdx, j} = ['(', num2str(TABLE_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_3y{rowIdx, j} = ['(', num2str(TABLE_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_4y{rowIdx, j} = ['(', num2str(TABLE_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_5y{rowIdx, j} = ['(', num2str(TABLE_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_2y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'G4');
writecell(cellTable_3y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'O4');
writecell(cellTable_4y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'G22');
writecell(cellTable_5y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'O22');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% IS_PLS  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1965M7-2019M10, Insample predictive regressions
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;


% Narrative weights: 1965M7-2019M10
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1136:Q1785");

% Investor sentiment: 1964M7-2019M10
data_is=readmatrix("SENTIMENT.xlsx","Sheet","DATA","Range","A80:N743");
%% make macro variables in growth form
data_is_g = data_is(13:end,1:8);

data_is_g = [data_is_g,(log(data_is(13:end,9))-log(data_is(1:end-12,9)))*1];
data_is_g = [data_is_g,(log(data_is(13:end,10))-log(data_is(1:end-12,10)))*1];
data_is_g = [data_is_g,(log(data_is(13:end,11))-log(data_is(1:end-12,11)))*1];
data_is_g = [data_is_g,(log(data_is(13:end,12))-log(data_is(1:end-12,12)))*1];
data_is_g = [data_is_g,data_is(13:end,13)];
%% Orthogonal regression
data_org = nan(652,6); % 1965M6-2019M10
data_org(:,1) = data_is_g(:,1);
for i = 1:5
  
    if sum(isnan(data_is_g(:,3+i)))
        sent_ii = fillmissing(data_is_g(:,3+i),"linear");
        macro_reg = fitlm(data_is_g(:,9:13),sent_ii);
    else
        macro_reg = fitlm(data_is_g(:,9:13),data_is_g(:,3+i));
    end
     
    data_org(:,i+1) = macro_reg.Residuals.Raw;

end

data_sent_all = [fillmissing(data_is_g(:,4:8),'linear'),data_org(:,2:end)];

%% PLS two steps: IS
% 1978M9-1978M10 narratives missing
data_all.h1.returns = data_all.h1.returns([50:207,210:end],:);

data_all.h12.returns = data_all.h12.returns([50:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
is_pls = nan(T,size(y_temp,2)); % 
is_t = data_sent_all([1:158,161:end],1:4); % 1965M7-2015M12, individual 
N1 = size(is_t,2);
is_t_s = zscore(is_t);
for i = 1:size(y_temp,2)
    pai1 = nan(N1,1);
    for n1 = 1:N1
        is_t_s(:,n1) = winsor(is_t_s(:,n1),[2,98]);
        x_t1 = is_t_s(:,n1);
        % is_i,t-12: 1961M6-2017M12;  rx_t,n: 1962M6-2018M12
        beta1 = regress(x_t1(1:end-h-h),[ones(length(x_t1(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai1(n1) = beta1(end);
    end
    for t = 1:T
        beta_temp = regress(is_t_s(t,:)',[ones(length(pai1),1), pai1]);
        is_pls(t,i) = beta_temp(end);
    end
end


%% PLS two steps: AEN

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2018M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-12: 1965M7-2017M10;  rx_t,n: 1966M7-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end
%%  In-sample predictive regressions

nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));


is_std_h12 = zscore(is_pls(1:end-12,:));
is_std_h12_all = zscore(is_pls);


clc
[tat_h12_2y_is]=lin_reg_RRDM([is_std_h12(:,2),nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [is_std_h12_all(:,2),nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_is]=lin_reg_RRDM([is_std_h12(:,3),nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [is_std_h12_all(:,3),nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_is]=lin_reg_RRDM([is_std_h12(:,4),nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [is_std_h12_all(:,4),nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_is]=lin_reg_RRDM([is_std_h12(:,5),nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [is_std_h12_all(:,5),nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y


TABLE_2y = nan(17,1); TABLE_3y = nan(17,1); TABLE_4y = nan(17,1); TABLE_5y = nan(17,1);

TABLE_2y(:,1) = [nan(12,1);tat_h12_2y_is(1,1:2)';tat_h12_2y_is(2,1:2)';tat_h12_2y_is(1,4)*100];
TABLE_3y(:,1) = [nan(12,1);tat_h12_3y_is(1,1:2)';tat_h12_3y_is(2,1:2)';tat_h12_3y_is(1,4)*100];
TABLE_4y(:,1) = [nan(12,1);tat_h12_4y_is(1,1:2)';tat_h12_4y_is(2,1:2)';tat_h12_4y_is(1,4)*100];
TABLE_5y(:,1) = [nan(12,1);tat_h12_5y_is(1,1:2)';tat_h12_5y_is(2,1:2)';tat_h12_5y_is(1,4)*100];

%%  Save results

[~, cols] = size(TABLE_2y);


cellTable_2y = num2cell(TABLE_2y); 
cellTable_3y = num2cell(TABLE_3y); 
cellTable_4y = num2cell(TABLE_4y); 
cellTable_5y = num2cell(TABLE_5y);


rowsToProcess = [14, 16];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_2y(rowIdx, j)) 
            cellTable_2y{rowIdx, j} = ['(', num2str(TABLE_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_3y{rowIdx, j} = ['(', num2str(TABLE_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_4y{rowIdx, j} = ['(', num2str(TABLE_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_5y{rowIdx, j} = ['(', num2str(TABLE_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_2y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'H4');
writecell(cellTable_3y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'P4');
writecell(cellTable_4y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'H22');
writecell(cellTable_5y, 'Main_Results.xlsx', 'Sheet', 'Table_3', 'Range', 'P22');