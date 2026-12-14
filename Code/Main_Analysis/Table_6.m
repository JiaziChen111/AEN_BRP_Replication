%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%    Individual topic: In-sample predictive regressions              %%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

% 1978M9-1978M10 narratives missing
data_all.h1.returns = data_all.h1.returns([1:207,210:end],:);
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);

%% In-sample predictive regressions
% Wei and Wright(2013,JAE): Reverse Regression Delta Method 

TABLE = nan(14*2,4);

for i = 1:14

    nw_std_h12=zscore(data_nw(1:end-12,i+1));
    nw_std_h12_all=zscore(data_nw(1:end,i+1));


    [tat_h12_2y_nw]=lin_reg_RRDM(nw_std_h12,data_all.h12.returns(:,2)*12/12,...
        nw_std_h12_all,[NaN;data_all.h1.returns(:,3)],12); % 2Y
    [tat_h12_3y_nw]=lin_reg_RRDM(nw_std_h12,data_all.h12.returns(:,3)*12/12,...
        nw_std_h12_all,[NaN;data_all.h1.returns(:,4)],12); % 3Y
    [tat_h12_4y_nw]=lin_reg_RRDM(nw_std_h12,data_all.h12.returns(:,4)*12/12,...
         nw_std_h12_all,[NaN;data_all.h1.returns(:,5)],12); % 4Y
    [tat_h12_5y_nw]=lin_reg_RRDM(nw_std_h12,data_all.h12.returns(:,5)*12/12,...
        nw_std_h12_all,[NaN;data_all.h1.returns(:,6)],12); % 5Y

     TABLE(2*(i-1)+1:2*i,:) = [tat_h12_2y_nw(1,1:2)',tat_h12_3y_nw(1,1:2)',...
         tat_h12_4y_nw(1,1:2)',tat_h12_5y_nw(1,1:2)']; 

end


%% Save results

[rows, cols] = size(TABLE);

cellTable_h12 = num2cell(TABLE); 

rowsToProcess = 2:2:28;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable_h12{rowIdx, j} = ['(', num2str(TABLE(rowIdx, j), '%.2f'), ')']; 
        end
    end
end

writecell(cellTable_h12, 'Main_Results.xlsx', 'Sheet', 'Table_6', 'Range', 'B4');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                    Individual Topic  (Out-of-sample forecast)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: individual NW
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, NW: 1961M6-2017M10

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

%% Topic forecast
for_topic = nan(347,4,16); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y, 14 topic + 2 stock pls index

for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1961M7-1989M12
    
    for j=1:16
        topic_med = zscore(data_nw(1:340+i,j+1));
        bnw_m = linear_reg(return_med,topic_med(1:end-12,:),1,'Skip',1);
        for_topic(i,:,j) = [1,topic_med(end,:)]*bnw_m;
    end

end
%% Save the results
Rec_Topic_1990M12_h12_US_LW=for_topic;
save('.\forecast_results\Rec_Topic_1990M12_h12_US_LW','Rec_Topic_1990M12_h12_US_LW');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%  Individual topic: R_{OOS}^{2}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_Topic_1990M12_h12_US_LW.mat
%% R_OOS^2, CW test
TABLE = nan(14*2,4);

for i = 1:14
    [CWt_nw_eh,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_Topic_1990M12_h12_US_LW(:,:,i),'CW');
    TABLE(2*(i-1)+1,:) = Roos_nw_eh;
    TABLE(2*i,:) = CWp_nw_eh;
end

%% Save results
[~, cols] = size(TABLE);

cellTable = num2cell(TABLE);
rowsToProcess = 2:2:28;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.2f'), ']'];
        end
    end
end


writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_6', 'Range', 'F4')


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%  Individual topic: CER gains
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Bond yield

data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);
mats = (1:60)';

% Riskfree rates  
risk_free = yields(1:end-12,mats==12); % 1961M6-2018M10

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_Topic_1990M12_h12_US_LW.mat
%% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120);
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% CER gains, DM test
TABLE = nan(14*2,4);
for i = 1:14
    for_all = [Rec_EH_1990M12_h12_US_LW,Rec_Topic_1990M12_h12_US_LW(:,:,i)]/100;
    % Performing asset allocation
    [avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

    % utility gain
    TABLE(2*(i-1)+1,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

    % Computing time-series of realized utility
      realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;
 
    % Computing Diebold-Mariano p-values against without NW utility benchmark
     [~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
      TABLE(2*i,:) = pDM;

end

%% Save results
[~, cols] = size(TABLE);

cellTable = num2cell(TABLE); 
rowsToProcess = 2:2:28;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.2f'), ']']; 
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_6', 'Range', 'J4');
