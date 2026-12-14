function [msfe] = MSFE(x,y)
% Mean squared forecast error

msfe=sum((x-y).^2)/size(x,1);

end

