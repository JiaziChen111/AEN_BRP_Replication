%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%   
%%%%%      Annual Non-overlapping samples
%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

rx_1962M6_2019M6_h12 = nan(58,5); 
rx_1962M7_2019M7_h12 = nan(58,5);
rx_1962M8_2019M8_h12 = nan(58,5);
rx_1962M9_2019M9_h12 = nan(58,5);
rx_1962M10_2019M10_h12 = nan(58,5);
for i=1:58
    rx_1962M6_2019M6_h12(i,:) = data_all.h12.returns(12*(i-1)+1,:); % M6
    rx_1962M7_2019M7_h12(i,:) = data_all.h12.returns(12*(i-1)+2,:); % M7
    rx_1962M8_2019M8_h12(i,:) = data_all.h12.returns(12*(i-1)+3,:); % M8
    rx_1962M9_2019M9_h12(i,:) = data_all.h12.returns(12*(i-1)+4,:); % M9
    rx_1962M10_2019M10_h12(i,:) = data_all.h12.returns(12*(i-1)+5,:); % M10
end


rx_1962M11_2018M11_h12 = nan(57,5);
rx_1962M12_2018M12_h12 = nan(57,5);
rx_1963M1_2019M1_h12 = nan(57,5);
rx_1963M2_2019M2_h12 = nan(57,5);
rx_1963M3_2019M3_h12 = nan(57,5);
rx_1963M4_2019M4_h12 = nan(57,5);
rx_1963M5_2019M5_h12 = nan(57,5);
for i=1:57
    rx_1962M11_2018M11_h12(i,:) = data_all.h12.returns(12*(i-1)+6,:); % M11
    rx_1962M12_2018M12_h12(i,:) = data_all.h12.returns(12*(i-1)+7,:); % M12
    rx_1963M1_2019M1_h12(i,:) = data_all.h12.returns(12*(i-1)+8,:); % M1
    rx_1963M2_2019M2_h12(i,:) = data_all.h12.returns(12*(i-1)+9,:); % M2
    rx_1963M3_2019M3_h12(i,:) = data_all.h12.returns(12*(i-1)+10,:); % M3
    rx_1963M4_2019M4_h12(i,:) = data_all.h12.returns(12*(i-1)+11,:); % M4
    rx_1963M5_2019M5_h12(i,:) = data_all.h12.returns(12*(i-1)+12,:); % M5
end


%% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:O1785");
nw_add_1978M9=[197809,nan(1,14)];
nw_add_1978M10=[197810,nan(1,14)];
data_nw_add = [data_nw(1:207,:);nw_add_1978M9;nw_add_1978M10;data_nw(208:end,:)];

nw_1961M6_2019M6 = nan(59,15);
nw_1961M7_2019M7 = nan(59,15);
nw_1961M8_2019M8 = nan(59,15);
nw_1961M9_2019M9 = nan(59,15);
nw_1961M10_2019M10 = nan(59,15);

for i=1:59
    nw_1961M6_2019M6(i,:) = data_nw_add(12*(i-1)+1,:); % M6
    nw_1961M7_2019M7(i,:) = data_nw_add(12*(i-1)+2,:); % M7
    nw_1961M8_2019M8(i,:) = data_nw_add(12*(i-1)+3,:); % M8
    nw_1961M9_2019M9(i,:) = data_nw_add(12*(i-1)+4,:); % M9
    nw_1961M10_2019M10(i,:) = data_nw_add(12*(i-1)+5,:); % M10
end

nw_1961M11_2018M11 = nan(58,15);
nw_1961M12_2018M12 = nan(58,15);
nw_1962M1_2019M1 = nan(58,15);
nw_1962M2_2019M2 = nan(58,15);
nw_1962M3_2019M3 = nan(58,15);
nw_1962M4_2019M4 = nan(58,15);
nw_1962M5_2019M5 = nan(58,15);

for i=1:58
    nw_1961M11_2018M11(i,:) = data_nw_add(12*(i-1)+6,:); % M11
    nw_1961M12_2018M12(i,:) = data_nw_add(12*(i-1)+7,:); % M12
    nw_1962M1_2019M1(i,:) = data_nw_add(12*(i-1)+8,:); % M1
    nw_1962M2_2019M2(i,:) = data_nw_add(12*(i-1)+9,:); % M2
    nw_1962M3_2019M3(i,:) = data_nw_add(12*(i-1)+10,:); % M3
    nw_1962M4_2019M4(i,:) = data_nw_add(12*(i-1)+11,:); % M4
    nw_1962M5_2019M5(i,:) = data_nw_add(12*(i-1)+12,:); % M5
end


%% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M


yield_1961M6_2019M6 = nan(59,61);
yield_1961M7_2019M7 = nan(59,61);
yield_1961M8_2019M8 = nan(59,61);
yield_1961M9_2019M9 = nan(59,61);
yield_1961M10_2019M10 = nan(59,61);

for i=1:59
    yield_1961M6_2019M6(i,:) = data_LW(12*(i-1)+1,:); % M6
    yield_1961M7_2019M7(i,:) = data_LW(12*(i-1)+2,:); % M7
    yield_1961M8_2019M8(i,:) = data_LW(12*(i-1)+3,:); % M8
    yield_1961M9_2019M9(i,:) = data_LW(12*(i-1)+4,:); % M9
    yield_1961M10_2019M10(i,:) = data_LW(12*(i-1)+5,:); % M10
end

yield_1961M11_2018M11 = nan(58,61);
yield_1961M12_2018M12 = nan(58,61);
yield_1962M1_2019M1 = nan(58,61);
yield_1962M2_2019M2 = nan(58,61);
yield_1962M3_2019M3 = nan(58,61);
yield_1962M4_2019M4 = nan(58,61);
yield_1962M5_2019M5 = nan(58,61);

for i=1:58
    yield_1961M11_2018M11(i,:) = data_LW(12*(i-1)+6,:); % M11
    yield_1961M12_2018M12(i,:) = data_LW(12*(i-1)+7,:); % M12
    yield_1962M1_2019M1(i,:) = data_LW(12*(i-1)+8,:); % M1
    yield_1962M2_2019M2(i,:) = data_LW(12*(i-1)+9,:); % M2
    yield_1962M3_2019M3(i,:) = data_LW(12*(i-1)+10,:); % M3
    yield_1962M4_2019M4(i,:) = data_LW(12*(i-1)+11,:); % M4
    yield_1962M5_2019M5(i,:) = data_LW(12*(i-1)+12,:); % M5
end

%% Construct regressors: PCs and AEN

% M6, M7, M8
rx_59=nan(58,5,3); nw_59=nan(59,15,3); yield_59=nan(59,61,3);
rx_59(:,:,1)=rx_1962M6_2019M6_h12; nw_59(:,:,1)=nw_1961M6_2019M6;yield_59(:,:,1)=yield_1961M6_2019M6; % M6
rx_59(:,:,2)=rx_1962M7_2019M7_h12; nw_59(:,:,2)=nw_1961M7_2019M7;yield_59(:,:,2)=yield_1961M7_2019M7; % M7
rx_59(:,:,3)=rx_1962M8_2019M8_h12; nw_59(:,:,3)=nw_1961M8_2019M8;yield_59(:,:,3)=yield_1961M8_2019M8; % M8
% M9, M10, M11, M12, M1, M2, M3, M4, M5
rx_58=nan(57,5,9); nw_58=nan(58,15,9); yield_58=nan(58,61,9);
% M9
rx_58(:,:,1)=rx_1962M9_2019M9_h12([1:17,19:end],:); 
nw_58(:,:,1)=nw_1961M9_2019M9([1:17,19:end],:);
yield_58(:,:,1)=yield_1961M9_2019M9([1:17,19:end],:);
% M10
rx_58(:,:,2)=rx_1962M10_2019M10_h12([1:17,19:end],:); 
nw_58(:,:,2)=nw_1961M10_2019M10([1:17,19:end],:);
yield_58(:,:,2)=yield_1961M10_2019M10([1:17,19:end],:);
rx_58(:,:,3)=rx_1962M11_2018M11_h12; nw_58(:,:,3)=nw_1961M11_2018M11; yield_58(:,:,3)=yield_1961M11_2018M11; %M11
rx_58(:,:,4)=rx_1962M12_2018M12_h12; nw_58(:,:,4)=nw_1961M12_2018M12; yield_58(:,:,4)=yield_1961M12_2018M12; %M12
rx_58(:,:,5)=rx_1963M1_2019M1_h12; nw_58(:,:,5)=nw_1962M1_2019M1; yield_58(:,:,5)=yield_1962M1_2019M1; %M1
rx_58(:,:,6)=rx_1963M2_2019M2_h12; nw_58(:,:,6)=nw_1962M2_2019M2; yield_58(:,:,6)=yield_1962M2_2019M2; %M2
rx_58(:,:,7)=rx_1963M3_2019M3_h12; nw_58(:,:,7)=nw_1962M3_2019M3; yield_58(:,:,7)=yield_1962M3_2019M3; %M3
rx_58(:,:,8)=rx_1963M4_2019M4_h12; nw_58(:,:,8)=nw_1962M4_2019M4; yield_58(:,:,8)=yield_1962M4_2019M4; %M4
rx_58(:,:,9)=rx_1963M5_2019M5_h12; nw_58(:,:,9)=nw_1962M5_2019M5; yield_58(:,:,9)=yield_1962M5_2019M5; %M5

nw_pls_59=nan(58,4,3); pc_59=nan(58,3,3); % Year, Maturity, Month

for i=1:3 % M6, M7, M8

    T = size(nw_59(:,:,i),1);
    h = 1; % 1-year holding/investing horizon
    y_temp = rx_59(:,2:5,i);
    nw_t = nw_59(1:T-h,2:end); 
    N = size(nw_t,2);
    nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
        for n = 1:N
            nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
            x_t = nw_t_s(:,n);
            % nw_j,t-12;  rx_t,m
            beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(1:end-h,j)]);
            pai(n) = beta(end);
        end
        for t = 1:T-h
            beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
            nw_pls_59(t,j,i) = beta_temp(end);
        end
    end
    % PCs
    [~,score_transi,~] = pca(yield_59(1:end-1,2:61,i),'Centered',false);
    pc_transi=PC_std(score_transi,3);
    pc_59(:,:,i)=[pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];
end


nw_pls_59=nan(58,4,3); pc_59=nan(58,3,3); % Year, Maturity, Month

for i=1:3 % M6, M7, M8

    T = size(nw_59(:,:,i),1);
    h = 1; % 1-year holding/investing horizon
    y_temp = rx_59(:,2:5,i);
    nw_t = nw_59(1:T-h,2:end); 
    N = size(nw_t,2);
    nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
        for n = 1:N
            nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
            x_t = nw_t_s(:,n);
            % nw_j,t-12;  rx_t,m
            beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(1:end-h,j)]);
            pai(n) = beta(end);
        end
        for t = 1:T-h
            beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
            nw_pls_59(t,j,i) = beta_temp(end);
        end
    end
    % PCs
    [~,score_transi,~] = pca(yield_59(1:end-1,2:61,i),'Centered',false);
    pc_transi=PC_std(score_transi,3);
    pc_59(:,:,i)=[pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];
end


nw_pls_58=nan(57,4,3); pc_58=nan(57,3,3); % Year, Maturity, Month

for i=1:9 % M9, M10, M11, M12, M1, M2, M3, M4, M5

    T = size(nw_58(:,:,i),1);
    h = 1; % 1-year holding/investing horizon
    y_temp = rx_58(:,2:5,i);
    nw_t = nw_58(1:T-h,2:end); 
    N = size(nw_t,2);
    nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
        for n = 1:N
            nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
            x_t = nw_t_s(:,n);
            % nw_j,t-1;  rx_t,m
            beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(1:end-h,j)]);
            pai(n) = beta(end);
        end
        for t = 1:T-h
            beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
            nw_pls_58(t,j,i) = beta_temp(end);
        end
    end
    % PCs
    [~,score_transi,~] = pca(yield_58(1:end-1,2:61,i),'Centered',false);
    pc_transi=PC_std(score_transi,3);
    pc_58(:,:,i)=[pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];
end

%% Annual Non-overlapping regress results
tat_h1_2y_nw_ave = zeros(1,3); tat_h1_2y_pc_ave = zeros(3,3); tat_h1_2y_pcnw_ave = zeros(4,3);
tat_h1_3y_nw_ave = zeros(1,3); tat_h1_3y_pc_ave = zeros(3,3); tat_h1_3y_pcnw_ave = zeros(4,3);
tat_h1_4y_nw_ave = zeros(1,3); tat_h1_4y_pc_ave = zeros(3,3); tat_h1_4y_pcnw_ave = zeros(4,3);
tat_h1_5y_nw_ave = zeros(1,3); tat_h1_5y_pc_ave = zeros(3,3); tat_h1_5y_pcnw_ave = zeros(4,3);

for i=1:3
    % AEN only
    [tat_h1_2y_nw]=lin_reg(zscore(nw_pls_59(:,1,i)),rx_59(:,2,i),1); % 2Y
    [tat_h1_3y_nw]=lin_reg(zscore(nw_pls_59(:,2,i)),rx_59(:,3,i),1); % 3Y
    [tat_h1_4y_nw]=lin_reg(zscore(nw_pls_59(:,3,i)),rx_59(:,4,i),1); % 4Y
    [tat_h1_5y_nw]=lin_reg(zscore(nw_pls_59(:,4,i)),rx_59(:,5,i),1); % 5Y
    tat_h1_2y_nw_ave=tat_h1_2y_nw_ave+tat_h1_2y_nw(:,[1,2,4]);
    tat_h1_3y_nw_ave=tat_h1_3y_nw_ave+tat_h1_3y_nw(:,[1,2,4]);
    tat_h1_4y_nw_ave=tat_h1_4y_nw_ave+tat_h1_4y_nw(:,[1,2,4]);
    tat_h1_5y_nw_ave=tat_h1_5y_nw_ave+tat_h1_5y_nw(:,[1,2,4]);
    % PCs only
    [tat_h1_2y_pc]=lin_reg(pc_59(:,:,i),rx_59(:,2,i),1); % 2Y
    [tat_h1_3y_pc]=lin_reg(pc_59(:,:,i),rx_59(:,3,i),1); % 3Y
    [tat_h1_4y_pc]=lin_reg(pc_59(:,:,i),rx_59(:,4,i),1); % 4Y
    [tat_h1_5y_pc]=lin_reg(pc_59(:,:,i),rx_59(:,5,i),1);% 5Y
    tat_h1_2y_pc_ave=tat_h1_2y_pc_ave+tat_h1_2y_pc(:,[1,2,4]);
    tat_h1_3y_pc_ave=tat_h1_3y_pc_ave+tat_h1_3y_pc(:,[1,2,4]);
    tat_h1_4y_pc_ave=tat_h1_4y_pc_ave+tat_h1_4y_pc(:,[1,2,4]);
    tat_h1_5y_pc_ave=tat_h1_5y_pc_ave+tat_h1_5y_pc(:,[1,2,4]);
    % PCs+AEN 
    [tat_h1_2y_pcnw]=lin_reg([zscore(nw_pls_59(:,1,i)),pc_59(:,:,i)],rx_59(:,2,i),1); % 2Y
    [tat_h1_3y_pcnw]=lin_reg([zscore(nw_pls_59(:,2,i)),pc_59(:,:,i)],rx_59(:,3,i),1); % 3Y
    [tat_h1_4y_pcnw]=lin_reg([zscore(nw_pls_59(:,3,i)),pc_59(:,:,i)],rx_59(:,4,i),1); % 4Y
    [tat_h1_5y_pcnw]=lin_reg([zscore(nw_pls_59(:,4,i)),pc_59(:,:,i)],rx_59(:,5,i),1); % 5Y
    tat_h1_2y_pcnw_ave=tat_h1_2y_pcnw_ave+tat_h1_2y_pcnw(:,[1,2,4]);
    tat_h1_3y_pcnw_ave=tat_h1_3y_pcnw_ave+tat_h1_3y_pcnw(:,[1,2,4]);
    tat_h1_4y_pcnw_ave=tat_h1_4y_pcnw_ave+tat_h1_4y_pcnw(:,[1,2,4]);
    tat_h1_5y_pcnw_ave=tat_h1_5y_pcnw_ave+tat_h1_5y_pcnw(:,[1,2,4]);
end


for i=1:9
 
    % AEN only
    [tat_h1_2y_nw]=lin_reg(zscore(nw_pls_58(:,1,i)),rx_58(:,2,i),1); % 2Y
    [tat_h1_3y_nw]=lin_reg(zscore(nw_pls_58(:,2,i)),rx_58(:,3,i),1); % 3Y
    [tat_h1_4y_nw]=lin_reg(zscore(nw_pls_58(:,3,i)),rx_58(:,4,i),1); % 4Y
    [tat_h1_5y_nw]=lin_reg(zscore(nw_pls_58(:,4,i)),rx_58(:,5,i),1); % 5Y
    tat_h1_2y_nw_ave=tat_h1_2y_nw_ave+tat_h1_2y_nw(:,[1,2,4]);
    tat_h1_3y_nw_ave=tat_h1_3y_nw_ave+tat_h1_3y_nw(:,[1,2,4]);
    tat_h1_4y_nw_ave=tat_h1_4y_nw_ave+tat_h1_4y_nw(:,[1,2,4]);
    tat_h1_5y_nw_ave=tat_h1_5y_nw_ave+tat_h1_5y_nw(:,[1,2,4]);
    % PCs only
    [tat_h1_2y_pc]=lin_reg(pc_58(:,:,i),rx_58(:,2,i),1); % 2Y
    [tat_h1_3y_pc]=lin_reg(pc_58(:,:,i),rx_58(:,3,i),1); % 3Y
    [tat_h1_4y_pc]=lin_reg(pc_58(:,:,i),rx_58(:,4,i),1); % 4Y
    [tat_h1_5y_pc]=lin_reg(pc_58(:,:,i),rx_58(:,5,i),1); % 5Y
    tat_h1_2y_pc_ave=tat_h1_2y_pc_ave+tat_h1_2y_pc(:,[1,2,4]);
    tat_h1_3y_pc_ave=tat_h1_3y_pc_ave+tat_h1_3y_pc(:,[1,2,4]);
    tat_h1_4y_pc_ave=tat_h1_4y_pc_ave+tat_h1_4y_pc(:,[1,2,4]);
    tat_h1_5y_pc_ave=tat_h1_5y_pc_ave+tat_h1_5y_pc(:,[1,2,4]);
    % PCs+AEN 
    [tat_h1_2y_pcnw]=lin_reg([zscore(nw_pls_58(:,1,i)),pc_58(:,:,i)],rx_58(:,2,i),1); % 2Y
    [tat_h1_3y_pcnw]=lin_reg([zscore(nw_pls_58(:,2,i)),pc_58(:,:,i)],rx_58(:,3,i),1); % 3Y
    [tat_h1_4y_pcnw]=lin_reg([zscore(nw_pls_58(:,3,i)),pc_58(:,:,i)],rx_58(:,4,i),1); % 4Y
    [tat_h1_5y_pcnw]=lin_reg([zscore(nw_pls_58(:,4,i)),pc_58(:,:,i)],rx_58(:,5,i),1); % 5Y
    tat_h1_2y_pcnw_ave=tat_h1_2y_pcnw_ave+tat_h1_2y_pcnw(:,[1,2,4]);
    tat_h1_3y_pcnw_ave=tat_h1_3y_pcnw_ave+tat_h1_3y_pcnw(:,[1,2,4]);
    tat_h1_4y_pcnw_ave=tat_h1_4y_pcnw_ave+tat_h1_4y_pcnw(:,[1,2,4]);
    tat_h1_5y_pcnw_ave=tat_h1_5y_pcnw_ave+tat_h1_5y_pcnw(:,[1,2,4]);
end

tat_h1_2y_nw_ave = tat_h1_2y_nw_ave/12; tat_h1_2y_pc_ave = tat_h1_2y_pc_ave/12; tat_h1_2y_pcnw_ave = tat_h1_2y_pcnw_ave/12;
tat_h1_3y_nw_ave = tat_h1_3y_nw_ave/12; tat_h1_3y_pc_ave = tat_h1_3y_pc_ave/12; tat_h1_3y_pcnw_ave = tat_h1_3y_pcnw_ave/12;
tat_h1_4y_nw_ave = tat_h1_4y_nw_ave/12; tat_h1_4y_pc_ave = tat_h1_4y_pc_ave/12; tat_h1_4y_pcnw_ave = tat_h1_4y_pcnw_ave/12;
tat_h1_5y_nw_ave = tat_h1_5y_nw_ave/12; tat_h1_5y_pc_ave = tat_h1_5y_pc_ave/12; tat_h1_5y_pcnw_ave = tat_h1_5y_pcnw_ave/12;

%% Store results
TABLE_h1_2y = nan(9,3); TABLE_h1_3y = nan(9,3); TABLE_h1_4y = nan(9,3); TABLE_h1_5y = nan(9,3);
% Maturity: 2Y
TABLE_h1_2y(:,1) = [tat_h1_2y_nw_ave(1,1:2)';nan(6,1);tat_h1_2y_nw_ave(1,3)*100];
TABLE_h1_2y(:,2) = [nan(2,1);tat_h1_2y_pc_ave(1,1:2)';tat_h1_2y_pc_ave(2,1:2)';...
    tat_h1_2y_pc_ave(3,1:2)';tat_h1_2y_pc_ave(1,3)*100];
TABLE_h1_2y(:,3) = [tat_h1_2y_pcnw_ave(1,1:2)';tat_h1_2y_pcnw_ave(2,1:2)';...
    tat_h1_2y_pcnw_ave(3,1:2)';tat_h1_2y_pcnw_ave(4,1:2)';tat_h1_2y_pcnw_ave(1,3)*100];

% Maturity: 3Y
TABLE_h1_3y(:,1) = [tat_h1_3y_nw_ave(1,1:2)';nan(6,1);tat_h1_3y_nw_ave(1,3)*100];
TABLE_h1_3y(:,2) = [nan(2,1);tat_h1_3y_pc_ave(1,1:2)';tat_h1_3y_pc_ave(2,1:2)';...
    tat_h1_3y_pc_ave(3,1:2)';tat_h1_3y_pc_ave(1,3)*100];
TABLE_h1_3y(:,3) = [tat_h1_3y_pcnw_ave(1,1:2)';tat_h1_3y_pcnw_ave(2,1:2)';...
    tat_h1_3y_pcnw_ave(3,1:2)';tat_h1_3y_pcnw_ave(4,1:2)';tat_h1_3y_pcnw_ave(1,3)*100];

% Maturity: 4Y
TABLE_h1_4y(:,1) = [tat_h1_4y_nw_ave(1,1:2)';nan(6,1);tat_h1_4y_nw_ave(1,3)*100];
TABLE_h1_4y(:,2) = [nan(2,1);tat_h1_4y_pc_ave(1,1:2)';tat_h1_4y_pc_ave(2,1:2)';...
    tat_h1_4y_pc_ave(3,1:2)';tat_h1_4y_pc_ave(1,3)*100];
TABLE_h1_4y(:,3) = [tat_h1_4y_pcnw_ave(1,1:2)';tat_h1_4y_pcnw_ave(2,1:2)';...
    tat_h1_4y_pcnw_ave(3,1:2)';tat_h1_4y_pcnw_ave(4,1:2)';tat_h1_4y_pcnw_ave(1,3)*100];

% Maturity: 5Y
TABLE_h1_5y(:,1) = [tat_h1_5y_nw_ave(1,1:2)';nan(6,1);tat_h1_5y_nw_ave(1,3)*100];
TABLE_h1_5y(:,2) = [nan(2,1);tat_h1_5y_pc_ave(1,1:2)';tat_h1_5y_pc_ave(2,1:2)';...
    tat_h1_5y_pc_ave(3,1:2)';tat_h1_5y_pc_ave(1,3)*100];
TABLE_h1_5y(:,3) = [tat_h1_5y_pcnw_ave(1,1:2)';tat_h1_5y_pcnw_ave(2,1:2)';...
    tat_h1_5y_pcnw_ave(3,1:2)';tat_h1_5y_pcnw_ave(4,1:2)';tat_h1_5y_pcnw_ave(1,3)*100];


%% Save results

[rows, cols] = size(TABLE_h1_2y);


cellTable_h1_2y = num2cell(TABLE_h1_2y); 
cellTable_h1_3y = num2cell(TABLE_h1_3y); 
cellTable_h1_4y = num2cell(TABLE_h1_4y);
cellTable_h1_5y = num2cell(TABLE_h1_5y); 


rowsToProcess = [2, 4, 6, 8];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i);
    for j = 1:cols
        if ~isnan(TABLE_h1_2y(rowIdx, j))
            cellTable_h1_2y{rowIdx, j} = ['(', num2str(TABLE_h1_2y(rowIdx, j), '%.3f'), ')']; 
            cellTable_h1_3y{rowIdx, j} = ['(', num2str(TABLE_h1_3y(rowIdx, j), '%.3f'), ')']; 
            cellTable_h1_4y{rowIdx, j} = ['(', num2str(TABLE_h1_4y(rowIdx, j), '%.3f'), ')']; 
            cellTable_h1_5y{rowIdx, j} = ['(', num2str(TABLE_h1_5y(rowIdx, j), '%.3f'), ')']; 
        end
    end
end

writecell(cellTable_h1_2y, 'Appendix_Results.xlsx', 'Sheet', 'Table_B6', 'Range', 'B4');
writecell(cellTable_h1_3y, 'Appendix_Results.xlsx', 'Sheet', 'Table_B6', 'Range', 'F4');
writecell(cellTable_h1_4y, 'Appendix_Results.xlsx', 'Sheet', 'Table_B6', 'Range', 'J4');
writecell(cellTable_h1_5y, 'Appendix_Results.xlsx', 'Sheet', 'Table_B6', 'Range', 'N4');

