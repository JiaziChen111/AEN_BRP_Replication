%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%     DCSPE      %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');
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

%% DCSPE
dcspe_eh_nw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW);

dcspe_pc_pcnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW);

dcspe_fb_fbnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_FB_1990M12_h12_US_LW,Rec_FB_NW_1990M12_h12_US_LW);

dcspe_cp_cpnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_CP_1990M12_h12_US_LW,Rec_CP_NW_1990M12_h12_US_LW);

dcspe_ln_lnnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_LN_1990M12_h12_US_LW,Rec_LN_NW_1990M12_h12_US_LW);

dcspe_cpo_cponw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_CPo_1990M12_h12_US_LW,Rec_CPo_NW_1990M12_h12_US_LW);

dcspe_drf_drfnw = DCSPE(Rec_Actual_1990M12_h12_US_LW([1:25,27:301],:),Rec_DRF_1990M12_h12_US_LW,Rec_DRF_NW_1990M12_h12_US_LW);

dcspe_epu_epunw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_EPU_1990M12_h12_US_LW,Rec_EPU_NW_1990M12_h12_US_LW);

dcspe_is_isnw = DCSPE(Rec_Actual_1990M12_h12_US_LW,Rec_IS_1990M12_h12_US_LW,Rec_IS_NW_1990M12_h12_US_LW);

%% Figure 2
figure('Name','DCSPE_h12','Color',[1 1 1],'NumberTitle','off','position',[100,100,1300,800]);
subplot(3,3,1)
h_2y_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_eh_nw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_eh_nw(:,2)./10000,'--r','LineWidth', 2);
h_4y_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_eh_nw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_eh_nw(:,4)./10000,':b','LineWidth', 2);
hzero_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf EH","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
hqq=legend([h_2y_aen h_3y_aen h_4y_aen h_5y_aen], '\bf 2-Year Bond','\bf 3-Year Bond','\bf 4-Year Bond','\bf 5-Year Bond','Location','best');
set(hqq,'FontSize',8);
set(gca,'FontSize',8);   

subplot(3,3,2)
h_2y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_pc_pcnw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_pc_pcnw(:,2)./10000,'--r','LineWidth', 2);
h_4y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_pc_pcnw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_pc_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_pc_pcnw(:,4)./10000,':b','LineWidth', 2);
hzero_pc_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf PCs","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,3)
h_2y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_fb_fbnw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_fb_fbnw(:,2)./10000,'--r','LineWidth', 2);
h_4y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_fb_fbnw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_fb_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_fb_fbnw(:,4)./10000,':b','LineWidth', 2);
hzero_fb_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf FB","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,4)
h_2y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cp_cpnw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cp_cpnw(:,2)./10000,'--r','LineWidth', 2);
h_4y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cp_cpnw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_cp_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cp_cpnw(:,4)./10000,':b','LineWidth', 2);
hzero_cp_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf CP","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,5)
h_2y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_ln_lnnw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_ln_lnnw(:,2)./10000,'--r','LineWidth', 2);
h_4y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_ln_lnnw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_ln_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_ln_lnnw(:,4)./10000,':b','LineWidth', 2);
hzero_ln_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf LN","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,6)
h_2y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cpo_cponw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cpo_cponw(:,2)./10000,'--r','LineWidth', 2);
h_4y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cpo_cponw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_cpo_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_cpo_cponw(:,4)./10000,':b','LineWidth', 2);
hzero_cpo_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf CPo","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,7)
h_2y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcspe_drf_drfnw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcspe_drf_drfnw(:,2)./10000,'--r','LineWidth', 2);
h_4y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcspe_drf_drfnw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],dcspe_drf_drfnw(:,4)./10000,':b','LineWidth', 2);
hzero_drf_aen=plot([1990+12/12:1/12:1991+12/12,1992+2/12:1/12:2015+12/12],zeros(300,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2015M12','FontSize',8);
title("\bf DRF","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 


subplot(3,3,8)
h_2y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_epu_epunw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_epu_epunw(:,2)./10000,'--r','LineWidth', 2);
h_4y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_epu_epunw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_epu_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_epu_epunw(:,4)./10000,':b','LineWidth', 2);
hzero_epu_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf EPU","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

subplot(3,3,9)
h_2y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_is_isnw(:,1)./10000,'-g','LineWidth', 2);
hold on 
h_3y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_is_isnw(:,2)./10000,'--r','LineWidth', 2);
h_4y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_is_isnw(:,3)./10000,'-.k','LineWidth', 2);
h_5y_is_aen=plot(1990+12/12:1/12:2019+10/12,dcspe_is_isnw(:,4)./10000,':b','LineWidth', 2);
hzero_is_aen=plot(1990+12/12:1/12:2019+10/12,zeros(347,1),':k','LineWidth', 0.01);
xlim([1990,2020]);
ylim([-0.06, 0.16])
grid on
ylabel('\bf DCSPE','FontSize',8);
xlabel('\bf Time: 1990M12-2019M10','FontSize',8);
title("\bf IS","FontSize",8);
date_NBER=1990+12/12:1/12:2019+10/12;
rshade(date_NBER);
set(hqq,'FontSize',8);
set(gca,'FontSize',8); 

saveTightFigure('Figure_2.pdf')
