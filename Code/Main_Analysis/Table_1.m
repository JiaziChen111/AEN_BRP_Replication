%% Table 1. Summary statistics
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


%%  Correlations between individual topic weghts and AEN
Corr_table = nan(14,5);
for i = 1:14
    for j = 1:5
     Corr_table(i,j) = corr(nw_pls(:,j),data_nw(:,1+i))*100;
    end
end
pai_save = pai*100;

%% Summary statistics
TABLE_ss = nan(22,9);
for i = 1:4
    TABLE_ss(i,1:7) =  des_stat_alt(data_all.h12.returns(:,i+1));
    TABLE_ss(18+i,1:7) =  des_stat_alt(nw_pls(:,i+1));
end

for i = 1:14
    TABLE_ss(i+4,1:7) = des_stat_alt(data_nw(:,i+1));
end

% correlation average across maturities
TABLE_ss(5:18,8) =  mean(Corr_table(:,2:end),2);

% pai_save average across maturities
TABLE_ss(5:18,9) = mean(pai_save(:,2:end),2);


writematrix(TABLE_ss(1:4,:), 'Main_Results.xlsx', 'Sheet', 'Table_1', 'Range', 'B4'); % Panel A
writematrix(TABLE_ss(5:18,:), 'Main_Results.xlsx', 'Sheet', 'Table_1', 'Range', 'B9'); % Panel B
writematrix(TABLE_ss(19:22,:), 'Main_Results.xlsx', 'Sheet', 'Table_1', 'Range', 'B24'); % Panel C


%%  Correlations between excess return and AEN
Corr_table_rx = nan(4,1);

    for j = 1:4
     Corr_table_rx(j,1) = corr(nw_pls(1:end-12,j+1),data_all.h12.returns(:,j+1))*100;
    end

writematrix(Corr_table_rx, 'Main_Results.xlsx', 'Sheet', 'Table_1', 'Range', 'I4');

