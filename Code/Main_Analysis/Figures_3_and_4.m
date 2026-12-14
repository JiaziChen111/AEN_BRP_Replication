%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%    DCRU: Figure 3
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Estimate volatility using a simple rolling estimator: The conditional variance is computed using a rolling window estimator 
% over the past 10 years of observations.

frcst_vol_original = recursive_vol(rx_all(:,2:end)/100,'rol',12,120);
frcst_vol = frcst_vol_original(329:end-12,:).^2;  % 1989M12-2018M10, 2Y,3Y,4Y,5Y

risk_aversion = 5; % relative risk aversion parameter,as in Gargano et al.(2019,MS)

%% NW vs. EH
for_all = [Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_eh_nw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_eh_nw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% PC+NW vs. PC
for_all = [Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_pc_pcnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_pc_pcnw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% FB+NW vs. FB
for_all = [Rec_FB_1990M12_h12_US_LW,Rec_FB_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_fb_fbnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_fb_fbnw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% CP+NW vs. CP
for_all = [Rec_CP_1990M12_h12_US_LW,Rec_CP_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_cp_cpnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_cp_cpnw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% LN+NW vs. LN
for_all = [Rec_LN_1990M12_h12_US_LW,Rec_LN_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)


% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_ln_lnnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_ln_lnnw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% CPo+NW vs. CPo
for_all = [Rec_CPo_1990M12_h12_US_LW,Rec_CPo_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_cpo_cponw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_cpo_cponw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% DRF+NW vs. DRF
for_all = [Rec_DRF_1990M12_h12_US_LW,Rec_DRF_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all_drf(339:638,2:end),1,2)/100,risk_free_drf/100,for_all,repmat(frcst_vol([1:25,27:301],:),1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),300,1)).^2;

dcru_drf_drfnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./300;
dcpr_drf_drfnw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% EPU+NW vs. EPU
for_all = [Rec_EPU_1990M12_h12_US_LW,Rec_EPU_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)


% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_epu_epunw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_epu_epunw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% IS+NW vs. IS
for_all = [Rec_IS_1990M12_h12_US_LW,Rec_IS_NW_1990M12_h12_US_LW]/100;

% Performing asset allocation
[~,~,~,~,portfolio_ret,~] = ...
    perform_asset_allocation(repmat(rx_all(341:end,2:end),1,2)/100,risk_free(343:end,1)/100,for_all,repmat(frcst_vol,1,2),risk_aversion,...  
    'Weights',[-1 2]);  % weights as in Gargano et al.(2019,MS)

% Computing time-series of realized utility
realized_utility    = portfolio_ret-0.5.*risk_aversion.*(portfolio_ret-repmat(mean(portfolio_ret),347,1)).^2;

dcru_ispls_isplsnw = 1200.*(cumsum(realized_utility(:,5:8)) - cumsum(realized_utility(:,1:4)))./347;
dcpr_ispls_isplsnw = (cumsum(portfolio_ret(:,5:8)) - cumsum(portfolio_ret(:,1:4)));

%% Differences in cumulative realized utility: as in Jonas N. Eriksen (2017,JFQA)

figure('Name','DCRU_h12','Color',[1 1 1],'NumberTitle','off','position',[100,100,1300,800]);
subplot(3,3,1)
h_2y_aen=plot(1990+12/12:1/12:2019+10/12,dcru_eh_nw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_aen=plot(1990+12/12:1/12:2019+10/12,dcru_eh_nw(:,2),'--r','LineWidth', 2);
h_4y_aen=plot(1990+12/12:1/12:2019+10/12,dcru_eh_nw(:,3),'-.k','LineWidth', 2);
h_5y_aen=plot(1990+12/12:1/12:2019+10/12,dcru_eh_nw(:,4),':b','LineWidth', 2);
hzero_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf EH","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
hqq=legend([h_2y_aen h_3y_aen h_4y_aen h_5y_aen], '\bf 2-Year Bond','\bf 3-Year Bond','\bf 4-Year Bond','\bf 5-Year Bond','Location','nw');
set(hqq,'FontSize',8);
set(gca,'FontSize',8);   

subplot(3,3,2)
h_2y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcru_pc_pcnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcru_pc_pcnw(:,2),'--r','LineWidth', 2);
h_4y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcru_pc_pcnw(:,3),'-.k','LineWidth', 2);
h_5y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcru_pc_pcnw(:,4),':b','LineWidth', 2);
hzero_pc_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf PCs","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,3)
h_2y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcru_fb_fbnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcru_fb_fbnw(:,2),'--r','LineWidth', 2);
h_4y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcru_fb_fbnw(:,3),'-.k','LineWidth', 2);
h_5y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcru_fb_fbnw(:,4),':b','LineWidth', 2);
hzero_fb_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf FB","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,4)
h_2y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cp_cpnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cp_cpnw(:,2),'--r','LineWidth', 2);
h_4y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cp_cpnw(:,3),'-.k','LineWidth', 2);
h_5y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cp_cpnw(:,4),':b','LineWidth', 2);
hzero_cp_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf CP","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,5)
h_2y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ln_lnnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ln_lnnw(:,2),'--r','LineWidth', 2);
h_4y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ln_lnnw(:,3),'-.k','LineWidth', 2);
h_5y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ln_lnnw(:,4),':b','LineWidth', 2);
hzero_ln_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf LN","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,6)
h_2y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cpo_cponw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cpo_cponw(:,2),'--r','LineWidth', 2);
h_4y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cpo_cponw(:,3),'-.k','LineWidth', 2);
h_5y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcru_cpo_cponw(:,4),':b','LineWidth', 2);
hzero_cpo_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf CPo","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,7)
h_2y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcru_drf_drfnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcru_drf_drfnw(:,2),'--r','LineWidth', 2);
h_4y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcru_drf_drfnw(:,3),'-.k','LineWidth', 2);
h_5y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcru_drf_drfnw(:,4),':b','LineWidth', 2);
hzero_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],zeros(300,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2015M12','FontSize',8);
title("\bf DRF","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,8)
h_2y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcru_epu_epunw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcru_epu_epunw(:,2),'--r','LineWidth', 2);
h_4y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcru_epu_epunw(:,3),'-.k','LineWidth', 2);
h_5y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcru_epu_epunw(:,4),':b','LineWidth', 2);
hzero_epu_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf EPU","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,9)
h_2y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ispls_isplsnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ispls_isplsnw(:,2),'--r','LineWidth', 2);
h_4y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ispls_isplsnw(:,3),'-.k','LineWidth', 2);
h_5y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcru_ispls_isplsnw(:,4),':b','LineWidth', 2);
hzero_is_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-2, 14])
grid on
ylabel('\bf DCRU','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf IS","FontSize",8);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);

saveTightFigure('Figure_3.pdf')

%% Differences in cumulative portfolio returns

figure('Name','DCPR_h12','Color',[1 1 1],'NumberTitle','off','position',[100,100,1300,800]);
subplot(3,3,1)
h_2y_eh=plot(1990+12/12:1/12:2019+10/12,dcpr_eh_nw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_eh=plot(1990+12/12:1/12:2019+10/12,dcpr_eh_nw(:,2),'--r','LineWidth', 2);
h_4y_eh=plot(1990+12/12:1/12:2019+10/12,dcpr_eh_nw(:,3),'-.k','LineWidth', 2);
h_5y_eh=plot(1990+12/12:1/12:2019+10/12,dcpr_eh_nw(:,4),':b','LineWidth', 2);
hzero_eh=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf EH","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
hqq=legend([h_2y_eh h_3y_eh h_4y_eh h_5y_eh], '\bf 2-Year Bond','\bf 3-Year Bond','\bf 4-Year Bond','\bf 5-Year Bond','Location','nw');
set(hqq,'FontSize',8);
set(gca,'FontSize',8);   


subplot(3,3,2)
h_2y_pc=plot(1990+12/12:1/12:2019+10/12,dcpr_pc_pcnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_pc=plot(1990+12/12:1/12:2019+10/12,dcpr_pc_pcnw(:,2),'--r','LineWidth', 2);
h_4y_pc=plot(1990+12/12:1/12:2019+10/12,dcpr_pc_pcnw(:,3),'-.k','LineWidth', 2);
h_5y_pc=plot(1990+12/12:1/12:2019+10/12,dcpr_pc_pcnw(:,4),':b','LineWidth', 2);
hzero_pc=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf PCs","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,3)
h_2y_fb=plot(1990+12/12:1/12:2019+10/12,dcpr_fb_fbnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_fb=plot(1990+12/12:1/12:2019+10/12,dcpr_fb_fbnw(:,2),'--r','LineWidth', 2);
h_4y_fb=plot(1990+12/12:1/12:2019+10/12,dcpr_fb_fbnw(:,3),'-.k','LineWidth', 2);
h_5y_fb=plot(1990+12/12:1/12:2019+10/12,dcpr_fb_fbnw(:,4),':b','LineWidth', 2);
hzero_fb=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf FB","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,4)
h_2y_cp=plot(1990+12/12:1/12:2019+10/12,dcpr_cp_cpnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_cp=plot(1990+12/12:1/12:2019+10/12,dcpr_cp_cpnw(:,2),'--r','LineWidth', 2);
h_4y_cp=plot(1990+12/12:1/12:2019+10/12,dcpr_cp_cpnw(:,3),'-.k','LineWidth', 2);
h_5y_cp=plot(1990+12/12:1/12:2019+10/12,dcpr_cp_cpnw(:,4),':b','LineWidth', 2);
hzero_cp=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf CP","FontSize",8);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,5)
h_2y_ln=plot(1990+12/12:1/12:2019+10/12,dcpr_ln_lnnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_ln=plot(1990+12/12:1/12:2019+10/12,dcpr_ln_lnnw(:,2),'--r','LineWidth', 2);
h_4y_ln=plot(1990+12/12:1/12:2019+10/12,dcpr_ln_lnnw(:,3),'-.k','LineWidth', 2);
h_5y_ln=plot(1990+12/12:1/12:2019+10/12,dcpr_ln_lnnw(:,4),':b','LineWidth', 2);
hzero_ln=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf LN","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,6)
h_2y_cpo=plot(1990+12/12:1/12:2019+10/12,dcpr_cpo_cponw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_cpo=plot(1990+12/12:1/12:2019+10/12,dcpr_cpo_cponw(:,2),'--r','LineWidth', 2);
h_4y_cpo=plot(1990+12/12:1/12:2019+10/12,dcpr_cpo_cponw(:,3),'-.k','LineWidth', 2);
h_5y_cpo=plot(1990+12/12:1/12:2019+10/12,dcpr_cpo_cponw(:,4),':b','LineWidth', 2);
hzero_cpo=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf CPo","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 



subplot(3,3,7)
h_2y_drf=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcpr_drf_drfnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_drf=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcpr_drf_drfnw(:,2),'--r','LineWidth', 2);
h_4y_drf=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcpr_drf_drfnw(:,3),'-.k','LineWidth', 2);
h_5y_drf=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcpr_drf_drfnw(:,4),':b','LineWidth', 2);
hzero_drf=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],zeros(300,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2015M12','FontSize',8);
title("\bf DRF","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,8)
h_2y_epu=plot(1990+12/12:1/12:2019+10/12,dcpr_epu_epunw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_epu=plot(1990+12/12:1/12:2019+10/12,dcpr_epu_epunw(:,2),'--r','LineWidth', 2);
h_4y_epu=plot(1990+12/12:1/12:2019+10/12,dcpr_epu_epunw(:,3),'-.k','LineWidth', 2);
h_5y_epu=plot(1990+12/12:1/12:2019+10/12,dcpr_epu_epunw(:,4),':b','LineWidth', 2);
hzero_epu=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf EPU","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,9)
h_2y_is=plot(1990+12/12:1/12:2019+10/12,dcpr_ispls_isplsnw(:,1),'-g','LineWidth', 2);
hold on 
h_3y_is=plot(1990+12/12:1/12:2019+10/12,dcpr_ispls_isplsnw(:,2),'--r','LineWidth', 2);
h_4y_is=plot(1990+12/12:1/12:2019+10/12,dcpr_ispls_isplsnw(:,3),'-.k','LineWidth', 2);
h_5y_is=plot(1990+12/12:1/12:2019+10/12,dcpr_ispls_isplsnw(:,4),':b','LineWidth', 2);
hzero_is=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.5, 6])
grid on
ylabel('\bf DCPR','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf IS","FontSize",8);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);

saveTightFigure('Figure_4.pdf')
