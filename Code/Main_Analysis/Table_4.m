%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    Out-of-sample R-square     %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd 'D:\AEN_BRP_Replication\Code\Main_Analysis'
clear; close all; clc;

addpath('functions');
addpath('forecast_results');

%% Load forecasting results
load Rec_Actual_1990M12_h12_US_LW.mat
load Rec_EH_1990M12_h12_US_LW.mat
load Rec_NW_1990M12_h12_US_LW.mat
load Rec_PC_1990M12_h12_US_LW.mat
load Rec_PC_NW_1990M12_h12_US_LW.mat
load Rec_FB_1990M12_h12_US_LW.mat
load Rec_FB_NW_1990M12_h12_US_LW.mat
load Rec_CP_1990M12_h12_US_LW.mat
load Rec_CP_NW_1990M12_h12_US_LW.mat
load Rec_LN_1990M12_h12_US_LW.mat
load Rec_LN_NW_1990M12_h12_US_LW.mat
load Rec_CPo_1990M12_h12_US_LW.mat
load Rec_CPo_NW_1990M12_h12_US_LW.mat
load Rec_DRF_1990M12_h12_US_LW.mat
load Rec_DRF_NW_1990M12_h12_US_LW.mat
load Rec_EPU_1990M12_h12_US_LW.mat
load Rec_EPU_NW_1990M12_h12_US_LW.mat
load Rec_IS_1990M12_h12_US_LW.mat
load Rec_IS_NW_1990M12_h12_US_LW.mat

%% R_OOS^2, CW test
TABLE = nan(9*2,4);

[CWt_nw_eh,CWp_nw_eh,Roos_nw_eh] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EH_1990M12_h12_US_LW,Rec_NW_1990M12_h12_US_LW,'CW');

[CWt_pcnw_pc,CWp_pcnw_pc,Roos_pcnw_pc] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_PC_1990M12_h12_US_LW,Rec_PC_NW_1990M12_h12_US_LW,'CW');

[CWt_fbnw_fb,CWp_fbnw_fb,Roos_fbnw_fb] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_FB_1990M12_h12_US_LW,Rec_FB_NW_1990M12_h12_US_LW,'CW');

[CWt_cpnw_cp,CWp_cpnw_cp,Roos_cpnw_cp] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_CP_1990M12_h12_US_LW,Rec_CP_NW_1990M12_h12_US_LW,'CW');

[CWt_lnnw_ln,CWp_lnnw_ln,Roos_lnnw_ln] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_LN_1990M12_h12_US_LW,Rec_LN_NW_1990M12_h12_US_LW,'CW');

[CWt_cponw_cpo,CWp_cponw_cpo,Roos_cponw_cpo] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_CPo_1990M12_h12_US_LW,Rec_CPo_NW_1990M12_h12_US_LW,'CW');

[CWt_drfnw_drf,CWp_drfnw_drf,Roos_drfnw_drf] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW([1:25,27:301],:),Rec_DRF_1990M12_h12_US_LW,Rec_DRF_NW_1990M12_h12_US_LW,'CW');

[CWt_epunw_epu,CWp_epunw_epu,Roos_epunw_epu] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_EPU_1990M12_h12_US_LW,Rec_EPU_NW_1990M12_h12_US_LW,'CW');

[CWt_isnw_is,CWp_isnw_is,Roos_isnw_is] = perform_cw_dm_test(Rec_Actual_1990M12_h12_US_LW,Rec_IS_1990M12_h12_US_LW,Rec_IS_NW_1990M12_h12_US_LW,'CW');

%% Save results
TABLE(1,:) = Roos_nw_eh; TABLE(2,:) = CWp_nw_eh;
TABLE(3,:) = Roos_pcnw_pc; TABLE(4,:) = CWp_pcnw_pc;
TABLE(5,:) = Roos_fbnw_fb; TABLE(6,:) = CWp_fbnw_fb;
TABLE(7,:) = Roos_cpnw_cp; TABLE(8,:) = CWp_cpnw_cp;
TABLE(9,:) = Roos_lnnw_ln; TABLE(10,:) = CWp_lnnw_ln;
TABLE(11,:) = Roos_cponw_cpo; TABLE(12,:) = CWp_cponw_cpo;
TABLE(13,:) = Roos_drfnw_drf; TABLE(14,:) = CWp_drfnw_drf;
TABLE(15,:) = Roos_epunw_epu; TABLE(16,:) = CWp_epunw_epu;
TABLE(17,:) = Roos_isnw_is; TABLE(18,:) = CWp_isnw_is;

[~, cols] = size(TABLE);
cellTable = num2cell(TABLE); 

rowsToProcess = [2, 4,6,8,10,12,14,16,18];


for i = 1:length(rowsToProcess)
    rowIdx = rowsToProcess(i); 
    for j = 1:cols
        if ~isnan(TABLE(rowIdx, j)) 
            cellTable{rowIdx, j} = ['[', num2str(TABLE(rowIdx, j), '%.3f'), ']']; 
        end
    end
end

 writecell(cellTable, 'Main_Results.xlsx', 'Sheet', 'Table_4', 'Range', 'B3');