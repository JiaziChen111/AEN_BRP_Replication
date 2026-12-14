%% US (LW): 1961M6-2019M10, In-sample predictive regressions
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
data_all.h1.PC3_std = data_all.h1.PC3_std([1:207,210:end],:);

data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
data_all.h12.PC3_std = data_all.h12.PC3_std([1:207,210:end],:);
data_all.h12.PC3_std_all = data_all.h12.PC3_std_all([1:207,210:end],:);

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

%% In-sample predictive regressions
% Wei and Wright(2013,JAE): Reverse Regression Delta Method 

% normalization
nw_std_h12=zscore(nw_pls(1:end-12,:));
nw_std_h12_all=zscore(nw_pls(1:end,:));

% (1) AEN only
[tat_h12_2y_nw]=lin_reg_RRDM(nw_std_h12(:,2),data_all.h12.returns(:,2)*12/12,...
    nw_std_h12_all(:,2),[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_nw]=lin_reg_RRDM(nw_std_h12(:,3),data_all.h12.returns(:,3)*12/12,...
    nw_std_h12_all(:,3),[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_nw]=lin_reg_RRDM(nw_std_h12(:,4),data_all.h12.returns(:,4)*12/12,...
    nw_std_h12_all(:,4),[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_nw]=lin_reg_RRDM(nw_std_h12(:,5),data_all.h12.returns(:,5)*12/12,...
    nw_std_h12_all(:,5),[NaN;data_all.h1.returns(:,6)],12); % 5Y


% (2) PC1, PC2, PC3 only
[tat_h12_2y_pc]=lin_reg_RRDM(data_all.h12.PC3_std(:,2:4),data_all.h12.returns(:,2)*12/12,...
    data_all.h12.PC3_std_all(:,2:4),[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_pc]=lin_reg_RRDM(data_all.h12.PC3_std(:,2:4),data_all.h12.returns(:,3)*12/12,...
    data_all.h12.PC3_std_all(:,2:4),[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_pc]=lin_reg_RRDM(data_all.h12.PC3_std(:,2:4),data_all.h12.returns(:,4)*12/12,...
    data_all.h12.PC3_std_all(:,2:4),[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_pc]=lin_reg_RRDM(data_all.h12.PC3_std(:,2:4),data_all.h12.returns(:,5)*12/12,...
    data_all.h12.PC3_std_all(:,2:4),[NaN;data_all.h1.returns(:,6)],12); % 5Y


% (3) PC1, PC2, PC3 + AEN
[tat_h12_2y_pc_nw]=lin_reg_RRDM([data_all.h12.PC3_std(:,2:4),nw_std_h12(:,2)],data_all.h12.returns(:,2)*12/12,...
    [data_all.h12.PC3_std_all(:,2:4),nw_std_h12_all(:,2)],[NaN;data_all.h1.returns(:,3)],12); % 2Y
[tat_h12_3y_pc_nw]=lin_reg_RRDM([data_all.h12.PC3_std(:,2:4),nw_std_h12(:,3)],data_all.h12.returns(:,3)*12/12,...
    [data_all.h12.PC3_std_all(:,2:4),nw_std_h12_all(:,3)],[NaN;data_all.h1.returns(:,4)],12); % 3Y
[tat_h12_4y_pc_nw]=lin_reg_RRDM([data_all.h12.PC3_std(:,2:4),nw_std_h12(:,4)],data_all.h12.returns(:,4)*12/12,...
    [data_all.h12.PC3_std_all(:,2:4),nw_std_h12_all(:,4)],[NaN;data_all.h1.returns(:,5)],12); % 4Y
[tat_h12_5y_pc_nw]=lin_reg_RRDM([data_all.h12.PC3_std(:,2:4),nw_std_h12(:,5)],data_all.h12.returns(:,5)*12/12,...
    [data_all.h12.PC3_std_all(:,2:4),nw_std_h12_all(:,5)],[NaN;data_all.h1.returns(:,6)],12); % 5Y



TABLE_h12_2y = nan(9,3); TABLE_h12_3y = nan(9,3); TABLE_h12_4y = nan(9,3); TABLE_h12_5y = nan(9,3);

TABLE_h12_2y(:,1) = [tat_h12_2y_nw(1,1:2)';nan(3*2,1);tat_h12_2y_nw(1,4)*100];
TABLE_h12_2y(:,2) = [nan(2*1,1);tat_h12_2y_pc(1,1:2)';tat_h12_2y_pc(2,1:2)';tat_h12_2y_pc(3,1:2)';tat_h12_2y_pc(1,4)*100];
TABLE_h12_2y(:,3) = [tat_h12_2y_pc_nw(4,1:2)';tat_h12_2y_pc_nw(1,1:2)';tat_h12_2y_pc_nw(2,1:2)';tat_h12_2y_pc_nw(3,1:2)';tat_h12_2y_pc_nw(1,4)*100];

TABLE_h12_3y(:,1) = [tat_h12_3y_nw(1,1:2)';nan(3*2,1);tat_h12_3y_nw(1,4)*100];
TABLE_h12_3y(:,2) = [nan(2*1,1);tat_h12_3y_pc(1,1:2)';tat_h12_3y_pc(2,1:2)';tat_h12_3y_pc(3,1:2)';tat_h12_3y_pc(1,4)*100];
TABLE_h12_3y(:,3) = [tat_h12_3y_pc_nw(4,1:2)';tat_h12_3y_pc_nw(1,1:2)';tat_h12_3y_pc_nw(2,1:2)';tat_h12_3y_pc_nw(3,1:2)';tat_h12_3y_pc_nw(1,4)*100];

TABLE_h12_4y(:,1) = [tat_h12_4y_nw(1,1:2)';nan(3*2,1);tat_h12_4y_nw(1,4)*100];
TABLE_h12_4y(:,2) = [nan(2*1,1);tat_h12_4y_pc(1,1:2)';tat_h12_4y_pc(2,1:2)';tat_h12_4y_pc(3,1:2)';tat_h12_4y_pc(1,4)*100];
TABLE_h12_4y(:,3) = [tat_h12_4y_pc_nw(4,1:2)';tat_h12_4y_pc_nw(1,1:2)';tat_h12_4y_pc_nw(2,1:2)';tat_h12_4y_pc_nw(3,1:2)';tat_h12_4y_pc_nw(1,4)*100];

TABLE_h12_5y(:,1) = [tat_h12_5y_nw(1,1:2)';nan(3*2,1);tat_h12_5y_nw(1,4)*100];
TABLE_h12_5y(:,2) = [nan(2*1,1);tat_h12_5y_pc(1,1:2)';tat_h12_5y_pc(2,1:2)';tat_h12_5y_pc(3,1:2)';tat_h12_5y_pc(1,4)*100];
TABLE_h12_5y(:,3) = [tat_h12_5y_pc_nw(4,1:2)';tat_h12_5y_pc_nw(1,1:2)';tat_h12_5y_pc_nw(2,1:2)';tat_h12_5y_pc_nw(3,1:2)';tat_h12_5y_pc_nw(1,4)*100];

%% Save results

[rows, cols] = size(TABLE_h12_2y);

cellTable_h12_2y = num2cell(TABLE_h12_2y); 
cellTable_h12_3y = num2cell(TABLE_h12_3y); 
cellTable_h12_4y = num2cell(TABLE_h12_4y); 
cellTable_h12_5y = num2cell(TABLE_h12_5y); 

rowsToProcess = [2, 4, 6, 8];

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i);
    for j = 1:cols
        if ~isnan(TABLE_h12_2y(rowIdx, j)) 
            cellTable_h12_2y{rowIdx, j} = ['(', num2str(TABLE_h12_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_h12_3y{rowIdx, j} = ['(', num2str(TABLE_h12_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_h12_4y{rowIdx, j} = ['(', num2str(TABLE_h12_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_h12_5y{rowIdx, j} = ['(', num2str(TABLE_h12_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end


numCols = size(cellTable_h12_2y, 2);
middleRow = num2cell(nan(1, numCols));

cellTable_h12_2y1 = [cellTable_h12_2y(1:2,:);middleRow;cellTable_h12_2y(3:end,:)];
cellTable_h12_3y1 = [cellTable_h12_3y(1:2,:);middleRow;cellTable_h12_3y(3:end,:)];
cellTable_h12_4y1 = [cellTable_h12_4y(1:2,:);middleRow;cellTable_h12_4y(3:end,:)];
cellTable_h12_5y1 = [cellTable_h12_5y(1:2,:);middleRow;cellTable_h12_5y(3:end,:)];


writecell(cellTable_h12_2y1, 'Main_Results.xlsx', 'Sheet', 'Table_2', 'Range', 'B4');
writecell(cellTable_h12_3y1, 'Main_Results.xlsx', 'Sheet', 'Table_2', 'Range', 'F4');
writecell(cellTable_h12_4y1, 'Main_Results.xlsx', 'Sheet', 'Table_2', 'Range', 'J4');
writecell(cellTable_h12_5y1, 'Main_Results.xlsx', 'Sheet', 'Table_2', 'Range', 'N4');
