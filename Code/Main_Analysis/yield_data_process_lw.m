% Creates struct regrVar with returns and yield spreads for each horizon
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;
addpath('functions');
addpath('data');

%% Load bond data

% Bond yield
data_LW=readmatrix('LW_monthly.xlsx','Sheet','Sheet1','Range','A10:BI710'); % 1961M6-2019M10, 1M-60M
dates=data_LW(:,1);
yields = data_LW(:,2:61);
mats = (1:60)';
     
annMats = mats/12;

T = length(yields);


% Riskfree rates  
rf1 = yields(1:end-1,1)*1/12; 
rf3 = yields(1:end-3,3)*3/12;
rf6 = yields(1:end-6,6)*6/12;
rf12 = yields(1:end-12,mats==12);

regrVar=[];

%% 1 month horizon

vecn = (12:12:60)'; % n = 12,24,36,48,60

vecf= (12:12:60)'; % f=12,24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxf = ismember(mats,vecf);
idxn_1 = ismember(mats,vecn-1);
idxf_1 = ismember(mats,vecf-1);
idx12 = ismember(mats,12);

matsn = mats(idxn);
matsf = mats(idxf);
annMatsn = annMats(idxn);
annMatsf = annMats(idxf);

regrVar.h1.forwardrates = repmat(annMats(idxf)',T-1,1).*yields(1:end-1,idxf)...
                          -repmat(annMats(idxf_1)',T-1,1).*yields(1:end-1,idxf_1); % 1961M6-2019M9, 1Y-5Y
regrVar.h1.forwardrates=[dates(1:end-1,1),regrVar.h1.forwardrates]; % 1961M6-2019M9, 1Y-5Y

regrVar.h1.forwardrates_all = repmat(annMats(idxf)',T,1).*yields(1:end,idxf)...
                          -repmat(annMats(idxf_1)',T,1).*yields(1:end,idxf_1); % 1961M6-2019M10, 1Y-5Y
regrVar.h1.forwardrates_all=[dates(1:end,1),regrVar.h1.forwardrates_all]; % 1961M6-2019M10, 1Y-5Y


regrVar.h1.forwardSpreads = repmat(annMats(idxn)',T-1,1).*yields(1:end-1,idxn)...
                            -repmat(annMats(idxn_1)',T-1,1).*yields(1:end-1,idxn_1)...
                            -repmat(rf1,1,numn);                      
regrVar.h1.forwardSpreads=[dates(1:end-1,1),regrVar.h1.forwardSpreads];  % 1961M6-2019M9, 1Y-5Y

regrVar.h1.forwardSpreads_all = repmat(annMats(idxn)',T,1).*yields(1:end,idxn)...
                            -repmat(annMats(idxn_1)',T,1).*yields(1:end,idxn_1)...
                            -repmat(yields(1:end,1)*1/12,1,numn);                   
regrVar.h1.forwardSpreads_all=[dates(1:end,1),regrVar.h1.forwardSpreads_all]; % 1961M6-2019M10, 1Y-5Y


regrVar.h1.returns =  repmat(annMats(idxn)',T-1,1).*yields(1:end-1,idxn)... 
                     -repmat(annMats(idxn_1)',T-1,1).*yields(1+1:end,idxn_1)...
                     -repmat(rf1,1,numn) ;
regrVar.h1.returns=[dates(1+1:end,1),regrVar.h1.returns]; % 1961M7-2019M10, 1Y-5Y


regrVar.h1.rf = [dates(1:end-1,1),rf1]; % 1961M6-2019M9, 1Y-5Y      

% Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=1-month
rx_h1_ave=mean(regrVar.h1.returns(:,2:5),2); % 2Y-5Y average
CP_h1_reg=fitlm(regrVar.h1.forwardrates(:,2:6),rx_h1_ave);
CP_h1=CP_h1_reg.Fitted;
regrVar.h1.CP=[dates(1:end-1,1),CP_h1]; % 1961M6-2019M9

CP_h1_all=[ones(size(dates,1),1),regrVar.h1.forwardrates_all(:,2:6)]*table2array(CP_h1_reg.Coefficients(:,1));
regrVar.h1.CP_all=[dates(:,1),CP_h1_all]; % 1961M6-2019M10


% 3 PCs 
[~,score_transi,~] = pca(yields(1:end-1,1:60),'Centered',false); % 1961M6-2019M9, Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h1.PC3_std = [dates(1:end-1,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];

[~,score_transi,~] = pca(yields(1:end,1:60),'Centered',false); % 1961M6-2019M10,Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h1.PC3_std_all = [dates(1:end,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];

%% 3 month horizon
vecn = (12:12:60)'; % n =12,24,36,48,60,72,84,96,108,120

vecf= (12:12:60)'; % f=12,24,36,48,60,72,84,96,108,120

numn = length(vecn);

idxn = ismember(mats,vecn);
idxf = ismember(mats,vecf);
idxn_3 = ismember(mats,vecn-3);
idxf_3 = ismember(mats,vecf-3);


regrVar.h3.forwardrates = repmat(annMats(idxf)',T-3,1).*yields(1:end-3,idxf)...
                          -repmat(annMats(idxf_3)',T-3,1).*yields(1:end-3,idxf_3);
regrVar.h3.forwardrates=[dates(1:end-3,1),regrVar.h3.forwardrates]; % 1961M6-2019M7, 1Y-5Y
                      
regrVar.h3.forwardrates_all = repmat(annMats(idxf)',T,1).*yields(1:end,idxf)...
                          -repmat(annMats(idxf_3)',T,1).*yields(1:end,idxf_3);
regrVar.h3.forwardrates_all=[dates(1:end,1),regrVar.h3.forwardrates_all]; % 1961M6-2019M10, 1Y-5Y              


regrVar.h3.forwardSpreads = repmat(annMats(idxn)',T-3,1).*yields(1:end-3,idxn)...
                            -repmat(annMats(idxn_3)',T-3,1).*yields(1:end-3,idxn_3)...
                            -repmat(rf3,1,numn);                           
regrVar.h3.forwardSpreads=[dates(1:end-3,1),regrVar.h3.forwardSpreads]; % 1961M6-2019M7, 1Y-5Y                          
regrVar.h3.forwardSpreads_all = repmat(annMats(idxn)',T,1).*yields(1:end,idxn)...
                            -repmat(annMats(idxn_3)',T,1).*yields(1:end,idxn_3)...
                            -repmat(yields(1:end,3)*3/12,1,numn);                           
regrVar.h3.forwardSpreads_all=[dates(1:end,1),regrVar.h3.forwardSpreads_all]; % 1961M6-2019M10, 1Y-5Y   


regrVar.h3.returns = repmat(annMats(idxn)',T-3,1).*yields(1:end-3,idxn)... 
                     -repmat(annMats(idxn_3)',T-3,1).*yields(1+3:end,idxn_3)...
                     -repmat(rf3,1,numn);  
regrVar.h3.returns=[dates(1+3:end,1),regrVar.h3.returns]; % 1961M6-2019M7, 1Y-5Y                  
                 
                 
regrVar.h3.rf = [dates(1:end-3,1),rf3]; % 1961M6-2019M7,3M   

% Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=3-month
rx_h3_ave=mean(regrVar.h3.returns(:,2:5),2); % 2Y-5Y average
CP_h3_reg=fitlm(regrVar.h3.forwardrates(:,2:6),rx_h3_ave);
CP_h3=CP_h3_reg.Fitted;
regrVar.h3.CP=[dates(1:end-3,1),CP_h3]; % 1961M6-2019M7

CP_h3_all=[ones(size(dates,1),1),regrVar.h3.forwardrates_all(:,2:6)]*table2array(CP_h3_reg.Coefficients(:,1));
regrVar.h3.CP_all=[dates(:,1),CP_h3_all]; % 1961M6-2019M10

% 3 PCs 
[~,score_transi,~] = pca(yields(1:end-3,1:60),'Centered',false); % 1961M6-2019M7, Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h3.PC3_std = [dates(1:end-3,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];

[~,score_transi,~] = pca(yields(1:end,1:60),'Centered',false); % 1961M6-2019M10, Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h3.PC3_std_all = [dates(1:end,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];


%% 6 month horizon

vecn = (12:12:60)'; % n =12,24,36,48,60,72,84,96,108,120

vecf= (12:12:60)'; % f=12,24,36,48,60,72,84,96,108,120

numn = length(vecn);

idxn = ismember(mats,vecn);
idxf = ismember(mats,vecf);
idxn_6 = ismember(mats,vecn-6);
idxf_6 = ismember(mats,vecf-6);

regrVar.h6.forwardrates = repmat(annMats(idxf)',T-6,1).*yields(1:end-6,idxf)...
                          -repmat(annMats(idxf_6)',T-6,1).*yields(1:end-6,idxf_3);
regrVar.h6.forwardrates=[dates(1:end-6,1),regrVar.h6.forwardrates]; % 1961M6-2019M4, 1Y-5Y
                      
regrVar.h6.forwardrates_all = repmat(annMats(idxf)',T,1).*yields(1:end,idxf)...
                          -repmat(annMats(idxf_6)',T,1).*yields(1:end,idxf_6);
regrVar.h6.forwardrates_all=[dates(1:end,1),regrVar.h6.forwardrates_all]; % 1961M6-2019M10, 1Y-5Y              


regrVar.h6.forwardSpreads = repmat(annMats(idxn)',T-6,1).*yields(1:end-6,idxn)...
                            -repmat(annMats(idxn_6)',T-6,1).*yields(1:end-6,idxn_6)...
                            -repmat(rf6,1,numn);                           
regrVar.h6.forwardSpreads=[dates(1:end-6,1),regrVar.h6.forwardSpreads]; % 1961M6-2019M4, 1Y-5Y                          
regrVar.h6.forwardSpreads_all = repmat(annMats(idxn)',T,1).*yields(1:end,idxn)...
                            -repmat(annMats(idxn_6)',T,1).*yields(1:end,idxn_6)...
                            -repmat(yields(1:end,mats==6)*6/12,1,numn);                           
regrVar.h6.forwardSpreads_all=[dates(1:end,1),regrVar.h6.forwardSpreads_all]; % 1961M6-2019M10, 1Y-5Y   


regrVar.h6.returns = repmat(annMats(idxn)',T-6,1).*yields(1:end-6,idxn)... 
                     -repmat(annMats(idxn_6)',T-6,1).*yields(1+6:end,idxn_6)...
                     -repmat(rf6,1,numn);  
regrVar.h6.returns=[dates(1+6:end,1),regrVar.h6.returns]; % 1961M12-2019M10, 1Y-5Y                  
                 
                 
regrVar.h6.rf = [dates(1:end-6,1),rf6]; % 1961M6-2019M4, 6M   

% Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=6-month
rx_h6_ave=mean(regrVar.h6.returns(:,2:5),2); % 2Y-5Y average
CP_h6_reg=fitlm(regrVar.h6.forwardrates(:,2:6),rx_h6_ave);
CP_h6=CP_h6_reg.Fitted;
regrVar.h6.CP=[dates(1:end-6,1),CP_h6]; % 1961M6-2019M4

CP_h6_all=[ones(size(dates,1),1),regrVar.h6.forwardrates_all(:,2:6)]*table2array(CP_h6_reg.Coefficients(:,1));
regrVar.h6.CP_all=[dates(:,1),CP_h6_all]; % 1961M6-2019M10

% 3 PCs 
[~,score_transi,~] = pca(yields(1:end-6,1:60),'Centered',false); % 1961M6-2019M4, Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h6.PC3_std = [dates(1:end-6,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];

[~,score_transi,~] = pca(yields(1:end,1:60),'Centered',false); % 1961M6-2019M10,Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h6.PC3_std_all = [dates(1:end,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];


%% 12 month horizon
vecn = (24:12:60)'; % n =24,36,48,60

vecf= (24:12:60)'; % f=24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxf = ismember(mats,vecf);
idxn_12 = ismember(mats,vecn-12);
idxf_12 = ismember(mats,vecf-12);

regrVar.h12.forwardrates = repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)...
                          -repmat(annMats(idxn_12)',T-12,1).*yields(1:end-12,idxn_12); % 1961M6-2018M10, 2Y-10Y
regrVar.h12.forwardrates = [dates(1:end-12,1),yields(1:end-12,12),regrVar.h12.forwardrates]; % 1961M6-2018M10, 1Y-5Y
        
regrVar.h12.forwardrates_all = repmat(annMats(idxn)',T,1).*yields(1:end,idxn)...
                          -repmat(annMats(idxn_12)',T,1).*yields(1:end,idxn_12); % 1961M6-2019M10, 2Y-5Y
regrVar.h12.forwardrates_all = [dates(1:end,1),yields(1:end,12),regrVar.h12.forwardrates_all]; 


regrVar.h12.forwardSpreads = repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)...
                            -repmat(annMats(idxn_12)',T-12,1).*yields(1:end-12,idxn_12)...
                            -repmat(rf12,1,numn);                          
regrVar.h12.forwardSpreads = [dates(1:end-12,1),regrVar.h12.forwardSpreads]; % 1961M6-2018M10, 2Y-5Y   
                        
regrVar.h12.forwardSpreads_all = repmat(annMats(idxn)',T,1).*yields(1:end,idxn)...
                            -repmat(annMats(idxn_12)',T,1).*yields(1:end,idxn_12)...
                            -repmat(yields(1:end,mats==12),1,numn);                          
regrVar.h12.forwardSpreads_all = [dates(1:end,1),regrVar.h12.forwardSpreads_all]; % 1961M6-2019M10, 2Y-5Y  


regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2018M10, 2Y-5Y    
                 
regrVar.h12.rf = [dates(1:end-12,1),rf12]; % 1961M6-2018M10, 12M   

% Construct Cochrane and Piassezi(2005,AER): linear combination of forward rates h=12-month
rx_h12_ave=mean(regrVar.h12.returns(:,2:5),2); % 2Y-5Y average
CP_h12_reg=fitlm(regrVar.h12.forwardrates(:,2:6),rx_h12_ave);
CP_h12=CP_h12_reg.Fitted;

regrVar.h12.CP=[dates(1:end-12,1),CP_h12]; % 1961M6-2018M10
CP_h12_all=[ones(size(dates,1),1),regrVar.h12.forwardrates_all(:,2:6)]*table2array(CP_h12_reg.Coefficients(:,1));
regrVar.h12.CP_all=[dates(:,1),CP_h12_all]; % 1961M6-2019M10

% 3 PCs 
[~,score_transi,~] = pca(yields(1:end-12,1:60),'Centered',false); % 1961M6-2018M10, Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h12.PC3_std = [dates(1:end-12,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];

[~,score_transi,~] = pca(yields(1:end,1:60),'Centered',false); % 1961M6-2019M10,Maturity:1M-60M
pc_transi=PC_std(score_transi,3);
regrVar.h12.PC3_std_all = [dates(1:end,1),pc_transi(:,1),-pc_transi(:,2),pc_transi(:,3)];


%% Save the results
US_regrVar_1961M6_2019M10_LW=regrVar;
save('.\data\US_regrVar_1961M6_2019M10_LW','US_regrVar_1961M6_2019M10_LW');
         