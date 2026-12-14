function [tat_all,coeff,t_stat,p_stat,adj_R] = lin_reg(XX,YY,hh)
% XX: T by P matrix, independent variables without constant;
% YY: T by 1 vector, dependent variable
% hh: the length of holding periods

[TT, PP]=size(XX);


reg_try=fitlm(XX,YY); % already contains constant term in the regression

coeff=table2array(reg_try.Coefficients(2:end,1)); % PP by 1 vector

nw_try=NeweyWest_alt(reg_try.Residuals.Raw,XX); % (PP+1) by 1 vector

t_stat=coeff./nw_try(2:end,1);
df=TT-PP-1;
p_stat=(1-tcdf(abs(t_stat),df))*2;

adj_R=reg_try.Rsquared.Adjusted;


tat_all=[coeff,t_stat,p_stat,[adj_R;NaN(PP-1,1)]];
end

