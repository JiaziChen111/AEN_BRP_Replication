%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         Actual                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Actual excess returns  (1) first sample 1961M6-1989M12,  actual 1990M12
%                        (2) second sample 1961M6-1990M1,  actual 1991M1
%                         ...
%                        (3) last sample 1961M6-2018M10,  actual 2019M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

%% Actual excess returns

for_actual = regrVar.h12.returns(341:end,2:5);  % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y

%% Save results
Rec_Actual_1990M12_h12_US_LW=for_actual;
save('.\forecast_results\Rec_Actual_1990M12_h12_US_LW','Rec_Actual_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         EH                                                         
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Expectation Hypothesis: sample means of excess returns
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, forecast 1990M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, forecast 1991M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, forecast 2019M10
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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
%% EH forecast
for_eh = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
for i = 1:347
    sample_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
    for_eh(i,:)=mean(sample_med);
end
%% Save results
Rec_EH_1990M12_h12_US_LW=for_eh;
save('.\forecast_results\Rec_EH_1990M12_h12_US_LW','Rec_EH_1990M12_h12_US_LW');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                           AEN                                                   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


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
%% NW forecast
for_nw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
b_aen=nan(347,4);
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     % nw-pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);


      for m=1:4
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-h,m+1),1,'Skip',1);
          for_nw(i,m) = [1,nw_med(end,m+1)]*bnw_m;
          b_aen(i,m)=bnw_m(2);
      end
  
end

%% Save results
Rec_NW_1990M12_h12_US_LW=for_nw;
save('.\forecast_results\Rec_NW_1990M12_h12_US_LW','Rec_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         PC                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Principal components: PC1, PC2, PC3
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, PCs: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1,  PCs: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, PCs: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

%% PC forecast
for_pc = nan(347,4); % 1990M1-2019M10, 2Y, 3Y, 4Y, 5Y
for i = 1:347
   
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
    
    
    % 3 PCs 
     [coeff_transi,score_transi,latent_transi] = pca(yields(1:342+i,:),'Centered',false); % 1961M6-1989M12
     pc_transi=PC_std(score_transi,3);
     

     bpc = linear_reg(return_med,[pc_transi([1:207,210:end-12],1),-pc_transi([1:207,210:end-12],2),pc_transi([1:207,210:end-12],3)],1,'Skip',1);
     
    
    for_pc(i,:)=[1,pc_transi(end,1),-pc_transi(end,2),pc_transi(end,3)]*bpc;
    
    
end
%% Save results
Rec_PC_1990M12_h12_US_LW=for_pc;
save('.\forecast_results\Rec_PC_1990M12_h12_US_LW','Rec_PC_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         PC+AEN                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2024M12, Out-of-sample predictive regressions
% Principal components+Narrative weights: PC1, PC2, PC3 + AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, PCs+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, PCs+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, PCs+NW: 1961M6-2017M10
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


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

%% PC+NW forecast
for_pcnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
        
     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);

    % 3 PCs 
     [coeff_transi,score_transi,latent_transi] = pca(yields(1:342+i,:),'Centered',false); % 1961M6-1989M12
     pc_transi=PC_std(score_transi,3);
     
      for m=1:4
          bpcnw_m = linear_reg(return_med(:,m),[pc_transi([1:207,210:end-12],1),-pc_transi([1:207,210:end-12],2),pc_transi([1:207,210:end-12],3),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_pcnw(i,m) = [1,pc_transi(end,1),-pc_transi(end,2),pc_transi(end,3),nw_med(end,m+1)]*bpcnw_m;
      end
    
end
%% Save results
Rec_PC_NW_1990M12_h12_US_LW=for_pcnw;
save('.\forecast_results\Rec_PC_NW_1990M12_h12_US_LW','Rec_PC_NW_1990M12_h12_US_LW');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          FB                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Forward spread: Fama and Bliss (FB)
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, FB: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, FB: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, FB: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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


regrVar.h12.forwardSpreads = repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)...
                            -repmat(annMats(idxn_12)',T-12,1).*yields(1:end-12,idxn_12)...
                            -repmat(rf12,1,numn);                          
regrVar.h12.forwardSpreads = [dates(1:end-12,1),regrVar.h12.forwardSpreads]; % 2006M3-2022M12, 2Y-10Y 
         

% 1978M9-1978M10
regrVar.h12.forwardSpreads = regrVar.h12.forwardSpreads([1:207,210:end],:);

regrVar.h12.returns = regrVar.h12.returns([1:207,210:end],:);
%% FB forecast
for_fb = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y

for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
    forwardspread_med = regrVar.h12.forwardSpreads(1:340+i,2:5); % 1961M6-1989M12


    for m=1:4
        fs_m=standarized_mon(forwardspread_med(:,m));
        bfb_m = linear_reg(return_med(:,m),fs_m(1:end-12,1),1,'Skip',1);
        for_fb(i,:) = [1,fs_m(end,:)]*bfb_m;
    end

    
end
%% Save results
Rec_FB_1990M12_h12_US_LW=for_fb;
save('.\forecast_results\Rec_FB_1990M12_h12_US_LW','Rec_FB_1990M12_h12_US_LW');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          FB+AEN                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Forward spread: Fama and Bliss (FB)
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, FB+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, FB+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, FB+NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


vecn = (24:12:60)'; % n = 24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_12 = ismember(mats,vecn-12);


regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    


regrVar.h12.forwardSpreads = repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)...
                            -repmat(annMats(idxn_12)',T-12,1).*yields(1:end-12,idxn_12)...
                            -repmat(rf12,1,numn);                          
regrVar.h12.forwardSpreads = [dates(1:end-12,1),regrVar.h12.forwardSpreads]; % 2006M3-2022M12, 2Y-10Y 
         

% 1978M9-1978M10
regrVar.h12.forwardSpreads = regrVar.h12.forwardSpreads([1:207,210:end],:);

regrVar.h12.returns = regrVar.h12.returns([1:207,210:end],:);


%% FB + NW forecast
for_fbnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12
    forwardspread_med = regrVar.h12.forwardSpreads(1:340+i,2:5); % 1961M6-1989M12

     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);

    for m=1:4
        fs_m=standarized_mon(forwardspread_med(:,m));
        bfbnw_m = linear_reg(return_med(:,m),[fs_m(1:end-12,1),nw_med(1:end-12,m+1)],1,'Skip',1);
        for_fbnw(i,:) = [1,fs_m(end,:),nw_med(end,m+1)]*bfbnw_m;
    end

end
%% Save results
Rec_FB_NW_1990M12_h12_US_LW=for_fbnw;
save('.\forecast_results\Rec_FB_NW_1990M12_h12_US_LW','Rec_FB_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          CP                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Linear combination of forward rates: Cochrane and Piazzesi (2005)
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, CP: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, CP: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, CP: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

regrVar.h12.forwardrates = repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)...
                          -repmat(annMats(idxn_12)',T-12,1).*yields(1:end-12,idxn_12); % 1961M6-2022M12, 2Y-5Y
regrVar.h12.forwardrates = [dates(1:end-12,1),yields(1:end-12,12),regrVar.h12.forwardrates]; % 1961M3-2022M12, 1Y-5Y
        
regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    

% 1978M9-1978M10
regrVar.h12.forwardrates = regrVar.h12.forwardrates([1:207,210:end],:);

regrVar.h12.returns = regrVar.h12.returns([1:207,210:end],:);

%% CP forecast
for_cp = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y

for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12

   % Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=12-month
    rx_h12_ave=mean(regrVar.h12.returns(1:340+i,2:5),2); % 2Y-5Y average
    CP_h12_reg=fitlm(regrVar.h12.forwardrates(1:340+i,2:6),rx_h12_ave);  
    CP_12=CP_h12_reg.Fitted;
    
        cp_med = standarized_mon(CP_12);
        bcp = linear_reg(return_med,cp_med(1:end-12,1),1,'Skip',1);
        for_cp(i,:) = [1,cp_med(end,:)]*bcp;
   
end
%% Save results
Rec_CP_1990M12_h12_US_LW=for_cp;
save('.\forecast_results\Rec_CP_1990M12_h12_US_LW','Rec_CP_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          CP+AEN                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Linear combination of forward rates+Narrative weights: Cochrane and Piazzesi (2005)+AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, CP+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, CP+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, CP+NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


vecn = (24:12:60)'; % n = 24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_12 = ismember(mats,vecn-12);

regrVar.h12.forwardrates = repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)...
                          -repmat(annMats(idxn_12)',T-12,1).*yields(1:end-12,idxn_12); % 1961M6-2022M12, 2Y-5Y
regrVar.h12.forwardrates = [dates(1:end-12,1),yields(1:end-12,12),regrVar.h12.forwardrates]; % 1961M3-2022M12, 1Y-5Y
        
regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    

% 1978M9-1978M10
regrVar.h12.forwardrates = regrVar.h12.forwardrates([1:207,210:end],:);

regrVar.h12.returns = regrVar.h12.returns([1:207,210:end],:);
%% CP+NM forecast
for_cpnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12

   % Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=12-month
    rx_h12_ave=mean(regrVar.h12.returns(1:340+i,2:5),2); % 2Y-5Y average, 2006M6-2010M1
    CP_h12_reg=fitlm(regrVar.h12.forwardrates(1:340+i,2:6),rx_h12_ave);  
    CP_12=CP_h12_reg.Fitted;
    cp_med = standarized_mon(CP_12);

     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-1: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);

        for m=1:4
          bcpnw_m = linear_reg(return_med,[cp_med(1:end-12,1),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_cpnw(i,:) = [1,[cp_med(end,1),nw_med(end,m+1)]]*bcpnw_m;
        end
        
end
%% Save results
Rec_CP_NW_1990M12_h12_US_LW=for_cpnw;
save('.\forecast_results\Rec_CP_NW_1990M12_h12_US_LW','Rec_CP_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          LN                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Macro information: LN (2009,RFS)
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, LN: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, LN: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, LN: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Macro information
data_ln=readmatrix("Updated_LN_Macro_Factors_2024Feb.xlsx","Range","Sheet1","Range","B17:J717");

data_ln_rm = data_ln([1:207,210:end],:);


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

%% LN forecast
for_ln = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y

for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12


    % Ludvigson and Ng (2009,RFS)
     rx_h12_ave=mean(regrVar.h12.returns(1:340+i,2:5),2); % 2Y-5Y average
     LN_h12_reg=fitlm(data_ln_rm(1:340+i,[1,9,3,4,8]),rx_h12_ave);
     LN_h12=LN_h12_reg.Fitted;

    
        ln_med = standarized_mon(LN_h12);
        bln = linear_reg(return_med,ln_med(1:end-12,1),1,'Skip',1);
        for_ln(i,:) = [1,ln_med(end,:)]*bln;
   
end
%% Save results
Rec_LN_1990M12_h12_US_LW=for_ln;
save('.\forecast_results\Rec_LN_1990M12_h12_US_LW','Rec_LN_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          LN+AEN                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Macro information + Narrative weights: LN (2009,RFS) + AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, LN+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, LN+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, LN+NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Macro information
data_ln=readmatrix("Updated_LN_Macro_Factors_2024Feb.xlsx","Range","Sheet1","Range","B17:J717");

data_ln_rm = data_ln([1:207,210:end],:);

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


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

%% LN+NW forecast
for_lnnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12

    % Ludvigson and Ng (2009,RFS)
     rx_h12_ave=mean(regrVar.h12.returns(1:340+i,2:5),2); % 2Y-5Y average
     LN_h12_reg=fitlm(data_ln_rm(1:340+i,[1,9,3,4,8]),rx_h12_ave);
     LN_h12=LN_h12_reg.Fitted;

      % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);
     ln_med = standarized_mon(LN_h12);

        for m=1:4
          blnnw_m = linear_reg(return_med,[ln_med(1:end-12,1),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_lnnw(i,:) = [1,[ln_med(end,1),nw_med(end,m+1)]]*blnnw_m;
        end 

end
%% Save results
Rec_LN_NW_1990M12_h12_US_LW=for_lnnw;
save('.\forecast_results\Rec_LN_NW_1990M12_h12_US_LW','Rec_LN_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          CPo                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Cieslak and Povala (2015,RFS): CPo (inflation cycle)
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, CPo: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, CPo: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, CPo: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Trend inflation, CPo updated
load('CPo_updated_trend_1961M6_2019M10.mat')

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

%% CPo forecast
for_cpo = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
data_LW = data_LW([1:207,210:end],:);
CPo_updated_trend_1961M6_2019M10 = CPo_updated_trend_1961M6_2019M10([1:207,210:end],:);
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12

    % maturity-specific cycle caculation: 1961M6-1989M12, detrend
    yield_1Y_5Y=data_LW(1:340+i,13:12:61);
    cycle_1Y_5Y=NaN(size(CPo_updated_trend_1961M6_2019M10(1:340+i,:),1),5);
    for j=1:5
       reg_trend=fitlm(CPo_updated_trend_1961M6_2019M10(1:340+i,2),yield_1Y_5Y(1:end,j));
        cycle_1Y_5Y(:,j)=reg_trend.Residuals.Raw;
    end

    % average of duration-standardized excess returns across maturities: 2Y,3Y,...,20Y
    rx_h12=regrVar.h12.returns(1:340+i,2:5);% 1962M6-1990M12, 2Y-5Y
    dura_ave=[1/2,1/3,1/4,1/5];
    rx_h12_dura_ave=NaN(340+i,1); % 1962M6-1990M12
    for ii=1:340+i % 1962M6-1990M12
         rx_h12_dura_ave(ii,1)=mean(dura_ave.*rx_h12(ii,:));
    end

    cycle_ave=mean(cycle_1Y_5Y(:,2:5),2); % 2-5Y average

    rx_predict=fitlm([cycle_ave, cycle_1Y_5Y(:,1)],rx_h12_dura_ave);

    CPo_cf=rx_predict.Fitted;


        cpo_med = standarized_mon(CPo_cf);
        bcpo = linear_reg(return_med,cpo_med(1:end-12,1),1,'Skip',1);
        for_cpo(i,:) = [1,cpo_med(end,:)]*bcpo;
   
end
%% Save results
Rec_CPo_1990M12_h12_US_LW=for_cpo;
save('.\forecast_results\Rec_CPo_1990M12_h12_US_LW','Rec_CPo_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          CPo+AEN                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Cieslak and Povala (2015,RFS) + Narrative weights: CPo (inflation cycle) + AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, CPo+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, CPo+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, CPo+NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% Trend inflation, CPo updated
load('CPo_updated_trend_1961M6_2019M10.mat')

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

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

%% CPo+NW forecast
for_cponw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
data_LW = data_LW([1:207,210:end],:);
CPo_updated_trend_1961M6_2019M10 = CPo_updated_trend_1961M6_2019M10([1:207,210:end],:);
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M7-1989M12

    % maturity-specific cycle caculation: 1961M6-1989M12, detrend
    yield_1Y_5Y=data_LW(1:340+i,13:12:61);
    cycle_1Y_5Y=NaN(size(CPo_updated_trend_1961M6_2019M10(1:340+i,:),1),5);
    for j=1:5
       reg_trend=fitlm(CPo_updated_trend_1961M6_2019M10(1:340+i,2),yield_1Y_5Y(1:end,j));
        cycle_1Y_5Y(:,j)=reg_trend.Residuals.Raw;
    end
    % average of duration-standardized excess returns across maturities: 2Y,3Y,...,20Y
    rx_h12=regrVar.h12.returns(1:340+i,2:5);% 1962M6-1990M12, 2Y-5Y
    dura_ave=[1/2,1/3,1/4,1/5];
    rx_h12_dura_ave=NaN(340+i,1); % 1962M6-1990M12
    for ii=1:340+i % 1962M6-1990M12
         rx_h12_dura_ave(ii,1)=mean(dura_ave.*rx_h12(ii,:));
    end

    cycle_ave=mean(cycle_1Y_5Y(:,2:5),2); % 2-5Y average

    rx_predict=fitlm([cycle_ave, cycle_1Y_5Y(:,1)],rx_h12_dura_ave);

    CPo_cf=rx_predict.Fitted;


        cpo_med = standarized_mon(CPo_cf);

     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for jj = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,jj)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,jj) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);


        for m=1:4
          bcponw_m = linear_reg(return_med,[cpo_med(1:end-12,1),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_cponw(i,:) = [1,[cpo_med(end,1),nw_med(end,m+1)]]*bcponw_m;
        end 

end
%% Save results
Rec_CPo_NW_1990M12_h12_US_LW=for_cponw;
save('.\forecast_results\Rec_CPo_NW_1990M12_h12_US_LW','Rec_CPo_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          DRF                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2015M12, Out-of-sample predictive regressions
% Disaster risk factor: DRF 
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, DRF: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, DFR: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2014M12, rx_t+1:1962M6-2014M12, DFR: 1961M6-2013M12

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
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

% 
data_drf_raw=readmatrix("nvix_and_categories_timeseries_mar2016.xlsx",'Sheet','news_implied_volatility',"Range","A865:H1519");

% remove 1978M9-1978M10,1992M1
data_drf= data_drf_raw([1:207,210:367,369:end],:);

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

%% DRF forecast
for_drf = nan(300,4); % 1990M12-2015M12, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:300
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     drf_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     drf_t = data_drf(1:340+i,3:end); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(drf_t,2);
     drf_t_s = zscore(drf_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               drf_t_s(:,n) = winsor(drf_t_s(:,n),[2,98]);
               x_t = drf_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(drf_t_s(t,:)',[ones(length(pai),1), pai]);
             drf_pls(t,j) = beta_temp(end);
          end
     end

     drf_med= zscore(drf_pls);


      for m=1:4
          bdrf_m = linear_reg(return_med(:,m),drf_med(1:end-h,m+1),1,'Skip',1);
          for_drf(i,m) = [1,drf_med(end,m+1)]*bdrf_m;
      end
  
end
%% Save results
Rec_DRF_1990M12_h12_US_LW=for_drf;
save('.\forecast_results\Rec_DRF_1990M12_h12_US_LW','Rec_DRF_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          DRF+AEN                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2015M12, Out-of-sample predictive regressions
% Disaster risk factor + Narrative weights: DRF+AEN 
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, DRF+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, DFR+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2014M12, rx_t+1:1962M6-2014M12, DFR+NW: 1961M6-2013M12

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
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

% diaster risk weigths
data_drf_raw=readmatrix("nvix_and_categories_timeseries_mar2016.xlsx",'Sheet','news_implied_volatility',"Range","A865:H1519");

% remove 1978M9-1978M10,1992M1
data_drf= data_drf_raw([1:207,210:367,369:end],:);


% Narrative weights
data_nw_raw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1739");

% remove 1992M2
data_nw = data_nw_raw([1:365,367:end],:);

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

%% DRF+NW forecast
for_drfnw = nan(300,4); % 1990M12-2015M12, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:300
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];


     drf_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     drf_t = data_drf(1:340+i,3:end); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N1 = size(drf_t,2);
     drf_t_s = zscore(drf_t);
    for j1 = 1:size(y_temp,2)
        pai_drf = nan(N1,1);
         for n1 = 1:N1
               drf_t_s(:,n1) = winsor(drf_t_s(:,n1),[2,98]);
               x_t_drf = drf_t_s(:,n1);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta_drf = regress(x_t_drf(1:end-h),[ones(length(x_t_drf(1:end-h)),1),y_temp(:,j1)]);
               pai_drf(n1) = beta_drf(end);
          end
          for t1 = 1:340+i
             beta_temp_drf = regress(drf_t_s(t1,:)',[ones(length(pai_drf),1), pai_drf]);
             drf_pls(t1,j1) = beta_temp_drf(end);
          end
     end

     drf_med= zscore(drf_pls);


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N2 = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j2 = 1:size(y_temp,2)
        pai_nw = nan(N2,1);
         for n2 = 1:N2
               nw_t_s(:,n2) = winsor(nw_t_s(:,n2),[2,98]);
               x_t_nw = nw_t_s(:,n2);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta_nw = regress(x_t_nw(1:end-h),[ones(length(x_t_nw(1:end-h)),1),y_temp(:,j2)]);
               pai_nw(n2) = beta_nw(end);
          end
          for t2 = 1:340+i
             beta_temp_nw = regress(nw_t_s(t2,:)',[ones(length(pai_nw),1), pai_nw]);
             nw_pls(t2,j2) = beta_temp_nw(end);
          end
     end

     nw_med= zscore(nw_pls);


      for m=1:4
          bdrfnw_m = linear_reg(return_med(:,m),[drf_med(1:end-h,m+1),nw_med(1:end-h,m+1)],1,'Skip',1);
          for_drfnw(i,m) = [1,drf_med(end,m+1),nw_med(end,m+1)]*bdrfnw_m;
      end
  
end
%% Save results
Rec_DRF_NW_1990M12_h12_US_LW=for_drfnw;
save('.\forecast_results\Rec_DRF_NW_1990M12_h12_US_LW','Rec_DRF_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          EPU (1961M6-2019M10)                                                     %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% EPU
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, EPU: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, EPU: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, EPU: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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


% EPU: 2026M10-1961M6
data_epu_raw=readmatrix("US_Policy_Uncertainty_Data(Main News Index).csv","Range","A86:C786");

data_epu=nan(size(data_epu_raw,1),3);
for i = 1:size(data_epu_raw,1)
    data_epu(i,:)=data_epu_raw(end-i+1,:);
end

% 1978M9 and 1978M10 removed
data_epu_rm = data_epu([1:207,210:end],:);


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

%% EPU forecast
for_epu = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y

for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

        epu_med = standarized_mon(data_epu_rm(1:340+i,3)); % 1961M6-1989M12
        bepu = linear_reg(return_med,epu_med(1:end-12,1),1,'Skip',1);
        for_epu(i,:) = [1,epu_med(end,:)]*bepu;
   
end
%% Save results
Rec_EPU_1990M12_h12_US_LW=for_epu;
save('.\forecast_results\Rec_EPU_1990M12_h12_US_LW','Rec_EPU_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          EPU+AEN  (1961M6-2019M10)                                                    %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% EPU+NW 
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1962M6-1989M12, EPU+NW: 1961M6-1988M12
%                        (2) second sample 1961M6-1990M1, rx_t+1:1962M6-1990M1, EPU+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+1:1962M6-2018M10, EPU+NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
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

% EPU: 2026M10-1961M6
data_epu_raw=readmatrix("US_Policy_Uncertainty_Data(Main News Index).csv","Range","A86:C786");

data_epu=nan(size(data_epu_raw,1),3);
for i = 1:size(data_epu_raw,1)
    data_epu(i,:)=data_epu_raw(end-i+1,:);
end

% 1978M9 and 1978M10 removed
data_epu_rm = data_epu([1:207,210:end],:);

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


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

%% EPU+NW forecast
for_epunw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

      % pls
     y_temp = regrVar.h12.returns(1:328+i,2:5); %1962M6-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:328+i,2:5)];

     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,j)]);
               pai(n) = beta(end);
          end
          for t = 1:340+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,j) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);
        epu_med = standarized_mon(data_epu_rm(1:340+i,3)); % 1961M6-1989M12


        for m=1:4
          bepunw_m = linear_reg(return_med,[epu_med(1:end-12,1),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_epunw(i,:) = [1,[epu_med(end,1),nw_med(end,m+1)]]*bepunw_m;
        end 
    
   
end
%% Save results
Rec_EPU_NW_1990M12_h12_US_LW=for_epunw;
save('.\forecast_results\Rec_EPU_NW_1990M12_h12_US_LW','Rec_EPU_NW_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          IS_PLS                                                   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1965M7-2019M10, Out-of-sample predictive regressions
% Investor sentiment
% Recursive forecasting: (1) first sample 1965M7-1989M12, rx_t+1:1966M7-1989M12, IS_PLS: 1961M6-1988M12
%                        (2) second sample 1965M7-1990M1, rx_t+1:1966M7-1990M1, IS_PLS: 1961M6-1989M1
%                         ...
%                        (3) last sample 1965M7-2018M10, rx_t+1:1966M7-2018M10, IS_PLS: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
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

% Investor sentiment
data_is=readmatrix("SENTIMENT.xlsx","Sheet","DATA","Range","A92:N743");
data_sent_all = fillmissing(data_is(:,[1,4:8]),'linear');
data_is_rm = data_sent_all([1:158,161:end],2:end);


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

%% IS+NW forecast
for_isnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:279+i,2:5); % 1966M7-1989M12

     % pls
     y_temp = regrVar.h12.returns(1:279+i,2:5); %1966M7-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:279+i,2:5)];


   is_pls = nan(291+i,size(y_temp,2)); % 
   is_t = data_is_rm(1:291+i,:); % 1965M7-1989M12, individual 
   N1 = size(is_t,2);
   is_t_s = zscore(is_t);
 for ii = 1:size(y_temp,2)
       pai1 = nan(N1,1);
       for n1 = 1:N1
        is_t_s(:,n1) = winsor(is_t_s(:,n1),[2,98]);
        x_t1 = is_t_s(:,n1);
        % is_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
        beta1 = regress(x_t1(1:end-h),[ones(length(x_t1(1:end-h)),1),y_temp(:,ii)]);
        pai1(n1) = beta1(end);
       end
    for tt = 1:291+i
        beta_temp = regress(is_t_s(tt,:)',[ones(length(pai1),1), pai1]);
        is_pls(tt,ii) = beta_temp(end);
    end
end
    
        is_med = zscore(is_pls);

        for m=1:4
          bisnw_m = linear_reg(return_med,[is_med(1:end-12,m+1)],1,'Skip',1);
          for_isnw(i,:) = [1,[is_med(end,m+1)]]*bisnw_m;
        end 
end
%% Save results
Rec_IS_1990M12_h12_US_LW=for_isnw;
save('.\forecast_results\Rec_IS_1990M12_h12_US_LW','Rec_IS_1990M12_h12_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                          IS_PLS+AEN                                                     %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1965M7-2019M10, Out-of-sample predictive regressions
% Investor sentiment + Narrative weights: IS + AEN
% Recursive forecasting: (1) first sample 1965M7-1989M12, rx_t+1:1966M7-1989M12, IS_PLS+NW: 1961M6-1988M12
%                        (2) second sample 1965M7-1990M1, rx_t+1:1966M7-1990M1, IS_PLS+NW: 1961M6-1989M1
%                         ...
%                        (3) last sample 1965M7-2018M10, rx_t+1:1966M7-2018M10, IS_PLS+NW: 1961M6-2017M10

cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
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

% Investor sentiment
% data_is=readmatrix("SENTIMENT.xlsx","Sheet","DATA","Range","A92:C743");
data_is=readmatrix("SENTIMENT.xlsx","Sheet","DATA","Range","A92:N743");
data_sent_all = fillmissing(data_is(:,[1,4:8]),'linear');
data_is_rm = data_sent_all([1:158,161:end],2:end);

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1136:Q1785");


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

%% IS+NW forecast
for_isnw = nan(347,4); % 1990M12-2019M10, 2Y, 3Y, 4Y, 5Y
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:279+i,2:5); % 1966M7-1989M12

     % pls
     y_temp = regrVar.h12.returns(1:279+i,2:5); %1966M7-1989M12
     y_temp = [mean(y_temp,2), regrVar.h12.returns(1:279+i,2:5)];


   is_pls = nan(291+i,size(y_temp,2)); % 
   is_t = data_is_rm(1:291+i,:); % 1965M7-1989M12, individual 
   N1 = size(is_t,2);
   is_t_s = zscore(is_t);
 for ii = 1:size(y_temp,2)
       pai1 = nan(N1,1);
       for n1 = 1:N1
        is_t_s(:,n1) = winsor(is_t_s(:,n1),[2,98]);
        x_t1 = is_t_s(:,n1);
        % is_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
        beta1 = regress(x_t1(1:end-h),[ones(length(x_t1(1:end-h)),1),y_temp(:,ii)]);
        pai1(n1) = beta1(end);
       end
    for tt = 1:291+i
        beta_temp = regress(is_t_s(tt,:)',[ones(length(pai1),1), pai1]);
        is_pls(tt,ii) = beta_temp(end);
    end
end
    


     nw_pls = nan(291+i,size(y_temp,2)); % 1965M7-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:291+i,2:end-2); % 1965M7-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for jj = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-12: 1961M6-1988M12;  rx_t,n: 1962M6-1989M12
               beta = regress(x_t(1:end-h),[ones(length(x_t(1:end-h)),1),y_temp(:,jj)]);
               pai(n) = beta(end);
          end
          for t = 1:291+i
             beta_temp = regress(nw_t_s(t,:)',[ones(length(pai),1), pai]);
             nw_pls(t,jj) = beta_temp(end);
          end
     end

     nw_med= zscore(nw_pls);

        is_med = zscore(is_pls);

        for m=1:4
          bisnw_m = linear_reg(return_med,[is_med(1:end-12,m+1),nw_med(1:end-12,m+1)],1,'Skip',1);
          for_isnw(i,:) = [1,[is_med(end,m+1),nw_med(end,m+1)]]*bisnw_m;
        end 
end
%% Save results
Rec_IS_NW_1990M12_h12_US_LW=for_isnw;
save('.\forecast_results\Rec_IS_NW_1990M12_h12_US_LW','Rec_IS_NW_1990M12_h12_US_LW');
