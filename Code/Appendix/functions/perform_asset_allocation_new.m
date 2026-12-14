function [utility,Sharpe,mppm,wrisk,pf_return,turnover,aim] = ...
    perform_asset_allocation_new(actual,risk_free,forecast,vol_forecast,risk_aversion,bound_type,bounds,tc_bp,opts)

%% perform_asset_allocation.m  (extended with financing costs, volatility targeting, turnover control)
%
%   新增可选输入 opts（结构体，缺省则全部关闭，结果与原函数完全一致）:
%   ---------------------------------------------------------
%   opts.fin_spread_bp = 杠杆融资成本利差（年化, bp），对 max(w-1,0) 部分收取 [默认 0]
%   opts.short_cost_bp = 做空成本（年化, bp），对 max(-w,0) 部分收取       [默认 0]
%   opts.vol_target    = 目标年化波动率（小数，如 0.10）；0 = 不做波动率目标 [默认 0]
%   opts.real_vol      = P×1 或 P×nAss 的实际波动率序列（trailing realized vol，
%                        用形成日之前的收益估计，外部计算后传入）
%   opts.trade_rate    = Garleanu-Pedersen 部分调整速率 kappa ∈ (0,1]，
%                        1 = 完全再平衡（原行为），0.25/0.5 = 换手控制      [默认 1]
%
%   输出 wrisk 为实际持仓权重（经 VT 缩放、bounds、GP 调整后的实现值）
%-----------------------------------------------------------------------------------------------------------------------

% Error checking input parameters
if (nargin < 7)
   error ('PerformAssetAllocation.m: Not enough input arguments');
end
if (nargin > 9)
    error('PerformAssetAllocation.m: Too many input arguments');
end
if (size(actual,1) ~= size(forecast,1))
   error('PerformAssetAllocation.m: Length of input variables is not the same');
end
if (size(risk_free,1) ~= size(vol_forecast,1))
   error('PerformAssetAllocation.m: Length of input variables is not the same');
end
if (size(actual,1) ~= size(vol_forecast,1))
   error('PerformAssetAllocation.m: Length of input variables is not the same');
end
if (size(actual,2) ~= size(forecast,2))
    error('PerformAssetAllocation.m: Length of input variables is not the same');
end
if (size(forecast,2) ~= size(vol_forecast,2))
    error('PerformAssetAllocation.m: Length of input variables is not the same');
end
if (~strcmp(bound_type,'Returns') && ~strcmp(bound_type,'Weights'))
    error('PerformAssetAllocation.m: Wrong specification for bounds');
end

%-----------------------------------------------------------------------------------------------------------------------
%% PRELIMINARIES
%-----------------------------------------------------------------------------------------------------------------------

if nargin < 8,  tc_bp = 0;          end
if nargin < 9,  opts  = struct();   end

% --- friction parameters (defaults: all off => identical to original function)
if ~isfield(opts,'fin_spread_bp'), opts.fin_spread_bp = 0;    end
if ~isfield(opts,'short_cost_bp'), opts.short_cost_bp = 0;    end
if ~isfield(opts,'vol_target'),    opts.vol_target    = 0;    end
if ~isfield(opts,'real_vol'),      opts.real_vol      = [];   end
if ~isfield(opts,'trade_rate'),    opts.trade_rate    = 1;    end

fin_spread = opts.fin_spread_bp/10000;   % annualized, decimal
short_cost = opts.short_cost_bp/10000;   % annualized, decimal
kappa      = opts.trade_rate;

lower_bound = bounds(1);
upper_bound = bounds(2);

tc          = tc_bp/10000;
[nObs,nAss] = size(actual);
turnover    = nan(nObs-1,nAss);
pf_return   = nan(nObs,nAss);
fin_cost    = zeros(nObs,nAss);

%-----------------------------------------------------------------------------------------------------------------------
%% COMPUTING WEIGHT TO THE RISKY ASSET  (aim portfolio)
%-----------------------------------------------------------------------------------------------------------------------

% Mean-variance aim weights
aim = (forecast./vol_forecast)./risk_aversion;

% --- Volatility targeting: scale aim weights toward target volatility
%     sigma*_t scaling uses trailing realized volatility (Moreira & Muir, 2017;
%     Barroso & Santa-Clara, 2015; Harvey et al., 2018)
if opts.vol_target > 0
    if isempty(opts.real_vol)
        % Fallback: trailing 12-period std of realized excess returns,
        % shifted by one period to avoid look-ahead (first 12 obs = NaN)
        real_vol = nan(size(actual));
        for j = 1:nAss
            real_vol(:,j) = movstd(actual(:,j),[11 0],'omitnan');
        end
        real_vol = [nan(1,nAss); real_vol(1:end-1,:)];
    else
        real_vol = opts.real_vol;
        if size(real_vol,2) == 1
            real_vol = repmat(real_vol,1,nAss);
        end
    end
    vt_scale = opts.vol_target ./ real_vol;
    vt_scale(isnan(vt_scale)) = 1;                 % no scaling when vol unavailable
    aim = aim .* vt_scale;
end

% Keeping aim weights within user specified bounds
if strcmp(bound_type,'Weights')
    aim(aim < lower_bound) = lower_bound;
    aim(aim > upper_bound) = upper_bound;
end

%-----------------------------------------------------------------------------------------------------------------------
%% COMPUTING AVERAGE UTILITY AND SHARPE RATIOS
%-----------------------------------------------------------------------------------------------------------------------

risk_free = repmat(risk_free,1,nAss);

% Realized weights: Garleanu & Pedersen (2013) partial adjustment toward aim
wrisk       = nan(nObs,nAss);
wrisk(1,:)  = aim(1,:);                            % start at aim
if kappa == 1
    wrisk     = aim;                               % full rebalancing = original behavior
end

for tIndx = 1:nObs

    % --- Financing costs on the position HELD during period tIndx
    %     levered long: max(w-1,0) financed at rf + spread (repo-based);
    %     short:        max(-w,0) charged repo specialness / borrowing fee
    fin_cost(tIndx,:) = max(wrisk(tIndx,:)-1,0).*fin_spread ...
                      + max(-wrisk(tIndx,:),0).*short_cost;

    if tIndx < nObs

        % Evolution of wealth
        wealth_total_end_t  = 1 + risk_free(tIndx,:) + wrisk(tIndx,:).*actual(tIndx,:);
        wealth_risky_end_t  = wrisk(tIndx,:).*(1+risk_free(tIndx,:)+actual(tIndx,:));

        % Drifted (pre-rebalancing) weight at end of period
        w_drift             = wealth_risky_end_t./wealth_total_end_t;

        % GP partial adjustment toward aim: trade only fraction kappa of the gap
        if kappa < 1
            wrisk(tIndx+1,:) = w_drift + kappa.*(aim(tIndx+1,:) - w_drift);
            % keep realized weights within bounds (convex interval)
            wrisk(tIndx+1,:) = min(max(wrisk(tIndx+1,:),lower_bound),upper_bound);
        end

        % Turnover actually traded
        turnover(tIndx,:)   = abs(wrisk(tIndx+1,:) - w_drift);

        % Portfolio return net of transaction costs and financing costs
        pf_return(tIndx,:)  = (1+risk_free(tIndx,:) + wrisk(tIndx,:).*actual(tIndx,:)) ...
                              .*(1-tc.*turnover(tIndx,:)) - 1 - fin_cost(tIndx,:);

    else

        pf_return(tIndx,:)  = risk_free(tIndx,:) + wrisk(tIndx,:).*actual(tIndx,:) ...
                              - fin_cost(tIndx,:);

    end

end

% Computing average utilities, Sharpe ratios, and manipulation-proof performance measures
utility         = mean(pf_return) - 0.5*risk_aversion*var(pf_return);
pf_excess_ret   = pf_return - risk_free;
Sharpe          = mean(pf_excess_ret)./std(pf_excess_ret);
mppm            = (1/(1-risk_aversion)).*log(mean((exp(pf_return)./exp(risk_free)).^(1-risk_aversion)));

end