cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

clear; close all; clc;
addpath('functions');
addpath('data');
%% load yield data
data_GSW=readmatrix('GSW_monthly.xlsx','Sheet','NSS_smoothed','Range','A2:BI702'); % 1961M6-2019M10, 1M-60M
dates=data_GSW(:,1);

mats = (1:60)';
     
annMats = mats/12;

T = length(data_GSW);

yields = data_GSW(:,2:61);

rf12 = yields(1:end-12,mats==12);
regrVar=[];

%% 12 month horizon
vecn = (24:12:60)'; % n =24,36,48,60

vecf= (24:12:60)'; % f=24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxf = ismember(mats,vecf);
idxn_12 = ismember(mats,vecn-12);
idxf_12 = ismember(mats,vecf-12);


regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    
                 
regrVar.h12.rf = [dates(1:end-12,1),rf12]; % 1961M6-2018M10, 12M   

%%
US_regrVar_1961M6_2019M10_GSW=regrVar;
save('.\data\US_regrVar_1961M6_2019M10_GSW','US_regrVar_1961M6_2019M10_GSW');
                      