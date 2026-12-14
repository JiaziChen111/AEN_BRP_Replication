% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% AEN vs. EH
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_Actual_1990M12_h12_US_LW,1);
e_EH = Rec_Actual_1990M12_h12_US_LW - Rec_EH_1990M12_h12_US_LW;
loss_EH=e_EH.^2;
e_NW = Rec_Actual_1990M12_h12_US_LW - Rec_NW_1990M12_h12_US_LW;
loss_NS=e_NW.^2;
d_EH_NW =  loss_EH - loss_NS;
d_EH_NW_bar= mean(d_EH_NW)';

max_MSE_F=P*d_EH_NW_bar./mean(loss_NS)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = data_all.h12.returns(:,2:5);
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

%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1) zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE etsimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end


%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
mean_y=mean(data_all.h12.returns(:,2:end));
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); % bootstrap η sequence T×1
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end

 
    y_star_b = ones(T,1)*mean_y+v_star_b;
    for_star_nw_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_EH_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)
        for_star_EH_b(t,:)= mean(y_star_b_t); % EH (HA)

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end
        nw_med= zscore(nw_pls);
         for m=1:4
              bnw_m = linear_reg(y_star_b_t(:,m),nw_med(1:end-h,m),1,'Skip',1);
              for_star_nw_b(t,m) = [1,nw_med(end,m)]*bnw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_EH_b=actual_star_b-for_star_EH_b;
    loss_star_EH_b=e_star_EH_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_nw_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_EH_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc % 4634.378405 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% save results
save_results_EH=[max_MSE_F';p_value];
writematrix(save_results_EH, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C3');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% PCs+AEN vs. PCs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_Actual_1990M12_h12_US_LW,1);
e_PC = Rec_Actual_1990M12_h12_US_LW - Rec_PC_1990M12_h12_US_LW;
loss_PC=e_PC.^2;
e_PCNW = Rec_Actual_1990M12_h12_US_LW - Rec_PC_NW_1990M12_h12_US_LW;
loss_PCNW=e_PCNW.^2;
d_PC_PCNW =  loss_PC - loss_PCNW;
d_PC_PCNW_bar= mean(d_PC_PCNW)';

max_MSE_F=P*d_PC_PCNW_bar./mean(loss_PCNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
yields = data_LW(:,2:61);

%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h12.PC3_std = data_all.h12.PC3_std([1:207,210:end],:);
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);
data_all.h12.PC3_std_all = data_all.h12.PC3_std_all([1:207,210:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = data_all.h12.returns(:,2:5);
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

%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),data_all.h12.PC3_std(:,2:4), zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE etsimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end


%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
mean_y=mean(data_all.h12.returns(:,2:end));
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),data_all.h12.PC3_std(:,2:4)]);
    y_null(h+1:T,i)=results_null_med.yhat;
end


disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); 

         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end


    y_star_b = y_null+v_star_b;
    for_star_PCNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_PC_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);

         % PCs
        [coeff_transi,score_transi,latent_transi] = pca(yields(1:342+t,:),'Centered',false); % 1961M6-1989M12
        pc_transi=PC_std(score_transi,3);
        pc_med=[pc_transi([1:207,210:end-12],1),-pc_transi([1:207,210:end-12],2),pc_transi([1:207,210:end-12],3)];

         for m=1:4
              bpc_m = linear_reg(y_star_b_t(:,m),pc_med,1,'Skip',1);
              bpcnw_m = linear_reg(y_star_b_t(:,m),[pc_med,nw_med(1:end-h,m)],1,'Skip',1);
              for_star_PC_b(t,m) = [1,pc_transi(end,1),-pc_transi(end,2),pc_transi(end,3)]*bpc_m;
              for_star_PCNW_b(t,m) = [1,pc_transi(end,1),-pc_transi(end,2),pc_transi(end,3),nw_med(end,m)]*bpcnw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_PC_b=actual_star_b-for_star_PC_b;
    loss_star_PC_b=e_star_PC_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_PCNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_PC_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc 
p_value=mean(max_MSE_F_star>max_MSE_F');
%% Save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C5');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% FB+AEN vs. FB
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_FB_1990M12_h12_US_LW.mat
load Rec_FB_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_Actual_1990M12_h12_US_LW,1);
e_FB = Rec_Actual_1990M12_h12_US_LW - Rec_FB_1990M12_h12_US_LW;
loss_FB=e_FB.^2;
e_FBNW = Rec_Actual_1990M12_h12_US_LW - Rec_FB_NW_1990M12_h12_US_LW;
loss_FBNW=e_FBNW.^2;
d_FB_FBNW =  loss_FB - loss_FBNW;
d_FB_FBNW_bar= mean(d_FB_FBNW)';

max_MSE_F=P*d_FB_FBNW_bar./mean(loss_FBNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h12.forwardSpreads = data_all.h12.forwardSpreads([1:207,210:end],:);
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = data_all.h12.returns(:,2:5);
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
pai = nan(N,size(y_temp,2));

for i = 1:size(y_temp,2)
    
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-1: 1961M6-2017M10;  rx_t,n: 1961M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n,i) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai(:,i)),1), pai(:,i)]);
        nw_pls(t,i) = beta_temp(end);
    end
end

%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),zscore(data_all.h12.forwardSpreads(1:T-h,i+1)), zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end


%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),zscore(data_all.h12.forwardSpreads(:,i+1))]);
    y_null(h+1:T,i)=results_null_med.yhat;
end


disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i);
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end


    y_star_b = y_null+v_star_b;
    for_star_FBNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_FB_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);

         % FB
         fb_med = zscore(data_all.h12.forwardSpreads(1:340+t,2:5)); % 1961M6-1989M12

         for m=1:4
              bfb_m = linear_reg(y_star_b_t(:,m),fb_med(1:end-h,m),1,'Skip',1);
              bfbnw_m = linear_reg(y_star_b_t(:,m),[fb_med(1:end-h,m),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_FB_b(t,m) = [1,fb_med(end,m)]*bfb_m;
              for_star_FBNW_b(t,m) = [1,fb_med(end,m),nw_med(end,m)]*bfbnw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_FB_b=actual_star_b-for_star_FB_b;
    loss_star_FB_b=e_star_FB_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_FBNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_FB_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc % 5577.190828 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C7');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% CP+AEN vs. CP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_CP_1990M12_h12_US_LW.mat
load Rec_CP_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_Actual_1990M12_h12_US_LW,1);
e_CP = Rec_Actual_1990M12_h12_US_LW - Rec_CP_1990M12_h12_US_LW;
loss_CP=e_CP.^2;
e_CPNW = Rec_Actual_1990M12_h12_US_LW - Rec_CP_NW_1990M12_h12_US_LW;
loss_CPNW=e_CPNW.^2;
d_CP_CPNW =  loss_CP - loss_CPNW;
d_CP_CPNW_bar= mean(d_CP_CPNW)';

max_MSE_F=P*d_CP_CPNW_bar./mean(loss_CPNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

%% PLS two steps
% 1978M9-1978M10, narrative missing
data_all.h12.CP = data_all.h12.CP([1:207,210:end],:);
data_all.h12.forwardrates = data_all.h12.forwardrates([1:207,210:end],:);
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);


T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = data_all.h12.returns(:,2:5);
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

%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),zscore(data_all.h12.CP(:,2)), zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end

%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),zscore(data_all.h12.CP(:,2))]);
    y_null(h+1:T,i)=results_null_med.yhat;
end


disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); 
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end

 
    y_star_b = y_null+v_star_b;
    for_star_CPNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_CP_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);


         % Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=12-month
         rx_h12_ave=mean(data_all.h12.returns(1:340+t,2:5),2); % 2Y-5Y average
         CP_h12_reg=fitlm(data_all.h12.forwardrates(1:340+t,2:6),rx_h12_ave);  
         CP_12=CP_h12_reg.Fitted;
         cp_med = standarized_mon(CP_12);


         for m=1:4
              bcp_m = linear_reg(y_star_b_t(:,m),cp_med(1:end-12,1),1,'Skip',1);
              bcpnw_m = linear_reg(y_star_b_t(:,m),[cp_med(1:end-12,1),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_CP_b(t,m) = [1,cp_med(end,:)]*bcp_m;
              for_star_CPNW_b(t,m) = [1,cp_med(end,:),nw_med(end,m)]*bcpnw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_CP_b=actual_star_b-for_star_CP_b;
    loss_star_CP_b=e_star_CP_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_CPNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_CP_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc % 5608.219829 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% Save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C9');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% LN+AEN vs. LN
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_LN_1990M12_h12_US_LW.mat
load Rec_LN_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_Actual_1990M12_h12_US_LW,1);
e_LN = Rec_Actual_1990M12_h12_US_LW - Rec_LN_1990M12_h12_US_LW;
loss_LN=e_LN.^2;
e_LNNW = Rec_Actual_1990M12_h12_US_LW - Rec_LN_NW_1990M12_h12_US_LW;
loss_LNNW=e_LNNW.^2;
d_LN_LNNW =  loss_LN - loss_LNNW;
d_LN_LNNW_bar= mean(d_LN_LNNW)';

max_MSE_F=P*d_LN_LNNW_bar./mean(loss_LNNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


% 1978M9-1978M10
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = data_all.h12.returns(:,2:5);
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
pai = nan(N,size(y_temp,2));

for i = 1:size(y_temp,2)
    
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-1: 1961M6-2017M10;  rx_t,n: 1961M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n,i) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai(:,i)),1), pai(:,i)]);
        nw_pls(t,i) = beta_temp(end);
    end
end

% Macro information
data_ln=readmatrix("Updated_LN_Macro_Factors_2024Feb.xlsx","Range","Sheet1","Range","B17:J717");

data_ln_rm = data_ln([1:207,210:end],:);


 % Ludvigson and Ng (2009,RFS)
  rx_h12_ave=mean(data_all.h12.returns(:,2:5),2); % 2Y-5Y average
  LN_h12_reg=fitlm(data_ln_rm(1:end-12,[1,9,3,4,8]),rx_h12_ave);

  LN_h12=LN_h12_reg.Fitted;
 ln_std_h12 = zscore(LN_h12);
%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),ln_std_h12, zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i)); 
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end

%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),ln_std_h12]);
    y_null(h+1:T,i)=results_null_med.yhat;
end


disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); 
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end

    y_star_b = y_null+v_star_b;
    for_star_LNNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_LN_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);

         
        % Ludvigson and Ng (2009,RFS)
         rx_h12_ave=mean(data_all.h12.returns(1:340+t,2:5),2); % 2Y-5Y average
         LN_h12_reg=fitlm(data_ln_rm(1:340+t,[1,9,3,4,8]),rx_h12_ave);
         LN_h12=LN_h12_reg.Fitted;
         ln_med = standarized_mon(LN_h12);

         for m=1:4
              bln_m = linear_reg(y_star_b_t(:,m),ln_med(1:end-12,1),1,'Skip',1);
              blnnw_m = linear_reg(y_star_b_t(:,m),[ln_med(1:end-12,1),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_LN_b(t,m) = [1,ln_med(end,:)]*bln_m;
              for_star_LNNW_b(t,m) = [1,ln_med(end,:),nw_med(end,m)]*blnnw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_LN_b=actual_star_b-for_star_LN_b;
    loss_star_LN_b=e_star_LN_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_LNNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_LN_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc % 7139.127843 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% Save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C11');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% CPo+AEN vs. CPo
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_CPo_1990M12_h12_US_LW.mat
load Rec_CPo_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_Actual_1990M12_h12_US_LW,1);
e_CPo = Rec_Actual_1990M12_h12_US_LW - Rec_CPo_1990M12_h12_US_LW;
loss_CPo=e_CPo.^2;
e_CPoNW = Rec_Actual_1990M12_h12_US_LW - Rec_CPo_NW_1990M12_h12_US_LW;
loss_CPoNW=e_CPoNW.^2;
d_CPo_CPoNW =  loss_CPo - loss_CPoNW;
d_CPo_CPoNW_bar= mean(d_CPo_CPoNW)';

max_MSE_F=P*d_CPo_CPoNW_bar./mean(loss_CPoNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
load('US_regrVar_1961M6_2019M10_LW.mat')
data_all=US_regrVar_1961M6_2019M10_LW;

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M

%% PLS two steps
% 1978M9-1978M10, narratives missing
data_all.h12.returns = data_all.h12.returns([1:207,210:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = data_all.h12.returns(:,2:5);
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
%  Trend inflation, CPo updated

load('CPo_updated_trend_1961M6_2019M10.mat')
CPo_updated_trend_1961M6_2019M10 = CPo_updated_trend_1961M6_2019M10([1:207,210:end],:);
data_LW = data_LW([1:207,210:end],:);

    % maturity-specific cycle caculation: 1961M6-2019M10, detrend
    yield_1Y_5Y=data_LW(:,13:12:61);
    cycle_1Y_5Y=NaN(size(CPo_updated_trend_1961M6_2019M10,1),5);
    for j=1:5
       reg_trend=fitlm(CPo_updated_trend_1961M6_2019M10(:,2),yield_1Y_5Y(1:end,j));
        cycle_1Y_5Y(:,j)=reg_trend.Residuals.Raw;
    end
    % average of duration-standardized excess returns across maturities: 2Y,3Y,...,20Y
    rx_h12=data_all.h12.returns(:,2:5);% 1962M6-1990M12, 2Y-5Y
    dura_ave=[1/2,1/3,1/4,1/5];
    rx_h12_dura_ave=NaN(687,1); % 1962M6-2019M10
    for ii=1:687 % 1962M6-2019M10
         rx_h12_dura_ave(ii,1)=mean(dura_ave.*rx_h12(ii,:));
    end

    cycle_ave=mean(cycle_1Y_5Y(:,2:5),2); % 2-5Y average
    rx_predict=fitlm([cycle_ave(1:end-12,1), cycle_1Y_5Y(1:end-12,1)],rx_h12_dura_ave);

    CPo_cf=rx_predict.Fitted;

%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),zscore(CPo_cf), zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end

%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(data_all.h12.returns(:,i+1),[ones(T-h,1),zscore(CPo_cf)]);
    y_null(h+1:T,i)=results_null_med.yhat;
end


disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); 
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end


    y_star_b = y_null+v_star_b;
    for_star_CPoNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_CPo_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);

         % maturity-specific cycle caculation: 1961M6-1989M12, detrend
         yield_1Y_5Y=data_LW(1:340+t,13:12:61);
         cycle_1Y_5Y=NaN(size(CPo_updated_trend_1961M6_2019M10(1:340+t,:),1),5);
       for jj=1:5
           reg_trend=fitlm(CPo_updated_trend_1961M6_2019M10(1:340+t,2),yield_1Y_5Y(1:end,jj));
           cycle_1Y_5Y(:,jj)=reg_trend.Residuals.Raw;
       end
    % average of duration-standardized excess returns across maturities: 2Y,3Y,...,20Y
    rx_h12=data_all.h12.returns(1:340+t,2:5);% 1962M6-1990M12, 2Y-5Y
    dura_ave=[1/2,1/3,1/4,1/5];
    rx_h12_dura_ave=NaN(340+t,1); % 1962M6-1990M12
    for ii=1:340+t % 1962M6-1990M12
         rx_h12_dura_ave(ii,1)=mean(dura_ave.*rx_h12(ii,:));
    end

    cycle_ave=mean(cycle_1Y_5Y(:,2:5),2); % 2-5Y average

    rx_predict=fitlm([cycle_ave, cycle_1Y_5Y(:,1)],rx_h12_dura_ave);

    CPo_cf=rx_predict.Fitted;


    cpo_med = standarized_mon(CPo_cf);


         for m=1:4
              bcpo_m = linear_reg(y_star_b_t(:,m),cpo_med(1:end-12,1),1,'Skip',1);
              bcponw_m = linear_reg(y_star_b_t(:,m),[cpo_med(1:end-12,1),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_CPo_b(t,m) = [1,cpo_med(end,:)]*bcpo_m;
              for_star_CPoNW_b(t,m) = [1,cpo_med(end,:),nw_med(end,m)]*bcponw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_CPo_b=actual_star_b-for_star_CPo_b;
    loss_star_CPo_b=e_star_CPo_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_CPoNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_CPo_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc % 10879.142431 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% Save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C13');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% DRF+AEN vs. DRF
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_DRF_1990M12_h12_US_LW.mat
load Rec_DRF_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_DRF_1990M12_h12_US_LW,1);
e_DRF = Rec_Actual_1990M12_h12_US_LW([1:25,27:301],:) - Rec_DRF_1990M12_h12_US_LW;
loss_DRF=e_DRF.^2;
e_DRFNW = Rec_Actual_1990M12_h12_US_LW([1:25,27:301],:) - Rec_DRF_NW_1990M12_h12_US_LW;
loss_DRFNW=e_DRFNW.^2;
d_DRF_DRFNW =  loss_DRF - loss_DRFNW;
d_DRF_DRFNW_bar= mean(d_DRF_DRFNW)';

max_MSE_F=P*d_DRF_DRFNW_bar./mean(loss_DRFNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI664'); % 1961M6-2015M12, 1M-60M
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
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2015M12, 2Y-5Y    


% 1978M9-1978M10, 1992M1
regrVar.h12.returns = regrVar.h12.returns([1:207,210:355,357:end],:);

%% Narrative weights
data_nw_raw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1739");
% remove 1992M2
data_nw = data_nw_raw([1:365,367:end],:);

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon

y_temp = regrVar.h12.returns(:,2:5);
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
pai = nan(N,size(y_temp,2));

for i = 1:size(y_temp,2)
    
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-1;  rx_t,n
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n,i) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai(:,i)),1), pai(:,i)]);
        nw_pls(t,i) = beta_temp(end);
    end
end

% diaster risk weigths
data_drf_raw=readmatrix("nvix_and_categories_timeseries_mar2016.xlsx",'Sheet','news_implied_volatility',"Range","A865:H1519");

% remove 1978M9-1978M10,1992M1
data_drf= data_drf_raw([1:207,210:367,369:end],:);

%% DRF-PLS
     drf_pls = nan(T,size(y_temp,2)); % 1961M6-1915M12 (1978M9-1978M10 missing)
     drf_t = data_drf(:,3:end); % 1961M6-2015M12 (1978M9-1978M10,1992M1 missing), individual NW
     N2 = size(drf_t,2);
     drf_t_s = zscore(drf_t);
    for j1 = 1:size(y_temp,2)
        pai_drf = nan(N2,1);
         for n2 = 1:N2
               drf_t_s(:,n2) = winsor(drf_t_s(:,n2),[2,98]);
               x_t_drf = drf_t_s(:,n2);
               % NW_i,t-12: 1961M6-2013M12;  rx_t,n: 1962M6-2014M12
               beta_drf = regress(x_t_drf(1:end-h-h),[ones(length(x_t_drf(1:end-h-h)),1),y_temp(1:end-h,j1)]);
               pai_drf(n2) = beta_drf(end);
          end
          for t1 = 1:T
             beta_temp_drf = regress(drf_t_s(t1,:)',[ones(length(pai_drf),1), pai_drf]);
             drf_pls(t1,j1) = beta_temp_drf(end);
          end
     end

%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(regrVar.h12.returns(:,i+1),[ones(T-h,1),zscore(drf_pls(1:T-h,i)), zscore(nw_pls(1:T-h,i))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimaion of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end


%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(regrVar.h12.returns(:,i+1),[ones(T-h,1),zscore(drf_pls(1:T-h,i))]);
    y_null(h+1:T,i)=results_null_med.yhat;
end


disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); 
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end


    y_star_b = y_null+v_star_b;
    for_star_DRFNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_DRF_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)
     
        % DRF
        drf_pls = nan(340+t,size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        drf_t = data_drf(1:340+t,3:end); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        N1 = size(drf_t,2);
        drf_t_s = zscore(drf_t);
       for j1 = 1:size(y_star_b_t,2)
           pai_drf = nan(N1,1);
            for n1 = 1:N1
                 drf_t_s(:,n1) = winsor(drf_t_s(:,n1),[2,98]);
                  x_t_drf = drf_t_s(:,n1);
                  % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
                  beta_drf = regress(x_t_drf(1:end-h),[ones(length(x_t_drf(1:end-h)),1),y_star_b_t(:,j1)]);
                  pai_drf(n1) = beta_drf(end);
            end
            for   t1 = 1:R+(t-1)
                 beta_temp_drf = regress(drf_t_s(t1,:)',[ones(length(pai_drf),1), pai_drf]);
                 drf_pls(t1,j1) = beta_temp_drf(end);
            end
       end
       drf_med= zscore(drf_pls);

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);


         for m=1:4
              bdrf_m = linear_reg(y_star_b_t(:,m),drf_med(1:end-12,m),1,'Skip',1);
              bdrfnw_m = linear_reg(y_star_b_t(:,m),[drf_med(1:end-12,m),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_DRF_b(t,m) = [1,drf_med(end,m)]*bdrf_m;
              for_star_DRFNW_b(t,m) = [1,drf_med(end,m),nw_med(end,m)]*bdrfnw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_DRF_b=actual_star_b-for_star_DRF_b;
    loss_star_DRF_b=e_star_DRF_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_DRFNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_DRF_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc %  8713.604802 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% Save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C15');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% EPU+AEN vs. EPU (1961M6-2019M10)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EPU_1990M12_h12_US_LW.mat
load Rec_EPU_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_EPU_1990M12_h12_US_LW,1);
e_EPU = Rec_Actual_1990M12_h12_US_LW - Rec_EPU_1990M12_h12_US_LW;
loss_EPU=e_EPU.^2;
e_EPUNW = Rec_Actual_1990M12_h12_US_LW - Rec_EPU_NW_1990M12_h12_US_LW;
loss_EPUNW=e_EPUNW.^2;
d_EPU_EPUNW =  loss_EPU - loss_EPUNW;
d_EPU_EPUNW_bar= mean(d_EPU_EPUNW)';

max_MSE_F=P*d_EPU_EPUNW_bar./mean(loss_EPUNW)'; % 2Y, 3Y, 4Y, 5Y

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

%% Narrative weights
% Narrative weights: 1961M6-2019M10
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = regrVar.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2019M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-1: 1961M6-2017M10;  rx_t,n: 1961M6-2018M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end


% EPU: 2026M10-1961M6
data_epu_raw=readmatrix("US_Policy_Uncertainty_Data(Main News Index).csv","Range","A86:C786");

data_epu=nan(size(data_epu_raw,1),3);
for i = 1:size(data_epu_raw,1)
    data_epu(i,:)=data_epu_raw(end-i+1,:);
end

% 1978M9 and 1978M10 removed
data_epu_rm = data_epu([1:207,210:end],:);


%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(regrVar.h12.returns(:,i+1),[ones(T-h,1),zscore(data_epu_rm(1:T-h,3)), zscore(nw_pls(1:T-h,i+1))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i));  
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end


%% Preliminaries
R=(1989-1961+1)*12-5-2; % 1961:6-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(regrVar.h12.returns(:,i+1),[ones(T-h,1),zscore(data_epu_rm(1:T-h,3))]);
    y_null(h+1:T,i)=results_null_med.yhat;
end

disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i); 
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end


    y_star_b = y_null+v_star_b;
    for_star_EPUNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_EPU_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1962M6-1989M12 (1979M9-1979M10 missing)
     
        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end

        nw_med= zscore(nw_pls);

       % EPU
       epu_med = standarized_mon(data_epu_rm(1:R+(t-1),3)); % 1962M6-1989M12

         for m=1:4
              bepu_m = linear_reg(y_star_b_t(:,m),epu_med(1:end-h,1),1,'Skip',1);
              bepunw_m = linear_reg(y_star_b_t(:,m),[epu_med(1:end-h,1),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_EPU_b(t,m) = [1,epu_med(end,1)]*bepu_m;
              for_star_EPUNW_b(t,m) = [1,epu_med(end,1),nw_med(end,m)]*bepunw_m;
         end
    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_EPU_b=actual_star_b-for_star_EPU_b;
    loss_star_EPU_b=e_star_EPU_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_EPUNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_EPU_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc %  4254.886864 secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% Save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C17');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Perform reality check
% Clark and McCracken (2012) reality check for nested models
% IS-PLS+AEN vs. IS-PLS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

cd 'D:\AEN_BRP_Replication\Code\Appendix'
clear; close all; clc;

addpath('functions');
addpath('data');
addpath('forecast_results');

%% load forecasting results: EH, NW, PCA, PCS+NW
% 2Y, 3Y, 4Y, 5Y
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_IS_1990M12_h12_US_LW.mat
load Rec_IS_NW_1990M12_h12_US_LW.mat

%% Computing maximum statistic for actual data

P=size(Rec_IS_1990M12_h12_US_LW,1);
e_ISPLS = Rec_Actual_1990M12_h12_US_LW - Rec_IS_1990M12_h12_US_LW;
loss_ISPLS=e_ISPLS.^2;
e_ISPLSNW = Rec_Actual_1990M12_h12_US_LW - Rec_IS_NW_1990M12_h12_US_LW;
loss_ISPLSNW=e_ISPLSNW.^2;
d_ISPLS_ISPLSNW =  loss_ISPLS - loss_ISPLSNW;
d_ISPLS_ISPLSNW_bar= mean(d_ISPLS_ISPLSNW)';

max_MSE_F=P*d_ISPLS_ISPLSNW_bar./mean(loss_ISPLSNW)'; % 2Y, 3Y, 4Y, 5Y

%% Load data
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A59:BI710'); % 1965M7-2019M10, 1M-60M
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
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1966M7-2019M10, 2Y-5Y    


% 1978M9-1978M10
regrVar.h12.returns = regrVar.h12.returns([1:158,161:end],:);

%% Narrative weights
% Narrative weights: 1965M7-2019M10
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1136:Q1785");

T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = regrVar.h12.returns(:,2:5);
y_temp = [mean(y_temp,2), y_temp];
nw_pls = nan(T,size(y_temp,2)); % 
nw_t = data_nw(:,2:end-2); % 1961M6-2014M10, individual nw
N = size(nw_t,2);
nw_t_s = zscore(nw_t);
for i = 1:size(y_temp,2)
    pai = nan(N,1);
    for n = 1:N
        nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
        x_t = nw_t_s(:,n);
        % nw_i,t-12: 1961M6-2012M10;  rx_t,n: 1962M6-2013M10
        beta = regress(x_t(1:end-h-h),[ones(length(x_t(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai(n) = beta(end);
    end
    for t = 1:T
        beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
        nw_pls(t,i) = beta_temp(end);
    end
end

% Investor sentiment
% data_is=readmatrix("SENTIMENT.xlsx","Sheet","DATA","Range","A92:C743");
data_is=readmatrix("SENTIMENT.xlsx","Sheet","DATA","Range","A92:N743");
data_sent_all = fillmissing(data_is(:,[1,4:8]),'linear');
data_is_rm = data_sent_all([1:158,161:end],2:end);

%% IS-PLS
T = size(data_nw,1);
h = 12; % 12-month holding/investing horizon
y_temp = regrVar.h12.returns(:,2:5);
is_pls = nan(T,size(y_temp,2)); % 
is_t = data_is_rm; % 1965M7-2019M10, individual 
N1 = size(is_t,2);
is_t_s = zscore(is_t);
for i = 1:size(y_temp,2)
    pai1 = nan(N1,1);
    for n1 = 1:N1
        is_t_s(:,n1) = winsor(is_t_s(:,n1),[2,98]);
        x_t1 = is_t_s(:,n1);
        % is_i,t-12: 1965M7-2017M12;  rx_t,n: 1966M7-2018M12
        beta1 = regress(x_t1(1:end-h-h),[ones(length(x_t1(1:end-h-h)),1),y_temp(1:end-h,i)]);
        pai1(n1) = beta1(end);
    end
    for t = 1:T
        beta_temp = regress(is_t_s(t,:)',[ones(length(pai1),1), pai1]);
        is_pls(t,i) = beta_temp(end);
    end
end
%% Computing OLS residuals

e_sink=zeros(size(nw_pls,1),4); % 2Y, 3Y, 4Y, 5Y

for i=1:4
    results_sink_med=ols_etoolbox(regrVar.h12.returns(:,i+1),[ones(T-h,1),zscore(is_pls(1:T-h,i)), zscore(nw_pls(1:T-h,i+1))]);
    e_sink(h+1:end,i)=results_sink_med.resid;
end

v_sink=e_sink;
%% MLE estimation of MA(h-1)
% MA(h-1) model: v(t)=ε(t)+θ1*ε(t-1)+...+θ_{h-1}ε(t-h+1)

eps_full = zeros(T,4);
theta = zeros(h-1,4);
 for i=1:4
     mdl = arima(0,0,h-1);            % MA(h-1) model
     estmdl = estimate(mdl, v_sink(:,i)); 
     [eps_hat_med, ~] = infer(estmdl, v_sink(:,i));  
     theta(:,i) = cell2mat(estmdl.MA)'; 
     eps_full(h:end,i) = eps_hat_med(h:end,1);
 end


%% Preliminaries
R=(1989-1965+1)*12-6-2; % 1965:7-1989:12 in-sample period
B=500;
max_MSE_F_star=nan(B,4);
rng('default');
eta_all=randn(T,B,4); % 2Y, 3Y, 4Y, 5Y

%%  Wild fixed-regressor bootstrap

% Null model: prepare for excess returns
y_null=zeros(T,4); % 2Y, 3Y, 4Y, 5Y
for i=1:4
    results_null_med=ols_etoolbox(regrVar.h12.returns(:,i+1),[ones(T-h,1),zscore(is_pls(1:T-h,i))]);
    y_null(h+1:T,i)=results_null_med.yhat;
end

disp('Performing wild fixed-regressor bootstrap');
tic
for b=1:B
   
    v_star_b = zeros(T,4);
    for i = 1:4
         eta_b = eta_all(:,b,i);
         for t = h:T
              tmp = eta_b(t)*eps_full(t,i);
                for lag = 1:h-1
                    tmp = tmp + theta(lag,i)*eta_b(t-lag)*eps_full(t-lag,i);
                end
                v_star_b(t,i)=tmp;
         end
    end


    y_star_b = y_null+v_star_b;
    for_star_ISPLSNW_b = nan(P,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
    for_star_ISPLS_b = nan(P,4);
    for t=1:P
        y_star_b_t=y_star_b(h+1:R+(t-1),:); % 1966M7-1989M12 (1979M9-1979M10 missing)
     
        % IS-PLS
        is_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1965M7-1989M12 (1978M9-1978M10 missing)
        is_pls_t = data_is_rm(1:R+(t-1),:); % 1965M7-1989M12 (1978M9-1978M10 missing), individual is
        N1 = size(is_pls_t,2);
        is_pls_t_s = zscore(is_pls_t);
       for j1 = 1:size(y_star_b_t,2)
           pai_is_pls = nan(N1,1);
            for n1 = 1:N1
                 is_pls_t_s(:,n1) = winsor(is_pls_t_s(:,n1),[2,98]);
                  x_t_is_pls = is_pls_t_s(:,n1);
                  % IS_i,t-12: 1965M7-1988M12;  rx_t,n: 1966M7-1989M12
                  beta_is_pls = regress(x_t_is_pls(1:end-h),[ones(length(x_t_is_pls(1:end-h)),1),y_star_b_t(:,j1)]);
                  pai_is_pls(n1) = beta_is_pls(end);
            end
            for   t1 = 1:R+(t-1)
                 beta_temp_is_pls = regress(is_pls_t_s(t1,:)',[ones(length(pai_is_pls),1), pai_is_pls]);
                 is_pls(t1,j1) = beta_temp_is_pls(end);
            end
       end
       is_pls_med= zscore(is_pls);

        % nw-pls
        nw_pls = nan(R+(t-1),size(y_star_b_t,2)); % 1965M7-1989M12 (1978M9-1978M10 missing)
        nw_tt = data_nw(1:R+(t-1),2:end-2); % 1965M7-1989M12 (1978M9-1978M10 missing), individual NW
        NN = size(nw_tt,2);
        nw_tt_s = zscore(nw_tt);
        for j = 1:size(y_star_b_t,2)
           pai = nan(NN,1);
             for nn = 1:NN
               nw_tt_s(:,nn) = winsor(nw_tt_s(:,nn),[2,98]);
               x_tt = nw_tt_s(:,nn);
               % NW_i,t-1: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_tt(1:end-h),[ones(length(x_tt(1:end-h)),1),y_star_b_t(:,j)]);
               pai(nn) = beta(end);
             end
             for tt = 1:R+(t-1)
                 beta_temp = regress(nw_tt_s(tt,:)',[ones(length(pai),1), pai]);
                 nw_pls(tt,j) = beta_temp(end);
            end
        end
        nw_med= zscore(nw_pls);

         for m=1:4
              bispls_m = linear_reg(y_star_b_t(:,m),is_pls_med(1:end-h,m),1,'Skip',1);
              bisplsnw_m = linear_reg(y_star_b_t(:,m),[is_pls_med(1:end-h,m),nw_med(1:end-h,m)],1,'Skip',1);
              for_star_ISPLS_b(t,m) = [1,is_pls_med(end,1)]*bispls_m;
              for_star_ISPLSNW_b(t,m) = [1,is_pls_med(end,1),nw_med(end,m)]*bisplsnw_m;
         end

    end

    actual_star_b=y_star_b(R+h:end,:);
    e_star_ISPLS_b=actual_star_b-for_star_ISPLS_b;
    loss_star_ISPLS_b=e_star_ISPLS_b.^2;
    
    e_ALL_star_b= actual_star_b-for_star_ISPLSNW_b;
    loss_ALL_star_b=e_ALL_star_b.^2;

    d_star_b =  loss_star_ISPLS_b - loss_ALL_star_b;
    d_bar_star_b=mean(d_star_b)';

    max_MSE_F_star(b,:)=P*d_bar_star_b./mean(loss_ALL_star_b)'; % 2Y, 3Y, 4Y, 5Y

    disp([b max_MSE_F_star(b,:)]);
end
toc % 9664.561248  secs
p_value=mean(max_MSE_F_star>max_MSE_F');
%% save results
save_results=[max_MSE_F';p_value];
writematrix(save_results, 'Appendix_Results.xlsx', 'Sheet', 'Table_B1', 'Range', 'C19');
