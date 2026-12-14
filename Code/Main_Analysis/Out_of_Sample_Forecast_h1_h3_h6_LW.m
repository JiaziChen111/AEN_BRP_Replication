%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         Actual (h=1)                                                     
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Actual excess returns  (1) first sample 1961M6-1989M12,  actual 1990M1
%                        (2) second sample 1961M6-1990M1,  actual 1990M2
%                         ...
%                        (3) last sample 1961M6-2019M9,  actual 2019M10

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
rf1 = yields(1:end-1,1)*1/12; 

T = length(yields(:,1));

regrVar=[];

vecn = (12:12:60)'; % n =12,24,36,48,60
numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_1 = ismember(mats,vecn-1);


regrVar.h1.returns =  repmat(annMats(idxn)',T-1,1).*yields(1:end-1,idxn)... 
                     -repmat(annMats(idxn_1)',T-1,1).*yields(1+1:end,idxn_1)...
                     -repmat(rf1,1,numn) ;
regrVar.h1.returns=[dates(1+1:end,1),regrVar.h1.returns]; % 1961M7-2019M10, 1Y-5Y 

% 1978M9-1978M10
regrVar.h1.returns = regrVar.h1.returns([1:207,210:end],:);

%% Actual excess returns

for_actual = regrVar.h1.returns(341:end,3:6);  % 1990M1-2019M10, 2Y, 3Y, 4Y, 5Y

%% Save results
Rec_Actual_1990M1_h1_US_LW=for_actual;
save('.\forecast_results\Rec_Actual_1990M1_h1_US_LW','Rec_Actual_1990M1_h1_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         EH  (h=1)                                                       
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Expectation Hypothesis: sample mean of excess returns
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1961M7-1989M12, forecast 1990M1
%                        (2) second sample 1961M6-1990M1, rx_t+1:1961M7-1990M1, forecast 1990M2
%                         ...
%                        (3) last sample 1961M6-2019M9, rx_t+1:1961M7-2019M9, forecast 2019M10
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
rf1 = yields(1:end-1,1)*1/12; 

T = length(yields(:,1));

regrVar=[];


vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_1 = ismember(mats,vecn-1);

regrVar.h1.returns =  repmat(annMats(idxn)',T-1,1).*yields(1:end-1,idxn)... 
                     -repmat(annMats(idxn_1)',T-1,1).*yields(1+1:end,idxn_1)...
                     -repmat(rf1,1,numn) ;
regrVar.h1.returns=[dates(1+1:end,1),regrVar.h1.returns]; % 1961M7-2019M10, 1Y-5Y 

% 1978M9-1978M10
regrVar.h1.returns = regrVar.h1.returns([1:207,210:end],:);
%% EH forecast
for_eh = nan(358,4); % 1990M1-2019M10, 2Y, 3Y, 4Y, 5Y
for i = 1:358
    sample_med = regrVar.h1.returns(1:339+i,3:6); % 1961M7-1989M12
    for_eh(i,:)=mean(sample_med);
end
%% Save results
Rec_EH_1990M1_h1_US_LW=for_eh;
save('.\forecast_results\Rec_EH_1990M1_h1_US_LW','Rec_EH_1990M1_h1_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         AEN  (h=1)                                                      
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+1:1961M7-1989M12, NW: 1961M6-1989M11
%                        (2) second sample 1961M6-1990M1, rx_t+1:1961M7-1990M1, NW: 1961M6-1989M12
%                         ...
%                        (3) last sample 1961M6-2019M9, rx_t+1:1961M7-2019M9, NW: 1961M6-2019M8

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
rf1 = yields(1:end-1,1)*1/12; 

T = length(yields(:,1));

regrVar=[];

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_1 = ismember(mats,vecn-1);

regrVar.h1.returns =  repmat(annMats(idxn)',T-1,1).*yields(1:end-1,idxn)... 
                     -repmat(annMats(idxn_1)',T-1,1).*yields(1+1:end,idxn_1)...
                     -repmat(rf1,1,numn) ;
regrVar.h1.returns=[dates(1+1:end,1),regrVar.h1.returns]; % 1961M7-2019M10, 1Y-5Y 

% 1978M9-1978M10
regrVar.h1.returns = regrVar.h1.returns([1:207,210:end],:);
%% NW forecast
for_nw = nan(358,4); % 1990M1-2019M10, 2Y, 3Y, 4Y, 5Y
h=1;
for i = 1:358
    
    return_med = regrVar.h1.returns(1:339+i,3:6); % 1961M7-1989M12

     % pls
     y_temp = regrVar.h1.returns(1:339+i,3:6); %1961M7-1989M12
     y_temp = [mean(y_temp,2), regrVar.h1.returns(1:339+i,3:6)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-1: 1961M6-1989M11;  rx_t,n: 1961M7-1989M12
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
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-1,m+1),1,'Skip',1);
          for_nw(i,m) = [1,nw_med(end,m+1)]*bnw_m;
      end
  
end
%% Save results
Rec_NW_1990M1_h1_US_LW=for_nw;
save('.\forecast_results\Rec_NW_1990M1_h1_US_LW','Rec_NW_1990M1_h1_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              Actual   (h=3)                                                
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Actual excess returns  (1) first sample 1961M6-1989M12,  actual 1990M3
%                        (2) second sample 1961M6-1990M1,  actual 1990M4
%                         ...
%                        (3) last sample 1961M6-2019M7,  actual 2019M10
%%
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
rf3 = yields(1:end-3,1)*3/12; 

T = length(yields(:,1));

regrVar=[];

vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_3 = ismember(mats,vecn-3);


regrVar.h3.returns = repmat(annMats(idxn)',T-3,1).*yields(1:end-3,idxn)... 
                     -repmat(annMats(idxn_3)',T-3,1).*yields(1+3:end,idxn_3)...
                     -repmat(rf3,1,numn);  
regrVar.h3.returns=[dates(1+3:end,1),regrVar.h3.returns]; % 1961M9-2019M10, 1Y-5Y  

% 1978M9-1978M10
regrVar.h3.returns = regrVar.h3.returns([1:207,210:end],:);

%% Actual excess returns

for_actual = regrVar.h3.returns(341:end,3:6);  % 1990M3-2019M10, 2Y, 3Y, 4Y, 5Y

%% Save results
Rec_Actual_1990M3_h3_US_LW=for_actual;
save('.\forecast_results\Rec_Actual_1990M3_h3_US_LW','Rec_Actual_1990M3_h3_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                    EH   (h=3)                                                      
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Expectation Hypothesis: sample mean of excess returns
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+3:1961M9-1989M12, forecast 1990M3
%                        (2) second sample 1961M6-1990M1, rx_t+3:1961M9-1990M1, forecast 1990M4
%                         ...
%                        (3) last sample 1961M6-2019M7, rx_t+3:1961M9-2019M9, forecast 2019M10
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
rf3 = yields(1:end-3,1)*3/12; 

T = length(yields(:,1));

regrVar=[];


vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_3 = ismember(mats,vecn-3);


regrVar.h3.returns = repmat(annMats(idxn)',T-3,1).*yields(1:end-3,idxn)... 
                     -repmat(annMats(idxn_3)',T-3,1).*yields(1+3:end,idxn_3)...
                     -repmat(rf3,1,numn);  
regrVar.h3.returns=[dates(1+3:end,1),regrVar.h3.returns]; % 1961M9-2019M10, 1Y-5Y  

% 1978M9-1978M10
regrVar.h3.returns = regrVar.h3.returns([1:207,210:end],:);
%% EH forecast
for_eh = nan(356,4); % 1990M3-2019M10, 2Y, 3Y, 4Y, 5Y
for i = 1:356
    sample_med = regrVar.h3.returns(1:337+i,3:6); % 1961M9-1989M12
    for_eh(i,:)=mean(sample_med);
end
%% Save results
Rec_EH_1990M3_h3_US_LW=for_eh;
save('.\forecast_results\Rec_EH_1990M3_h3_US_LW','Rec_EH_1990M3_h3_US_LW');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                    AEN (h=3)                                                      
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+3:1961M9-1989M12, NW: 1961M6-1989M9
%                        (2) second sample 1961M6-1990M1, rx_t+3:1961M9-1990M1, NW: 1961M6-1989M10
%                         ...
%                        (3) last sample 1961M6-2019M7, rx_t+3:1961M9-2019M7, NW: 1961M6-2019M4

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
rf3 = yields(1:end-3,1)*3/12; 

T = length(yields(:,1));

regrVar=[];

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");


vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_3 = ismember(mats,vecn-3);


regrVar.h3.returns = repmat(annMats(idxn)',T-3,1).*yields(1:end-3,idxn)... 
                     -repmat(annMats(idxn_3)',T-3,1).*yields(1+3:end,idxn_3)...
                     -repmat(rf3,1,numn);  
regrVar.h3.returns=[dates(1+3:end,1),regrVar.h3.returns]; % 1961M9-2019M10, 1Y-5Y  

% 1978M9-1978M10
regrVar.h3.returns = regrVar.h3.returns([1:207,210:end],:);
%% NW forecast
for_nw = nan(356,4); % 1990M3-2019M10, 2Y, 3Y, 4Y, 5Y
h=3;
for i = 1:356
    
    return_med = regrVar.h3.returns(1:337+i,3:6); % 1961M9-1989M12

     % pls
     y_temp = regrVar.h3.returns(1:337+i,3:6); %1961M9-1989M12
     y_temp = [mean(y_temp,2), regrVar.h3.returns(1:337+i,3:6)];

     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-1: 1961M6-1989M9;  rx_t,n: 1961M9-1989M12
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
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-3,m+1),1,'Skip',1);
          for_nw(i,m) = [1,nw_med(end,m+1)]*bnw_m;
      end
  
end
%% Save results
Rec_NW_1990M3_h3_US_LW=for_nw;
save('.\forecast_results\Rec_NW_1990M3_h3_US_LW','Rec_NW_1990M3_h3_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                         Actual    (h=6)                                               
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Actual excess returns  (1) first sample 1961M6-1989M12,  actual 1990M6
%                        (2) second sample 1961M6-1990M1,  actual 1990M7
%                         ...
%                        (3) last sample 1961M6-2019M7,  actual 2019M10
%%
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
rf6 = yields(1:end-6,1)*6/12; 

T = length(yields(:,1));

regrVar=[];

vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_6 = ismember(mats,vecn-6);


regrVar.h6.returns = repmat(annMats(idxn)',T-6,1).*yields(1:end-6,idxn)... 
                     -repmat(annMats(idxn_6)',T-6,1).*yields(1+6:end,idxn_6)...
                     -repmat(rf6,1,numn);  
regrVar.h6.returns=[dates(1+6:end,1),regrVar.h6.returns]; % 1961M12-2019M10, 1Y-5Y 

% 1978M9-1978M10
regrVar.h6.returns = regrVar.h6.returns([1:207,210:end],:);
%% Actual excess returns

for_actual = regrVar.h6.returns(341:end,3:6);  % 1990M6-2019M10, 2Y, 3Y, 4Y, 5Y

%% Save results
Rec_Actual_1990M6_h6_US_LW=for_actual;
save('.\forecast_results\Rec_Actual_1990M6_h6_US_LW','Rec_Actual_1990M6_h6_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                  EH   (h=6)                                                      
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Expectation Hypothesis: sample mean of excess returns
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+6:1961M12-1989M12, forecast 1990M6
%                        (2) second sample 1961M6-1990M1, rx_t+6:1961M12-1990M1, forecast 1990M7
%                         ...
%                        (3) last sample 1961M6-2019M4, rx_t+6:1961M12-2019M4, forecast 2019M10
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
rf6 = yields(1:end-6,1)*6/12; 

T = length(yields(:,1));

regrVar=[];

vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_6 = ismember(mats,vecn-6);

regrVar.h6.returns = repmat(annMats(idxn)',T-6,1).*yields(1:end-6,idxn)... 
                     -repmat(annMats(idxn_6)',T-6,1).*yields(1+6:end,idxn_6)...
                     -repmat(rf6,1,numn);  
regrVar.h6.returns=[dates(1+6:end,1),regrVar.h6.returns]; % 1961M12-2019M10, 1Y-5Y 

% 1978M9-1978M10
regrVar.h6.returns = regrVar.h6.returns([1:207,210:end],:);
%% EH forecast
for_eh = nan(353,4); % 1990M6-2019M10, 2Y, 3Y, 4Y, 5Y
for i = 1:353
    sample_med = regrVar.h6.returns(1:334+i,3:6); % 1961M12-1989M12
    for_eh(i,:)=mean(sample_med);
end
%% Save results
Rec_EH_1990M6_h6_US_LW=for_eh;
save('.\forecast_results\Rec_EH_1990M6_h6_US_LW','Rec_EH_1990M6_h6_US_LW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                    AEN  (h=6)                                                    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Narrative weights: AEN
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+6:1961M12-1989M12, NW: 1961M6-1989M6
%                        (2) second sample 1961M6-1990M1, rx_t+6:1961M12-1990M1, NW: 1961M6-1989M7
%                         ...
%                        (3) last sample 1961M6-2019M4, rx_t+6:1961M12-2019M4, NW: 1961M6-2018M10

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
rf6 = yields(1:end-6,1)*6/12; 

T = length(yields(:,1));

regrVar=[];

% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

vecn = (12:12:60)'; % n =12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_6 = ismember(mats,vecn-6);

regrVar.h6.returns = repmat(annMats(idxn)',T-6,1).*yields(1:end-6,idxn)... 
                     -repmat(annMats(idxn_6)',T-6,1).*yields(1+6:end,idxn_6)...
                     -repmat(rf6,1,numn);  
regrVar.h6.returns=[dates(1+6:end,1),regrVar.h6.returns]; % 1961M12-2019M10, 1Y-5Y 

% 1978M9-1978M10
regrVar.h6.returns = regrVar.h6.returns([1:207,210:end],:);
%% NW forecast
for_nw = nan(353,4); % 1990M6-2019M10, 2Y, 3Y, 4Y, 5Y
h=6;
for i = 1:353
    
    return_med = regrVar.h6.returns(1:334+i,3:6); % 1961M12-1989M12

     % pls
     y_temp = regrVar.h6.returns(1:334+i,3:6); %1961M9-1989M12
     y_temp = [mean(y_temp,2), regrVar.h6.returns(1:334+i,3:6)];


     nw_pls = nan(340+i,size(y_temp,2)); % 1961M6-1989M12 (1978M9-1978M10 missing)
     nw_t = data_nw(1:340+i,2:end-2); % 1961M6-1989M12 (1978M9-1978M10 missing), individual NW
     N = size(nw_t,2);
     nw_t_s = zscore(nw_t);
    for j = 1:size(y_temp,2)
        pai = nan(N,1);
         for n = 1:N
               nw_t_s(:,n) = winsor(nw_t_s(:,n),[2,98]);
               x_t = nw_t_s(:,n);
               % NW_i,t-6: 1961M6-1989M6;  rx_t,n: 1961M12-1989M12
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
          bnw_m = linear_reg(return_med(:,m),nw_med(1:end-6,m+1),1,'Skip',1);
          for_nw(i,m) = [1,nw_med(end,m+1)]*bnw_m;
      end
  
end
%% Save results
Rec_NW_1990M6_h6_US_LW=for_nw;
save('.\forecast_results\Rec_NW_1990M6_h6_US_LW','Rec_NW_1990M6_h6_US_LW');


