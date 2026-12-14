%% Construct CPo CPI inflation trend (Cieslak and Povala, 2015, RFS)
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;
addpath('functions');
addpath('data');
%% CPILFESL: Consumer Price Index for All Urban Consumers: 
%  All Items Less Food and Energy in U.S. City Average, Index 1982-1984=100, Monthly, Seasonally Adjusted
CPI= readmatrix('CPILFESL.xls','Sheet','FRED Graph','Range','B13:B816'); % 1957M1-2023M12 (already accunt for publication lage)
% CPI inflation rate: year-over-year
CPI_YOY=[(1958+1/12:1/12:2023+12/12)',(log(CPI(12+1:end,1))-log(CPI(1:end-12,1)))*100]; % 1958M1-2023M12
%% Dynamic moving average of past inflation
v=0.987; % constant learning parameter
N=120;
v_power=NaN(1,121); 
v_power(1,121)=1;
for i=120:-1:1
    v_power(1,121-i)=v^(i);  % v^(120,119,118,...,3,2,1)
end

T=size(CPI_YOY,1);
T_1961M6=size(CPI_YOY(42:end,1),1); % 1961M6-2023M12
pi_trend=NaN(T_1961M6,2);
pi_trend(:,1)=CPI_YOY(42:end,1);
for i=1:T-120                       %1/sum(v_power): similar to Bauer and Hamilton(2018,RFS)
    pi_trend(79+i,2)=v_power*CPI_YOY(i:120+i,2)/sum(v_power); % 1968M1-2023M12, moving avering over past 10 years
end

% 1961M6-1967M12
for i=1:79                          %1/sum(v_power(1,81-i:121)): similar to Bauer and Hamilton(2018,RFS)
    pi_trend(i,2)=v_power(1,81-i:121)*CPI_YOY(1:41+i,2)/sum(v_power(1,81-i:121)); % 1961M6-1967M12
end
%% Save the results 1961M6-2019M10
CPo_updated_trend_1961M6_2019M10=pi_trend(1:701,:);
save('.\data\CPo_updated_trend_1961M6_2019M10','CPo_updated_trend_1961M6_2019M10');

%% plot trend inflation
figure('Name','CPo','Color',[1 1 1],'NumberTitle','off','position',[5,5,1500,800]);
CPo=plot(1961+6/12:1/12:2023+12/12,pi_trend(:,2),'r','LineWidth',2);
grid on 
hold on 
xlabel('\bf Time: 1961M6-2023M12','FontSize',13);
ylabel('\bf Percent (%)','FontSize',13);
title('\bf Trend inflation','FontSize',13)
set(gca, 'LooseInset', [0,0,0,0]); %消除白边

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  LW data: 1961M6-2019M10   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    Maturity: 1M-60M        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;
addpath('functions');    
addpath('data');

%% LW Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
% Trend inflation, CPo updated
load('CPo_updated_trend_1961M6_2019M10.mat')
% Excess return
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;
%% maturity-specific cycle caculation: 1961M6-2019M10, detrend
yield_1Y_5Y=data_LW(1:end,13:12:61);
cycle_1Y_5Y=NaN(size(CPo_updated_trend_1961M6_2019M10,1)-12,5);
for i=1:5
    reg_trend=fitlm(CPo_updated_trend_1961M6_2019M10(1:end-12,2),yield_1Y_5Y(1:end-12,i));
    cycle_1Y_5Y(:,i)=reg_trend.Residuals.Raw;
end

%% average of duration-standardized excess returns across maturities: 2Y,3Y,...,20Y
rx_h12=US_regrVar_1961M6_2019M10_LW.h12.returns(1:end,2:5);% 1962M6-2019M10, 2Y-5Y
dura_ave=[1/2,1/3,1/4,1/5];
rx_h12_dura_ave=NaN(689,1); % 1962M6-2019M10
for i=1:689 % 1962M6-2019M10
    rx_h12_dura_ave(i,1)=mean(dura_ave.*rx_h12(i,:));
end

cycle_ave=mean(cycle_1Y_5Y(:,2:5),2); % 2-5Y average

rx_predict=fitlm([cycle_ave, cycle_1Y_5Y(:,1)],rx_h12_dura_ave);

CPo_cf=rx_predict.Fitted;

%% Save the results 1961M6-2019M10
CPo_cf_1961M6_2019M10=[CPo_updated_trend_1961M6_2019M10(1:end-12,1),CPo_cf];
save('.\data\CPo_cf_1961M6_2019M10','CPo_cf_1961M6_2019M10');

%% Cieslak and Povala(2015,RFS): Single return-forecasting factor, cf_t
rx_predict_2Y_cf=fitlm(CPo_cf,rx_h12(:,1));
rx_predict_3Y_cf=fitlm(CPo_cf,rx_h12(:,2));
rx_predict_4Y_cf=fitlm(CPo_cf,rx_h12(:,3));
rx_predict_5Y_cf=fitlm(CPo_cf,rx_h12(:,4));

