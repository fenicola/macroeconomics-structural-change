%% EXERCISE 3 – Structural Change, a Multi-period, Two-Consumer Model
% a) Set up of Four Economies and their Income Paths
clear; clc; close all;

% Parameters
params.omega_a = 0.33;
params.omega_m = 0.33;
params.omega_s = 0.33;
params.epsilon = 0.75;        % < 1
params.c_bar_a = -30;         % necessity
params.c_bar_m = 0;           % neutral
params.c_bar_s = +20;         % luxury
prices = [1, 1, 1];           

Tmax   = 100;
W0     = 200;                 % initial aggregate income
split  = [0.5, 0.5];          % two consumers, 50/50

%growth parameters
alpha = 0.07;                 % costant
beta  = 0.010;                 % exponential
gamma = 100;                   % logarithmic
delta = 0.000054;                 % additive

% Setting Income vectors
W_const = nan(Tmax,1);  W_const(1) = W0;
W_exp   = nan(Tmax,1);  W_exp(1)   = W0;
W_log   = nan(Tmax,1);  W_log(1)   = W0;
W_add   = nan(Tmax,1);  W_add(1)   = W0;

% Generate the four income paths
for t = 2:Tmax
    W_const(t) = W_const(t-1) * (1 + alpha);     % 1) Costant
    W_exp(t)   = W_exp(t-1)^(1 + beta);          % 2) Exponential

    if W_log(t-1) <= 0
        warning('W_log non positivo al tempo %d. Interrompo.', t-1);
        W_log = W_log(1:t-1); break;
    end
    W_log(t)   = W_log(t-1) + gamma * log(W_log(t-1)); % 3) Logarithmic
    W_add(t)   = W_add(t-1) + delta * W_add(t-1)^2;    % 4) additive
end

T = max([numel(W_const), numel(W_exp), numel(W_log), numel(W_add)]);


% Sectoral shares over time 
share_a_const = nan(T,1); share_m_const = nan(T,1); share_s_const = nan(T,1);
share_a_exp   = nan(T,1); share_m_exp   = nan(T,1); share_s_exp   = nan(T,1);
share_a_log   = nan(T,1); share_m_log   = nan(T,1); share_s_log   = nan(T,1);
share_a_add   = nan(T,1); share_m_add   = nan(T,1); share_s_add   = nan(T,1);

% fsolve options
options = optimoptions('fsolve','Display','off','FunctionTolerance',1e-10,'OptimalityTolerance',1e-10);

% Solve for two consumers and aggregate
solve_two_consumers = @(W) solve_and_aggregate(W, split, prices, params, options);

for t = 1:T
    if t <= numel(W_const), [share_a_const(t), share_m_const(t), share_s_const(t)] = solve_two_consumers(W_const(t)); end
    if t <= numel(W_exp),   [share_a_exp(t),   share_m_exp(t),   share_s_exp(t)]   = solve_two_consumers(W_exp(t));   end
    if t <= numel(W_log),   [share_a_log(t),   share_m_log(t),   share_s_log(t)]   = solve_two_consumers(W_log(t));   end
    if t <= numel(W_add),   [share_a_add(t),   share_m_add(t),   share_s_add(t)]   = solve_two_consumers(W_add(t));   end
end

%% PLOTS
%% 4.1 Plot of the income
figure; hold on; grid on;
plot(W_const,'-','LineWidth',1.5);
plot(W_exp,  '-','LineWidth',1.5);
plot(W_log,  '-','LineWidth',1.5);
plot(W_add,  '-','LineWidth',1.5);
xlabel('Period'); ylabel('Aggregate income W_t');
title('Income for four economies');
legend({'Constant','Exponential','Logarithmic','Additive'},'Location','NorthWest');


% Functions
function [share_a, share_m, share_s] = solve_and_aggregate(W, split, prices, params, options)
    % income share for a consumer
    y1 = W * split(1); 
    y2 = W * split(2);

    % income share for each sector
    x0_1 = [y1/(3*prices(1)), y1/(3*prices(2)), y1/(3*prices(3)), 1];
    x0_2 = [y2/(3*prices(1)), y2/(3*prices(2)), y2/(3*prices(3)), 1];

    f1 = @(x) solve_consumption_foc(x, y1, prices, params);
    f2 = @(x) solve_consumption_foc(x, y2, prices, params);

    s1 = fsolve(f1, x0_1, options);
    s2 = fsolve(f2, x0_2, options);

    % aggregate consumption
    c_a = s1(1) + s2(1);
    c_m = s1(2) + s2(2);
    c_s = s1(3) + s2(3);

    % nominal expenditure shares
    exp_a = prices(1)*c_a;
    exp_m = prices(2)*c_m;
    exp_s = prices(3)*c_s;

    share_a = 100 * exp_a / W;
    share_m = 100 * exp_m / W;
    share_s = 100 * exp_s / W;
end