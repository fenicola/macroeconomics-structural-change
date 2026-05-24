clear;
clc;
close all;

T=100;    % The time horizon is 100 periods
w_0=100;  % Initial income for all economies

params.omega_a = 0.25;
params.omega_m = 0.30;
params.omega_s = 0.45;
params.epsilon = 0.75;
params.c_bar_a = -10;
params.c_bar_m = 10;
params.c_bar_s = 50;

% --- Productivity Growth Parameters (Offer) ---
% These parameters ensure that relative prices change: P_s rises, P_m/P_a falls.
g_a = 0.01;     % Agricolture Productivity
g_m = 0.015;     % Manifacture Productivity (più alta)
g_s = 0.03;    % Services Productivity (più bassa)

% Array for the prices
prices_t = zeros(T + 1, 3);
prices_t(1, :) = [1, 1, 1]; % initial prices (P_0)
P_base = [1, 1, 1];        % Reference prices (t=0) for the Real calculation

%Parameters
alpha=0.004;   
beta=0.007;   
gamma=5.00;   
delta=0.000106;   

% Array Income
w_constant = zeros(1, T + 1);
w_exp = zeros(1, T + 1);
w_log = zeros(1, T + 1);
w_add = zeros(1, T + 1);
w_constant(1) = w_0;
w_exp(1) = w_0;
w_log(1) = w_0;
w_add(1) = w_0;

% Array Nominal Sahres 
share_a_const = zeros(1, T + 1); share_m_const = zeros(1, T + 1); share_s_const = zeros(1, T + 1);
share_a_exp = zeros(1, T + 1); share_m_exp = zeros(1, T + 1); share_s_exp = zeros(1, T + 1);
share_a_log = zeros(1, T + 1); share_m_log = zeros(1, T + 1); share_s_log = zeros(1, T + 1);
share_a_add = zeros(1, T + 1); share_m_add = zeros(1, T + 1); share_s_add = zeros(1, T + 1);

% Array Real Shares
share_real_a_const = zeros(1, T + 1); share_real_m_const = zeros(1, T + 1); share_real_s_const = zeros(1, T + 1);
share_real_a_exp = zeros(1, T + 1); share_real_m_exp = zeros(1, T + 1); share_real_s_exp = zeros(1, T + 1);
share_real_a_log = zeros(1, T + 1); share_real_m_log = zeros(1, T + 1); share_real_s_log = zeros(1, T + 1);
share_real_a_add = zeros(1, T + 1); share_real_m_add = zeros(1, T + 1); share_real_s_add = zeros(1, T + 1);


%% 2. Generation of income paths and price evolution
for t = 1:T
    % Update income paths 
    w_constant(t+1) = w_constant(t) * (1 + alpha);
    w_exp(t+1) = w_exp(t)^(1 + beta);
    w_log(t+1) = w_log(t) + gamma * log(w_log(t));
    w_add(t+1) = w_add(t) + delta * w_add(t)^2;

  
    % Prices inversely proportional to productivity
    prices_t(t+1, 1) = prices_t(t, 1) / (1 + g_a);
    prices_t(t+1, 2) = prices_t(t, 2) / (1 + g_m);
    prices_t(t+1, 3) = prices_t(t, 3) / (1 + g_s);
end


%% 3. Simulation of consumption and share calculation
for t = 1:T+1
    % Current prices for the period t
    prices = prices_t(t, :); 
    
    % --- Support function for calculating quotas (Nominal and Real) ---
    % Nominal: (P_current * c) / W_current
    % Reale: (P_base * c) / SUM(P_base * c) -> Value of quantity at basic prices
    calculate_shares_func = @(solution, income, prices, P_base) ...
        struct('nom', (prices .* solution(1:3)) / income, ...
               'real', (P_base .* solution(1:3)) / sum(P_base .* solution(1:3)));
    
    % Options and starting point for fsolve
    options = optimoptions('fsolve', 'Display', 'off');
    
    
    %% Economy 1: Constant growth
    income = w_constant(t); 
    % FOC uses current (dynamic) prices to find optimal consumption
    f = @(x) solve_consumption_foc(x, income, prices, params);
    x0 = [income/(3*prices(1)), income/(3*prices(2)), income/(3*prices(3)), 1];
    solution = fsolve(f, x0, options);
    shares = calculate_shares_func(solution, income, prices, P_base);
    
    % Nominal Share (Nominal = [P_current * c] / W)
    share_a_const(t) = shares.nom(1);
    share_m_const(t) = shares.nom(2);
    share_s_const(t) = shares.nom(3);
    
    % Real Share (Real = [P_base * c] / W_real)
    share_real_a_const(t) = shares.real(1);
    share_real_m_const(t) = shares.real(2);
    share_real_s_const(t) = shares.real(3);
    
    
    %% Economy 2: Exponential growth
    income = w_exp(t);
    f = @(x) solve_consumption_foc(x, income, prices, params);
    x0 = [income/(3*prices(1)), income/(3*prices(2)), income/(3*prices(3)), 1];
    solution = fsolve(f, x0, options);
    shares = calculate_shares_func(solution, income, prices, P_base);
    % Quota Nominale
    share_a_exp(t) = shares.nom(1);
    share_m_exp(t) = shares.nom(2);
    share_s_exp(t) = shares.nom(3);
    % Quota Reale
    share_real_a_exp(t) = shares.real(1);
    share_real_m_exp(t) = shares.real(2);
    share_real_s_exp(t) = shares.real(3);
    
    
    %% Economy 3: Logarithmic growth
    income = w_log(t); 
    f = @(x) solve_consumption_foc(x, income, prices, params);
    x0 = [income/(3*prices(1)), income/(3*prices(2)), income/(3*prices(3)), 1];
    solution = fsolve(f, x0, options);
    shares = calculate_shares_func(solution, income, prices, P_base);
    % Quota Nominale
    share_a_log(t) = shares.nom(1);
    share_m_log(t) = shares.nom(2);
    share_s_log(t) = shares.nom(3);
    % Quota Reale
    share_real_a_log(t) = shares.real(1);
    share_real_m_log(t) = shares.real(2);
    share_real_s_log(t) = shares.real(3);
    
    
    %% Economy 4: Additive growth
    income = w_add(t); 
    f = @(x) solve_consumption_foc(x, income, prices, params);
    x0 = [income/(3*prices(1)), income/(3*prices(2)), income/(3*prices(3)), 1];
    solution = fsolve(f, x0, options);
    shares = calculate_shares_func(solution, income, prices, P_base);
    % Nominal Share
    share_a_add(t) = shares.nom(1);
    share_m_add(t) = shares.nom(2);
    share_s_add(t) = shares.nom(3);
    % Real Share
    share_real_a_add(t) = shares.real(1);
    share_real_m_add(t) = shares.real(2);
    share_real_s_add(t) = shares.real(3);
end


%% 4.  (Nominal vs Real)

% --- Figure 1: Constant growth ---
figure;
subplot(2,1,1);
plot(0:T, share_a_const, 'b-', 0:T, share_m_const, 'r', 0:T, share_s_const, 'g:', 'LineWidth', 2);
title('Nominal Spending Share - Steady Growth (Divergence: P_s up)');
xlabel('Period');
ylabel('Nominal Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;
subplot(2,1,2);
plot(0:T, share_real_a_const, 'b--', 0:T, share_real_m_const, 'r--', 0:T, share_real_s_const, 'g-.', 'LineWidth', 2);
title('Actual Spending Share - Steady Growth (Real consumption: P_base)');
xlabel('Period');
ylabel('Real Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;

% --- Figura 2: Exponential growth ---
figure;
subplot(2,1,1);
plot(0:T, share_a_exp, 'b-', 0:T, share_m_exp, 'r', 0:T, share_s_exp, 'g:', 'LineWidth', 2);
title('Nominal Spending Share - Exponential Growth');
xlabel('Period');
ylabel('Nominal Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;
subplot(2,1,2);
plot(0:T, share_real_a_exp, 'b--', 0:T, share_real_m_exp, 'r--', 0:T, share_real_s_exp, 'g-.', 'LineWidth', 2);
title('Actual Expense Share - Exponential Growth');
xlabel('Period');
ylabel('Real Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;

% --- Figure 3: Logarithmic Growth ---
figure;
subplot(2,1,1);
plot(0:T, share_a_log, 'b-', 0:T, share_m_log, 'r', 0:T, share_s_log, 'g:', 'LineWidth', 2);
title('Nominal Spending Share - Logarithmic Growth');
xlabel('Period');
ylabel('Nominal Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;
subplot(2,1,2);
plot(0:T, share_real_a_log, 'b--', 0:T, share_real_m_log, 'r--', 0:T, share_real_s_log, 'g-.', 'LineWidth', 2);
title('Actual Expense Share - Logarithmic Growth');
xlabel('Period');
ylabel('Real Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;

% --- Figura 4: Additive Growth ---
figure;
subplot(2,1,1);
plot(0:T, share_a_add, 'b-', 0:T, share_m_add, 'r', 0:T, share_s_add, 'g:', 'LineWidth', 2);
title('Share of Nominal Expenditure - Additive Growth');
xlabel('Period');
ylabel('Nominal Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;
subplot(2,1,2);
plot(0:T, share_real_a_add, 'b--', 0:T, share_real_m_add, 'r--', 0:T, share_real_s_add, 'g-.', 'LineWidth', 2);
title('Share of Real Expenditure - Additive Growth');
xlabel('Period');
ylabel('Real Share');
legend('Agricolture', 'Manifacture', 'Services');
grid on;