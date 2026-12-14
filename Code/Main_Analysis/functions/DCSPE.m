function [dcspe] = DCSPE(actual,forecast_m1,forecast_m2)
% Differences in cumulative squared prediction errors (DCSPE)

% Computing square forecast errors
ferror1 = (actual - forecast_m1).^2;
ferror2 = (actual - forecast_m2).^2;

dcspe = cumsum(ferror1)-cumsum(ferror2);

end

