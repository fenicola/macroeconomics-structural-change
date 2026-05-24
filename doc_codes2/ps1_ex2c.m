%% Main Script to Compare All Three Scenarios
clear; clc; close all;


% ----------------------------------- %
% ----  Define Model Parameters  ---- %
% ----------------------------------- %

% Parameters for Consumer 1 (baseline case)
params1.omega_a = 0.33;
params1.omega_m = 0.34;
params1.omega_s = 0.33;
params1.epsilon = 0.60;
params1.c_bar_a = -8;
params1.c_bar_m = 0;
params1.c_bar_s = 12;

% Parameters for Consumer 2 (with different preferences)
params2.omega_a = 0.20; 
params2.omega_m = 0.35;
params2.omega_s = 0.45; 
params2.epsilon = 0.60;
params2.c_bar_a = -12;  
params2.c_bar_m = 0;
params2.c_bar_s = 18; 


% Common economic conditions
prices = [1.10, 1.0, 1.50];
aggregate_income = 300;

% ================================================================================
% --- Scenario (c): The Role of Preferences (50/50 with Different Preferences) ---
% ================================================================================
fprintf('=====================================================\n');
fprintf('     ANALYSIS: SCENARIO (C) - ROLE OF PREFERENCES\n');
fprintf('     Income Distribution: 50/50\n');
fprintf('     Preferences: Different\n');
fprintf('=====================================================\n\n');
income_c = aggregate_income / 2; % Equal income for both

% Solving for Consumer 1 (Baseline Preferences)
f_c1 = @(x) solve_consumption_foc(x, income_c, prices, params1);
x0_c1 = [income_c/(3*prices(1)), income_c/(3*prices(2)), income_c/(3*prices(3)), 1];
options = optimoptions('fsolve', 'Display', 'off');
[solution_c1, ~] = fsolve(f_c1, x0_c1, options);

% Solving for Consumer 2 (Different Preferences)
f_c2 = @(x) solve_consumption_foc(x, income_c, prices, params2);
x0_c2 = [income_c/(3*prices(1)), income_c/(3*prices(2)), income_c/(3*prices(3)), 1];
[solution_c2, ~] = fsolve(f_c2, x0_c2, options);

% Computing aggregate consumption
agg_ca_c = solution_c1(1) + solution_c2(1);
agg_cm_c = solution_c1(2) + solution_c2(2);
agg_cs_c = solution_c1(3) + solution_c2(3);

% Computing aggregate expenditure shares
share_a_c = (prices(1) * agg_ca_c / aggregate_income) * 100;
share_m_c = (prices(2) * agg_cm_c / aggregate_income) * 100;
share_s_c = (prices(3) * agg_cs_c / aggregate_income) * 100;
fprintf('Expenditure Shares (c): Agriculture = %.1f%%, Manufacturing = %.1f%%, Services = %.1f%%\n\n', ...
    share_a_c, share_m_c, share_s_c);

% ---------- PLOT (c): THREE pies (consumer 1, consumer 2, aggregate) ----------
labels = {'Agriculture','Manufacturing','Services'};
exp_c1 = prices .* [solution_c1(1), solution_c1(2), solution_c1(3)];
exp_c2 = prices .* [solution_c2(1), solution_c2(2), solution_c2(3)];
exp_agg_c = prices .* [agg_ca_c, agg_cm_c, agg_cs_c];

figC = figure('Name','Scenario (c) - Preferences: C1 vs C2 vs Aggregate');
tiledlayout(1,3,'Padding','compact','TileSpacing','compact');

nexttile;
pie(exp_c1);
title('Consumer 1');
legend(labels, 'Location','southoutside','Orientation','horizontal');

nexttile;
pie(exp_c2);
title('Consumer 2');

nexttile;
pie(exp_agg_c);
title('Aggregate');
