function resBoot = reg_forBoot_h12_PLS1(yieldsBoot,factorsBoot,hValue)
% Input:   yieldsBoot: the bootstrapped yield, 1961M6-2019M10, 1M-60M
%          factorsBoot: the bootstrapped factors, pca+nw, 1961M6-2019M10
%          hValue: hold priods

% Output: resBoot contains (1) coefficients for pca and nw for different maturities
%                          (2) t-statistics for pca and nw for different maturities
%                          (3) p values for pca and nw for different maturities

vecn = (24:12:60)'; % n =24,36,48,60

numn = length(vecn);

[TT,~]=size(yieldsBoot);
mats =  (1:60)';
annMats = mats/12;

idxn = ismember(mats,vecn);
idxn_12 = ismember(mats,vecn-hValue);


yieldsBootused=yieldsBoot;
rf12_Boot = yieldsBoot(1:end-12,12)*12/12;% risk free rate: 12M

returns_Boot =  repmat(annMats(idxn)',TT-hValue,1).*yieldsBootused(1:end-hValue,idxn)... 
                     -repmat(annMats(idxn_12)',TT-hValue,1).*yieldsBootused(1+hValue:end,idxn_12)...
                     -repmat(rf12_Boot,1,numn) ;

pca_coef_boot=NaN(5,3);% numYields by 3
pca_t_boot=NaN(5,3);% numYields by 3
pca_p_boot=NaN(5,3);% numYields by 3
nw_coef_boot=NaN(5,1);% numYields by 1
nw_t_boot=NaN(5,1);% numYields by 1
nw_p_boot=NaN(5,1);% numYields by 1


[~,score_transi_boot,~] = pca(yieldsBoot(1:end-hValue,3:60),'Centered',false); % 1961M6-2018M10, Maturity:3M-60M
pc_transi_boot=PC_std(score_transi_boot,3);
pc_transi_boot1 = [pc_transi_boot([1:207,210:end],1),-pc_transi_boot([1:207,210:end],2),pc_transi_boot([1:207,210:end],3)];

% NW-PLS: 1961M6-2018M10, Mean and 2Y-5Y
y_temp0 = returns_Boot([1:207,210:end],:); 
y_temp0 = [mean(y_temp0,2), y_temp0];
nw_pls0 = nan(TT-hValue-2,size(y_temp0,2)); % 
nw_t0 =factorsBoot(:,1:TT-hValue-2)'; % 1961M6-2018M10, 14 individual NW
N0 = size(nw_t0,2);
nw_t_s0 = zscore(nw_t0);
for i = 1:size(y_temp0,2)
    pai = nan(N0,1);
    for n = 1:N0
        nw_t_s0(:,n) = winsor(nw_t_s0(:,n),[2,98]);
        x_t0 = nw_t_s0(:,n);
        % NW_i,t-1: 1961M6-2017M10;  rx_t,n: 1962M6-2018M10
        beta = regress(x_t0(1:end-hValue),[ones(length(x_t0(1:end-hValue)),1),y_temp0(1:end-hValue,i)]);
        pai(n) = beta(end);
    end
    for t = 1:TT-hValue-2
        beta_temp = regress(nw_t_s0(t,:)',[ones(length(pai),1), pai]);
        nw_pls0(t,i) = beta_temp(end);
    end
end

factorsBoot_nw_std=zscore(nw_pls0); % standardized: zero mean, unit variance

% mat=average
[tat_boot]=lin_reg([pc_transi_boot1,factorsBoot_nw_std(:,1)],mean(returns_Boot([1:207,210:end],:),2),hValue); % Average
pca_coef_boot(1,:)=tat_boot(1:3,1)'; pca_t_boot(1,:)=tat_boot(1:3,2)'; 
pca_p_boot(1,:)=tat_boot(1:3,3)'; nw_coef_boot(1,:)=tat_boot(4,1); 
nw_t_boot(1,:)=tat_boot(4,2); nw_p_boot(1,:)=tat_boot(4,3); 

% mat=2Y
[tat_boot]=lin_reg([pc_transi_boot1,factorsBoot_nw_std(:,2)],returns_Boot([1:207,210:end],1),hValue);% 2Y
pca_coef_boot(2,:)=tat_boot(1:3,1)'; pca_t_boot(2,:)=tat_boot(1:3,2)'; 
pca_p_boot(2,:)=tat_boot(1:3,3)'; nw_coef_boot(2,:)=tat_boot(4,1); 
nw_t_boot(2,:)=tat_boot(4,2); nw_p_boot(2,:)=tat_boot(4,3); 

% mat=3Y
[tat_boot]=lin_reg([pc_transi_boot1,factorsBoot_nw_std(:,3)],returns_Boot([1:207,210:end],2)*12/hValue,hValue);% 3Y
pca_coef_boot(3,:)=tat_boot(1:3,1)'; pca_t_boot(3,:)=tat_boot(1:3,2)'; 
pca_p_boot(3,:)=tat_boot(1:3,3)'; nw_coef_boot(3,:)=tat_boot(4,1); 
nw_t_boot(3,:)=tat_boot(4,2); nw_p_boot(3,:)=tat_boot(4,3); 

% mat=5Y
[tat_boot]=lin_reg([pc_transi_boot1,factorsBoot_nw_std(:,4)],returns_Boot([1:207,210:end],3),hValue); % 4Y
pca_coef_boot(4,:)=tat_boot(1:3,1)'; pca_t_boot(4,:)=tat_boot(1:3,2)'; 
pca_p_boot(4,:)=tat_boot(1:3,3)'; nw_coef_boot(4,:)=tat_boot(4,1); 
nw_t_boot(4,:)=tat_boot(4,2); nw_p_boot(4,:)=tat_boot(4,3); 

% mat=5Y
[tat_boot]=lin_reg([pc_transi_boot1,factorsBoot_nw_std(:,5)],returns_Boot([1:207,210:end],4),hValue); % 5Y
pca_coef_boot(5,:)=tat_boot(1:3,1)'; pca_t_boot(5,:)=tat_boot(1:3,2)'; 
pca_p_boot(5,:)=tat_boot(1:3,3)'; nw_coef_boot(5,:)=tat_boot(4,1); 
nw_t_boot(5,:)=tat_boot(4,2); nw_p_boot(5,:)=tat_boot(4,3); 


resBoot=[];
resBoot.pcacoef=pca_coef_boot;
resBoot.pcat=pca_t_boot;
resBoot.pcap=pca_p_boot;
resBoot.nwcoef=nw_coef_boot;
resBoot.nwt=nw_t_boot;
resBoot.nwp=nw_p_boot;
end

