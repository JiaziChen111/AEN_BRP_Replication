%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% US (LW): 1961M6-2019M10, Insample predictive regressions
% Shiller's narratives
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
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

% 1978M9-1978M10
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
data_all.h12.PC3_std = data_all.h12.PC3_std([1:207,210:end],:);
data_all.h12.PC3_std_all = data_all.h12.PC3_std_all([1:207,210:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = data_all.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,4:end-2); % 1961M6-2019M10, individual nw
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
% Wei and Wright(2013,JAE): Reverse Regression Delta Method 

nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));

% AEN only
clc
[tat_h12_2y_nw]=lin_reg_RRDM(nw_std_h12(:,2),data_all.h12.returns(:,2)*12/12,...
    nw_std_h12_all(:,2),[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_nw]=lin_reg_RRDM(nw_std_h12(:,3),data_all.h12.returns(:,3)*12/12,...
    nw_std_h12_all(:,3),[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_nw]=lin_reg_RRDM(nw_std_h12(:,4),data_all.h12.returns(:,4)*12/12,...
    nw_std_h12_all(:,4),[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_nw]=lin_reg_RRDM(nw_std_h12(:,5),data_all.h12.returns(:,5)*12/12,...
    nw_std_h12_all(:,5),[NaN;data_all.h1.returns(:,6)],12); % 5Y

TABLE_h12 = nan(3,4);

TABLE_h12(:,1) = [tat_h12_2y_nw(1,1:2)';tat_h12_2y_nw(1,4)*100];
TABLE_h12(:,2) = [tat_h12_3y_nw(1,1:2)';tat_h12_3y_nw(1,4)*100];
TABLE_h12(:,3) = [tat_h12_4y_nw(1,1:2)';tat_h12_4y_nw(1,4)*100];
TABLE_h12(:,4) = [tat_h12_5y_nw(1,1:2)';tat_h12_5y_nw(1,4)*100];

%% Save results

[~, cols] = size(TABLE_h12);
cellTable_h12 = num2cell(TABLE_h12); 
rowsToProcess = 2;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE_h12(rowIdx, j))
            cellTable_h12{rowIdx, j} = ['(', num2str(TABLE_h12(rowIdx, j), '%.3f'), ')']; 

        end
    end
end

writecell(cellTable_h12, 'Appendix_Results.xlsx', 'Sheet', 'Table_B10', 'Range', 'B4');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                     Out-of-sample forecast: AEN (Shiller's narratives)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: NW (Shiller's narrative )
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Appendix'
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
for_nw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,4:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);


      for m=1:4
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-h,m+1),1,'Skip',1);
          for_nw(i,m) = [1,nw_med(end,m+1)]*bnw_m;
      end
  
end
%% Save the results
Rec_NW12_1990M12_h12_US_LW=for_nw;
save('.\forecast_results\Rec_NW12_1990M12_h12_US_LW','Rec_NW12_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%    R_{OOS}^{2}, AEN (Shiller's narratives)    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW12_1990M12_h12_US_LW.mat
%% R_{OOS}^{2}, CW-test
TABLE = nan(2,4);

[CWt_nw12_eh,CWp_nw12_eh,Roos_nw12_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NW12_1990M12_h12_US_LW,'CW');

%% save results
TABLE(1,:) = Roos_nw12_eh; TABLE(2,:) = CWp_nw12_eh;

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

writecell(cellTable, 'Appendix_Results.xlsx', 'Sheet', 'Table_B10', 'Range', 'B8');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%     Out-of-sample CER gains: AEN (Shiller's narratives)     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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
load Rec_NW12_1990M12_h12_US_LW.mat

%% Hyper-parameter
TABLE = nan(2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120);
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% NW vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NW12_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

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
            cellTable{rowIdx, j} = ['[', num2str(TABLE_save(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable, 'Appendix_Results.xlsx', 'Sheet', 'Table_B10', 'Range', 'B10');
