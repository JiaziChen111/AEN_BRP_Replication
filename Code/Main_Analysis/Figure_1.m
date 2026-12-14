%% Figure 1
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

%% Figure 1
figure('Name','aen and rx','Color',[1 1 1],'NumberTitle','off','position',[100,100,1000,800]);

subplot(2,2,1)
yyaxis left; 
nw_plot_2y = plot([1961+6/12:1/12:1978+8/12,1978+11/12:1/12:2019+10/12],zscore(nw_pls(:,2)),'r','LineWidth',1.5);
hold on 
grid on
ylabel('\bf AEN index')
title('\bf 2-Year')
ax = gca;
ax.YColor = 'red';  
date_NBER=1961+6/12:1/12:2019+10/12;
rshade(date_NBER);

yyaxis right;  
rx_plot_2y = plot(1962+6/12:1/12:2019+10/12,US_regrVar_1961M6_2019M10_LW.h12.returns(:,2),'b-.','LineWidth',1.5);
ylabel('\bf Excess returns (%)')
xlabel('\bf Time: 1961M6-2019M10')
ylim([-20  20])
ax = gca;
ax.YColor = 'blue';  
hqq=legend([nw_plot_2y rx_plot_2y], '\bf AEN index (left)','\bf Excess return (right)','Location','nw');
set(hqq,'FontSize',10);
  

subplot(2,2,2)
yyaxis left; 
nw_plot_3y = plot([1961+6/12:1/12:1978+8/12,1978+11/12:1/12:2019+10/12],zscore(nw_pls(:,3)),'r','LineWidth',1.5);
hold on 
grid on
ylabel('\bf AEN index')
title('\bf 3-Year')
ax = gca;
ax.YColor = 'red';  
date_NBER=1961+6/12:1/12:2019+10/12;
rshade(date_NBER);

yyaxis right;  
rx_plot_3y = plot(1962+6/12:1/12:2019+10/12,US_regrVar_1961M6_2019M10_LW.h12.returns(:,3),'b-.','LineWidth',1.5);
ylabel('\bf Excess returns (%)')
xlabel('\bf Time: 1961M6-2019M10')
ylim([-20  20])
ax = gca;
ax.YColor = 'blue';  

subplot(2,2,3)
yyaxis left; 
nw_plot_4y = plot([1961+6/12:1/12:1978+8/12,1978+11/12:1/12:2019+10/12],zscore(nw_pls(:,4)),'r','LineWidth',1.5);
hold on 
grid on
ylabel('\bf AEN index')
title('\bf 4-Year')
ax = gca;
ax.YColor = 'red';  
date_NBER=1961+6/12:1/12:2019+10/12;
rshade(date_NBER);

yyaxis right;  
rx_plot_4y = plot(1962+6/12:1/12:2019+10/12,US_regrVar_1961M6_2019M10_LW.h12.returns(:,4),'b-.','LineWidth',1.5);
ylabel('\bf Excess returns (%)')
xlabel('\bf Time: 1961M6-2019M10')
ylim([-20  20])
ax = gca;
ax.YColor = 'blue';  


subplot(2,2,4)
yyaxis left; 
nw_plot_5y = plot([1961+6/12:1/12:1978+8/12,1978+11/12:1/12:2019+10/12],zscore(nw_pls(:,5)),'r','LineWidth',1.5);
hold on 
grid on
ylabel('\bf AEN index')
title('\bf 5-Year')
ax = gca;
ax.YColor = 'red';  
date_NBER=1961+6/12:1/12:2019+10/12;
rshade(date_NBER);

yyaxis right;  
rx_plot_5y = plot(1962+6/12:1/12:2019+10/12,US_regrVar_1961M6_2019M10_LW.h12.returns(:,5),'b-.','LineWidth',1.5);
ylabel('\bf Excess returns (%)')
xlabel('\bf Time: 1961M6-2019M10')
ylim([-20  20])
ax = gca;
ax.YColor = 'blue';  

saveTightFigure('Figure_1.pdf')
