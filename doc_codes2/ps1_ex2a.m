%% Structural Composition, two-consumer model

clear; clc; close all;

% ----------------------------------- %
% ----  Define Model Parameters  ---- %
% ----------------------------------- %

% Parameters for Consumer 1 (baseline case)
params1.omega_a = 0.33;
params1.omega_m = 0.34;
params1.omega_s = 0.33;

params1.epsilon = 0.60;

params1.c_bar_a = -8;    % Necessity
params1.c_bar_m = 0;
params1.c_bar_s =12;     % Luxury

% Common economic conditions
prices = [1.10, 1.0, 1.50];
aggregate_income = 300;

% =========================================================================
% --- Scenario (a): Baseline Economy (50/50 Income Split) ---
% =========================================================================
fprintf('=====================================================\n');
fprintf('     ANALYSIS: SCENARIO (A) - BASELINE ECONOMY\n');
fprintf('     Income Distribution: 50/50\n');
fprintf('     Preferences: Identical\n');
fprintf('=====================================================\n\n');


% Income per household
income_a = aggregate_income / 2;


% Solving for the representative consumer
x0_a = [income_a/(3*prices(1)), income_a/(3*prices(2)), income_a/(3*prices(3)), 1];
f_a = @(x) solve_consumption_foc(x, income_a, prices, params1);
options = optimoptions('fsolve', 'Display', 'off');
[solution_a, ~] = fsolve(f_a, x0_a, options);


% Computing aggregate shares (same as for a single consumer)
exp_a_a = prices(1) * solution_a(1); % consumption in each sector
exp_m_a = prices(2) * solution_a(2);
exp_s_a = prices(3) * solution_a(3);


share_a_a = (exp_a_a / income_a) * 100;
share_m_a = (exp_m_a / income_a) * 100;
share_s_a = (exp_s_a / income_a) * 100;


fprintf('Expenditure Shares (a): Agriculture = %.1f%%, Manufacturing = %.1f%%, Services = %.1f%%\n\n', ...
    share_a_a, share_m_a, share_s_a);


% ---------- PLOT (a): THREE pies (Consumer 1, Consumer 2, Aggregate) ----------
labels = {'Agriculture','Manufacturing','Services'};
exp_ind_a = [exp_a_a, exp_m_a, exp_s_a];      % nominal spending for one consumer
exp_agg_a = 2 * exp_ind_a;                    % aggregate (two identical consumers)


figA = figure('Name','Scenario (a) - Baseline: C1 vs C2 vs Aggregate');
tiledlayout(1,3,'Padding','compact','TileSpacing','compact');


% Consumer 1
nexttile;
pie(exp_ind_a);
title('Consumer 1');
legend(labels, 'Location','southoutside','Orientation','horizontal');


% Consumer 2 (identical to 1 in (a))
nexttile;
pie(exp_ind_a);
title('Consumer 2');


% Aggregate
nexttile;
pie(exp_agg_a);
title('Aggregate');

hold off 