cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

clear; close all; clc;
addpath('functions');
addpath('data');
%% load yield data
data_FB=readmatrix('FB_monthly.xlsx','Sheet','Sheet1','Range','A2:F702'); % 1961M6-2019M10, 1Y-5Y
dates=data_FB(:,1);

mats = (12:12:60)';
     
annMats = mats/12;

T = length(data_FB);

yields = data_FB(:,2:6);


rf12 = yields(1:end-12,mats==12);
regrVar=[];

%% 12 month horizon
vecn = (24:12:60)'; % n =24,36,48,60

numn = length(vecn);

idxn = ismember(mats,vecn);
idxn_12 = ismember(mats,vecn-12);

regrVar.h12.returns =  repmat(annMats(idxn)',T-12,1).*yields(1:end-12,idxn)... 
                     -repmat(annMats(idxn_12)',T-12,1).*yields(1+12:end,idxn_12)...
                     -repmat(rf12,1,numn);
regrVar.h12.returns=[dates(1+12:end,1),regrVar.h12.returns]; % 1962M6-2019M10, 2Y-5Y    
%%               
US_regrVar_1961M6_2019M10_FB=regrVar;
save('.\data\US_regrVar_1961M6_2019M10_FB','US_regrVar_1961M6_2019M10_FB');

