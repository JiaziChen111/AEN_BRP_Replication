%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         Actual: GSW                                                       %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Actual excess returns  (1) first sample 1961M6-1989M12,  actual 1990M12
%                        (2) second sample 1961M6-1990M1,  actual 1991M1
%                         ...
%                        (3) last sample 1961M6-2018M10,  actual 2019M10
%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
data_GSW=readmatrix('GSW_monthly.xlsx','Sheet','NSS_smoothed','Range','A2:BI702'); % 1961M6-2019M10, 1M-60M
dates=data_GSW(:,1);
yields = data_GSW(:,2:61);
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
Rec_Actual_1990M12_h12_US_GSW=for_actual;
save('.\forecast_results\Rec_Actual_1990M12_h12_US_GSW','Rec_Actual_1990M12_h12_US_GSW');



%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         EH: GSW                                                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Expectation Hypothesis: sample mean of excess returns
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, forecast 1990M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, forecast 1991M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, forecast 2019M10
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
data_GSW=readmatrix('GSW_monthly.xlsx','Sheet','NSS_smoothed','Range','A2:BI702'); % 1961M6-2019M10, 1M-60M
dates=data_GSW(:,1);

yields = data_GSW(:,2:61);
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
Rec_EH_1990M12_h12_US_GSW=for_eh;
save('.\forecast_results\Rec_EH_1990M12_h12_US_GSW','Rec_EH_1990M12_h12_US_GSW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                           AEN: GSW                                                      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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
data_GSW=readmatrix('GSW_monthly.xlsx','Sheet','NSS_smoothed','Range','A2:BI702'); % 1961M6-2019M10, 1M-60M
dates=data_GSW(:,1);
yields = data_GSW(:,2:61);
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
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     % pls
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
      end
  
end
%% Save results
Rec_NW_1990M12_h12_US_GSW=for_nw;
save('.\forecast_results\Rec_NW_1990M12_h12_US_GSW','Rec_NW_1990M12_h12_US_GSW');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         Actual: FB                                                      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Actual excess returns  (1) first sample 1961M6-1989M12,  actual 1990M12
%                        (2) second sample 1961M6-1990M1,  actual 1991M1
%                         ...
%                        (3) last sample 1961M6-2018M10,  actual 2019M10
%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
data_FB=readmatrix('FB_monthly.xlsx','Sheet','Sheet1','Range','A2:F702'); % 1961M6-2019M10, 1Y-5Y
dates=data_FB(:,1);

mats = (12:12:60)';
     
annMats = mats/12;

T = length(data_FB);

yields = data_FB(:,2:6);


rf12 = yields(1:end-12,mats==12);
regrVar=[];

vecn = (24:12:60)'; % n =24,36,48,60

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
Rec_Actual_1990M12_h12_US_FB=for_actual;
save('.\forecast_results\Rec_Actual_1990M12_h12_US_FB','Rec_Actual_1990M12_h12_US_FB');

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                         EH: FB                                                          %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 1961M6-2019M10, Out-of-sample predictive regressions
% Expectation Hypothesis: sample mean of excess returns
% Recursive forecasting: (1) first sample 1961M6-1989M12, rx_t+12:1962M6-1989M12, forecast 1990M12
%                        (2) second sample 1961M6-1990M1, rx_t+12:1962M6-1990M1, forecast 1991M1
%                         ...
%                        (3) last sample 1961M6-2018M10, rx_t+12:1962M6-2018M10, forecast 2019M10
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('data');
%% Load data
data_FB=readmatrix('FB_monthly.xlsx','Sheet','Sheet1','Range','A2:F702'); % 1961M6-2019M10, 1Y-5Y
dates=data_FB(:,1);

mats = (12:12:60)';
     
annMats = mats/12;

T = length(data_FB);

yields = data_FB(:,2:6);


rf12 = yields(1:end-12,mats==12);
regrVar=[];

vecn = (24:12:60)'; % n =24,36,48,60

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
Rec_EH_1990M12_h12_US_FB=for_eh;
save('.\forecast_results\Rec_EH_1990M12_h12_US_FB','Rec_EH_1990M12_h12_US_FB');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                           AEN: FB                                                      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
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
data_FB=readmatrix('FB_monthly.xlsx','Sheet','Sheet1','Range','A2:F702'); % 1961M6-2019M10, 1Y-5Y
dates=data_FB(:,1);

mats = (12:12:60)';
     
annMats = mats/12;

T = length(data_FB);

yields = data_FB(:,2:6);


% Narrative weights
data_nw=readmatrix("187101-201910_nyt_narrative_weights.csv","Range","A1087:Q1785");

rf12 = yields(1:end-12,mats==12);
regrVar=[];

vecn = (24:12:60)'; % n =24,36,48,60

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
h=12;
for i = 1:347
    
    return_med = regrVar.h12.returns(1:328+i,2:5); % 1962M6-1989M12

     % pls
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
      end
end
%% Save results
Rec_NW_1990M12_h12_US_FB=for_nw;
save('.\forecast_results\Rec_NW_1990M12_h12_US_FB','Rec_NW_1990M12_h12_US_FB');

