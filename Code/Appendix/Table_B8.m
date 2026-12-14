%% Out-of-sample forecasting: AR(1), AR(12), AR(p)_AIC, AR(p)_BIC, ARMA(1,1)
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
%% AR forecast
for_ar_1 = nan(347,4);
for_ar_12 = nan(347,4);
for_ar_p_aic = nan(347,4);
for_ar_p_bic = nan(347,4);
for_arma = nan(347,4);

h=12;
max_p=12;
tic
for i=1:347

     fprintf('Running i = %d / 347\n', i);   
     
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

    for m=1:4

        %（1）AR(1) model
        model_ar1 = arima(1,0,0); % AR(p,d,q): p=1,d=0,q=0
        est_ar1 = estimate(model_ar1, return_med(:,m), 'Display','off');
        [fc_ar1, ~] = forecast(est_ar1, h, 'Y0', return_med(:,m));
        for_ar_1(i,m) = fc_ar1(end);

        %（2）AR(12) model
        model_ar12 = arima(12,0,0);
        est_ar12 = estimate(model_ar12, return_med(:,m), 'Display','off');
        [fc_ar12, ~] = forecast(est_ar12, h, 'Y0', return_med(:,m));
        for_ar_12(i,m) = fc_ar12(end);

        %（3）AR(p)-AIC optimal lag selection
        aic_vals = zeros(max_p,1);
        for p = 1:max_p
            mod_p = arima(p,0,0);
            try
                est_p = estimate(mod_p, return_med(:,m), 'Display','off');
                [~,aic_vals(p),~] = aicbic(est_p.LogLikelihood, est_p.NumParameters, length(return_med(:,m)));
            catch
                aic_vals(p) = inf; 
            end
        end
        [~,p_aic] = min(aic_vals); 
         mod_aic = arima(p_aic,0,0);
         est_aic = estimate(mod_aic, return_med(:,m), 'Display','off');
         [fc_aic, ~] = forecast(est_aic, h, 'Y0', return_med(:,m));
          for_ar_p_aic(i,m) = fc_aic(end);

          % （4）AR(p)-BIC optimal lag selection
         bic_vals = zeros(max_p,1);
         for p = 1:max_p
                mod_p = arima(p,0,0);
              try
                 est_p = estimate(mod_p, return_med(:,m), 'Display','off');
                 [~,~,bic_vals(p)] = aicbic(est_p.LogLikelihood, est_p.NumParameters, length(return_med(:,m)));
             catch
                 bic_vals(p) = inf;
              end
         end
        [~,p_bic] = min(bic_vals); % 
        mod_bic = arima(p_bic,0,0);
        est_bic = estimate(mod_bic, return_med(:,m), 'Display','off');
        [fc_bic, ~] = forecast(est_bic, h, 'Y0', return_med(:,m));
        for_ar_p_bic(i,m) = fc_bic(end);

        % （5）ARMA(1,1) model：AR(1),MA(1)
         model_arma11 = arima(1,0,1);
        try
            est_arma11 = estimate(model_arma11, return_med(:,m), 'Display','off');
            [fc_arma11, ~] = forecast(est_arma11, h, 'Y0', return_med(:,m));
        catch
            fc_arma11 = repmat(mean(return_med(:,m)),h,1); 
        end
         for_arma(i,m) = fc_arma11(end);
    end
end
toc  


%% Save results
Rec_AR1_1990M12_h12_US_LW=for_ar_1;
save('.\forecast_results\Rec_AR1_1990M12_h12_US_LW','Rec_AR1_1990M12_h12_US_LW');

Rec_AR12_1990M12_h12_US_LW=for_ar_12;
save('.\forecast_results\Rec_AR12_1990M12_h12_US_LW','Rec_AR12_1990M12_h12_US_LW');

Rec_ARp_AIC_1990M12_h12_US_LW=for_ar_p_aic;
save('.\forecast_results\Rec_ARp_AIC_1990M12_h12_US_LW','Rec_ARp_AIC_1990M12_h12_US_LW');

Rec_ARp_BIC_1990M12_h12_US_LW=for_ar_p_bic;
save('.\forecast_results\Rec_ARp_BIC_1990M12_h12_US_LW','Rec_ARp_BIC_1990M12_h12_US_LW');

Rec_ARMA_1990M12_h12_US_LW=for_arma;
save('.\forecast_results\Rec_ARMA_1990M12_h12_US_LW','Rec_ARMA_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Out-of-sample R_OOS^2: Compare to ARMA models
%  Moldes: AEN vs. AR(1); AEN vs. AR(12); AEN vs. AR(p)-AIC; AEN vs.
%  AR(p)-BIC; AEN vs. ARMA(1,1)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_AR1_1990M12_h12_US_LW
load Rec_AR12_1990M12_h12_US_LW
load Rec_ARp_AIC_1990M12_h12_US_LW
load Rec_ARp_BIC_1990M12_h12_US_LW
load Rec_ARMA_1990M12_h12_US_LW

%% Out-of-sample R-square and p-value of the CW test
TABLE = nan(5*2,4);

[CWt_nw_ar1,CWp_nw_ar1,Roos_nw_ar1] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_AR1_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');
TABLE(1,:) = Roos_nw_ar1; TABLE(2,:)=CWp_nw_ar1;

[CWt_nw_ar12,CWp_nw_ar12,Roos_nw_ar12] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_AR12_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');
TABLE(3,:) = Roos_nw_ar12; TABLE(4,:)=CWp_nw_ar12;


[CWt_nw_arp_aic,CWp_nw_arp_aic,Roos_nw_arp_aic] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_ARp_AIC_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');
TABLE(5,:) = Roos_nw_arp_aic; TABLE(6,:)=CWp_nw_arp_aic;


[CWt_nw_arp_bic,CWp_nw_arp_bic,Roos_nw_arp_bic] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_ARp_BIC_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');
TABLE(7,:) = Roos_nw_arp_bic; TABLE(8,:)=CWp_nw_arp_bic;


[CWt_nw_arma,CWp_nw_arma,Roos_nw_arma] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW, ...
    Rec_ARMA_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');
TABLE(9,:) = Roos_nw_arma; TABLE(10,:)=CWp_nw_arma;


%% Save results

[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = [2, 4, 6, 8, 10];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j))
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable(1:2,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C3');
writecell(cellTable(3:4,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C7');
writecell(cellTable(5:6,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C11');
writecell(cellTable(7:8,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C15');
writecell(cellTable(9:10,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C19');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Out-of-sample CER gains: Compare to ARMA models
%  Moldes: AEN vs. AR(1); AEN vs. AR(12); AEN vs. AR(p)-AIC; AEN vs.
%  AR(p)-BIC; AEN vs. ARMA(1,1)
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

TABLE = nan(5*2,4);

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120); 
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_AR1_1990M12_h12_US_LW
load Rec_AR12_1990M12_h12_US_LW
load Rec_ARp_AIC_1990M12_h12_US_LW
load Rec_ARp_BIC_1990M12_h12_US_LW
load Rec_ARMA_1990M12_h12_US_LW

%% AEN vs. AR(1)

for_all=[Rec_AR1_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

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

%% AEN vs. AR(12)

for_all=[Rec_AR12_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(3,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(4,:) = pDM;

%% AEN vs. AR(p)-AIC

for_all=[Rec_ARp_AIC_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(5,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(6,:) = pDM;

%% AEN vs. AR(p)-BIC

for_all=[Rec_ARp_BIC_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(7,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(8,:) = pDM;

%% AEN vs. ARMA(1,1)

for_all=[Rec_ARMA_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[avg_utility,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% utility gain
TABLE(9,:) = (avg_utility(1,5:8)-avg_utility(1,1:4))*1200;

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;


% Computing Diebold-Mariano p-values against without AEN utility benchmark
[~,pDM]=perform_utility_dm_test(realized_utility(:,5:8),realized_utility(:,1:4));    
TABLE(10,:) = pDM;

%% Save results

[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = [2, 4, 6, 8, 10];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

writecell(cellTable(1:2,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C5');
writecell(cellTable(3:4,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C9');
writecell(cellTable(5:6,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C13');
writecell(cellTable(7:8,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C17');
writecell(cellTable(9:10,:), 'Appendix_Results.xlsx', 'Sheet', 'Table_B8', 'Range', 'C21');