%% Insample predictive regressions: Macroeconomic variables
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

data_cfnai=readmatrix('cfnai-realtime-3-xlsx.xlsx','Sheet','cfnai_realtime','Range','T2:T633'); % 1967M3-2019M10

%% PLS two steps
% 1978M9-1978M10, narratives missing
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
%% Contemporaneous correlation between AEN and CFNAI (1967M3-2019M10)
Rho_cfnai=nan(2,4);
for i=1:4
   [Rho_cfnai(1,i),Rho_cfnai(2,i)]=corr(nw_pls(end-632+1:end,i+1),data_cfnai);
end
% Rho:      -0.1304   -0.1413   -0.1497   -0.1534
% p_value:  0.0010    0.0004    0.0002    0.0001
%% Macro variables

% Unemployment rate
data_unemp = readmatrix('UNRATE.xlsx','Sheet','Monthly','Range','B175:B863');
unemp = data_unemp([1:207,210:end],:);

clc
[tat_2y_unemp]=lin_reg(zscore(nw_pls(1:end-12,2)),unemp,1); % 2Y
[tat_3y_unemp]=lin_reg(zscore(nw_pls(1:end-12,3)),unemp,1); % 3Y
[tat_4y_unemp]=lin_reg(zscore(nw_pls(1:end-12,4)),unemp,1); % 4Y
[tat_5y_unemp]=lin_reg(zscore(nw_pls(1:end-12,5)),unemp,1); % 5Y

% All Employees, Total Nonfarm
data_payroll = readmatrix('PAYEMS.xlsx','Sheet','Monthly','Range','B271:B971');
data_payroll_g = [(1962+6/12:1/12:2019+10/12)',(log(data_payroll(13:end,1)) - log(data_payroll(1:end-12,1)))*100];
payroll_g = data_payroll_g([1:207,210:end],:);

clc
[tat_2y_payrollg]=lin_reg(zscore(nw_pls(1:end-12,2)),payroll_g(:,2),1); % 2Y
[tat_3y_payrollg]=lin_reg(zscore(nw_pls(1:end-12,3)),payroll_g(:,2),1); % 3Y
[tat_4y_payrollg]=lin_reg(zscore(nw_pls(1:end-12,4)),payroll_g(:,2),1); % 4Y
[tat_5y_payrollg]=lin_reg(zscore(nw_pls(1:end-12,5)),payroll_g(:,2),1); % 5Y

% GDP 
data_gdp = readmatrix('GDP.xlsx','Sheet','Quarterly','Range','B60:B294'); % 1961Q2-2019Q4
time_q = 1961+2/4:1/4:2019+4/4;
time_m = 1961+6/12:1/12:2019+12/12;
data_gdp_m = interp1(time_q,data_gdp,time_m);

data_gdp_g_m = ((log(data_gdp_m(1,13:end-2)) - log(data_gdp_m(1,1:end-14)))*100)';
gdp_g = data_gdp_g_m([1:207,210:end],1);
clc
[tat_2y_gdp_g]=lin_reg(zscore(nw_pls(1:end-12,2)),gdp_g,1); % 2Y
[tat_3y_gdp_g]=lin_reg(zscore(nw_pls(1:end-12,3)),gdp_g,1); % 3Y
[tat_4y_gdp_g]=lin_reg(zscore(nw_pls(1:end-12,4)),gdp_g,1); % 4Y
[tat_5y_gdp_g]=lin_reg(zscore(nw_pls(1:end-12,5)),gdp_g,1); % 5Y

% the "Help Wanted Advertising in Newspapers (HELP)": Composite HELP Wanted index
data_help =  readmatrix('Data_Composite_HELP.xlsx','Sheet','HELP','Range','A135:C835');
help_r = data_help([13:219,222:end],3);  % ratio
clc
[tat_2y_help_r]=lin_reg(zscore(nw_pls(1:end-12,2)),help_r,1); % 2Y
[tat_3y_help_r]=lin_reg(zscore(nw_pls(1:end-12,3)),help_r,1); % 3Y
[tat_4y_help_r]=lin_reg(zscore(nw_pls(1:end-12,4)),help_r,1); % 4Y
[tat_5y_help_r]=lin_reg(zscore(nw_pls(1:end-12,5)),help_r,1); % 5Y


TABLE  = nan(12,4);
% monthly GDP growth rate
TABLE(1:3,1) = [tat_2y_gdp_g(1,1:2)';tat_2y_gdp_g(1,end)*100];
TABLE(1:3,2) = [tat_3y_gdp_g(1,1:2)';tat_3y_gdp_g(1,end)*100];
TABLE(1:3,3) = [tat_4y_gdp_g(1,1:2)';tat_4y_gdp_g(1,end)*100];
TABLE(1:3,4) = [tat_5y_gdp_g(1,1:2)';tat_5y_gdp_g(1,end)*100];

% The composite HWI index over 1951Q1-200Q4 was converted in units of job openings rate, ie #V/(size of the Labor Force).
TABLE(4:6,1) = [tat_2y_help_r(1,1:2)';tat_2y_help_r(1,end)*100];
TABLE(4:6,2) = [tat_3y_help_r(1,1:2)';tat_3y_help_r(1,end)*100];
TABLE(4:6,3) = [tat_4y_help_r(1,1:2)';tat_4y_help_r(1,end)*100];
TABLE(4:6,4) = [tat_5y_help_r(1,1:2)';tat_5y_help_r(1,end)*100];

% the nonfarm payroll growth (Payroll Growth)
TABLE(7:9,1) = [tat_2y_payrollg(1,1:2)';tat_2y_payrollg(1,end)*100];
TABLE(7:9,2) = [tat_3y_payrollg(1,1:2)';tat_3y_payrollg(1,end)*100];
TABLE(7:9,3) = [tat_4y_payrollg(1,1:2)';tat_4y_payrollg(1,end)*100];
TABLE(7:9,4) = [tat_5y_payrollg(1,1:2)';tat_5y_payrollg(1,end)*100];

% the unemployment rate
TABLE(10:12,1) = [tat_2y_unemp(1,1:2)';tat_2y_unemp(1,end)*100];
TABLE(10:12,2) = [tat_3y_unemp(1,1:2)';tat_3y_unemp(1,end)*100];
TABLE(10:12,3) = [tat_4y_unemp(1,1:2)';tat_4y_unemp(1,end)*100];
TABLE(10:12,4) = [tat_5y_unemp(1,1:2)';tat_5y_unemp(1,end)*100];

%% Save results
[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 
rowsToProcess = 2:3:11;

for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['(', num2str(TABLE(rowIdx, j), '%.3f'), ')'];
        end
    end
end

writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_7', 'Range', 'C3');
