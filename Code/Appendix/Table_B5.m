%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                            AEN (Leave the Technology out)                                                     %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: NW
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


     y_temp = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,[2:8,10:end-2]); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW, leave tech out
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
Rec_NW_1990M12_h12_US_LW_LOU=for_nw;
save('.\forecast_results\Rec_NW_1990M12_h12_US_LW_LOU','Rec_NW_1990M12_h12_US_LW_LOU');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                          PC+AEN (Without Tech narratie)                                                  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2024M12, Out-of-sample predictive regressions
% Principal components+Narrative weights: PC1, PC2, PC3 + NW
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, PCs+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, PCs+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, PCs+NW: 1961M6-2017M10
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

%% PC+NW forecast
for_pcnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
        
     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,[2:8,10:end-2]); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW, leave tech out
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

    % 3 PCs 
     [coeff_transi,score_transi,latent_transi] = pca(yields(1:342+i,:),'Centered',false); % 1961M6-1989M12
     pc_transi=PC_std(score_transi,3);
     
      for m=1:4
          bpcnw_m = linear_reg(return_med(:,m),[pc_transi([1:207,210:end-12],1),-pc_transi([1:207,210:end-12],2),pc_transi([1:207,210:end-12],3),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_pcnw(i,m) = [1,pc_transi(end,1),-pc_transi(end,2),pc_transi(end,3),nw_med(end,m+1)]*bpcnw_m;
      end
    
end
%% Save the results
Rec_PC_NW_1990M12_h12_US_LW_LOU=for_pcnw;
save('.\forecast_results\Rec_PC_NW_1990M12_h12_US_LW_LOU','Rec_PC_NW_1990M12_h12_US_LW_LOU');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Out-of-sample R-square
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW_LOU.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW_LOU.mat
%% Out-of-sample R-square and p-value of the CW test
TABLE = nan(2*2,4);

[CWt_nw_eh,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW_LOU,'CW');

[CWt_pcnw_pc,CWp_pcnw_pc,Roos_pcnw_pc] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW_LOU,'CW');

TABLE(1,:) = Roos_nw_eh; TABLE(2,:) = CWp_nw_eh;
TABLE(3,:) = Roos_pcnw_pc; TABLE(4,:) = CWp_pcnw_pc;

%% Save results
[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = [2, 4];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']'];
        end
    end
end

writecell(cellTable(1:2,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B5', 'Range', 'C3');
writecell(cellTable(3:4,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B5', 'Range', 'C7');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Out-of-sample CER gains
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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
%%  Hyper-parameter

TABLE = nan(2*2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW_LOU.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW_LOU.mat

%% AEN vs. EH

for_all=[Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW_LOU]/100;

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

%% PCs+AEN vs. PCs

for_all=[Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW_LOU]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(3,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without NS utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(4,:) = pDM;

%% Save results

[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = [2, 4];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable(1:2,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B5', 'Range', 'C5');
writecell(cellTable(3:4,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B5', 'Range', 'C9');