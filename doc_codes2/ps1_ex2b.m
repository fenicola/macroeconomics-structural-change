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

% Common economic conditions
prices = [1.10, 1.0, 1.50];
aggregate_income = 300;

income_poor_b = aggregate_income * 0.20;
income_rich_b = aggregate_income * 0.80;

% =================================================================
% --- Scenario (b): The Role of Inequality (20/80 Income Split) ---
% =================================================================
fprintf('=====================================================\n');
fprintf('     ANALYSIS: SCENARIO (B) - ROLE OF INEQUALITY\n');
fprintf('     Income Distribution: 20/80\n');
fprintf('     Preferences: Identical\n');
fprintf('=====================================================\n\n');


% Solving for the poor consumer
f_poor_b = @(x) solve_consumption_foc(x, income_poor_b, prices, params1);

x0_poor_b = [income_poor_b/(3*prices(1)), income_poor_b/(3*prices(2)), income_poor_b/(3*prices(3)), 1];

options = optimoptions('fsolve', 'Display', 'off');

[solution_poor_b, ~] = fsolve(f_poor_b, x0_poor_b, options);

% Solving for the rich consumer
f_rich_b = @(x) solve_consumption_foc(x, income_rich_b, prices, params1);

x0_rich_b = [income_rich_b/(3*prices(1)), income_rich_b/(3*prices(2)), income_rich_b/(3*prices(3)), 1];

[solution_rich_b, ~] = fsolve(f_rich_b, x0_rich_b, options);


% Computing aggregate consumption
agg_ca_b = solution_poor_b(1) + solution_rich_b(1);
agg_cm_b = solution_poor_b(2) + solution_rich_b(2);
agg_cs_b = solution_poor_b(3) + solution_rich_b(3);

% Computing aggregate expenditure shares
share_a_b = (prices(1) * agg_ca_b / aggregate_income) * 100;
share_m_b = (prices(2) * agg_cm_b / aggregate_income) * 100;
share_s_b = (prices(3) * agg_cs_b / aggregate_income) * 100;
fprintf('Expenditure Shares (b): Agriculture = %.1f%%, Manufacturing = %.1f%%, Services = %.1f%%\n\n', ...
    share_a_b, share_m_b, share_s_b);

% ---------- PLOT (b): THREE pies (poor, rich, aggregate) ----------
labels = {'Agriculture','Manufacturing','Services'};
exp_poor_b = prices .* [solution_poor_b(1), solution_poor_b(2), solution_poor_b(3)];
exp_rich_b = prices .* [solution_rich_b(1), solution_rich_b(2), solution_rich_b(3)];
exp_agg_b  = prices .* [agg_ca_b, agg_cm_b, agg_cs_b];

figB = figure('Name','Scenario (b) - Inequality: Poor vs Rich vs Aggregate');
tiledlayout(1,3,'Padding','compact','TileSpacing','compact');

% Poor consumer 
nexttile;
pie(exp_poor_b);
title('Poor consumer');
legend(labels,'Location','southoutside','Orientation','horizontal');

% Rich consumer
nexttile;
pie(exp_rich_b);
title('Rich consumer');

% Aggregate
nexttile;
pie(exp_agg_b);
title('Aggregate');