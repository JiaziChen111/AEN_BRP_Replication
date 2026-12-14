function [stat_all,coeff,t_stat_rr, p_stat_rr,adj_R] = lin_reg_RRDM(XX1,YY1,XX2,YY2,hh)
% Reverse Regression Delta Method by Wei and Wright(2013,JAE)

% XX1: (T-hh) by p matrix, independent variables
% YY1: (T-hh) by 1 vector, dependent variables
% XX2: T by p matrix, independent variables for reverse regression delta method
% YY2: T by 1 vector, dependent variable for reverse regression delta method
[~,pp]=size(XX1);
[~,coeff,t_stat,p_stat,adj_R]=lin_reg(XX1,YY1,hh);

[~,~,t_stat_rr, p_stat_rr]=Hodrick92v2_RR(XX2,YY2,hh);
stat_all=[coeff,t_stat_rr,p_stat_rr,[adj_R;NaN(pp-1,1)],t_stat,p_stat];
end

