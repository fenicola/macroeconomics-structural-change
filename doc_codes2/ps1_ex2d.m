%% EXERCISE 2d – Are you risk averse?
% Confronto tra:
%   Economy A  → reddito certo (50% del totale)
%   Economy B  → lotteria (35% o 65% del totale con p=0.5)

clear; clc; close all;

%% --------------------------------------------------
% PARAMETRI DEL MODELLO
% --------------------------------------------------
params.omega_a = 0.3;
params.omega_m = 0.4;
params.omega_s = 0.3;

params.epsilon = 0.50;   % <1 → preferenze concave → avversione al rischio

params.c_bar_a = -30;    % bene di necessità
params.c_bar_m = 0;      % neutro
params.c_bar_s = 70;     % bene di lusso

prices = [1.5, 1.0, 1.2];
aggregate_income = 300;

%% --------------------------------------------------
% FUNZIONE PER RISOLVERE I CONSUMI OTTIMALI (FOC)
% --------------------------------------------------
solve_consumption = @(income,prices,params) fsolve(@(x) foc_system(x,income,prices,params), ...
    [income/(3*prices(1)), income/(3*prices(2)), income/(3*prices(3)), 1], ...
    optimoptions('fsolve','Display','off'));

%% --------------------------------------------------
% ECONOMY A – REDDITO CERTO
% --------------------------------------------------
income_A = aggregate_income / 2;
solution_A = solve_consumption(income_A, prices, params);
utility_A  = calculate_utility(solution_A(1), solution_A(2), solution_A(3), params);

%% --------------------------------------------------
% ECONOMY B – LOTTERIA (POOR vs RICH)
% --------------------------------------------------
income_poor = 0.35 * aggregate_income;
income_rich = 0.65 * aggregate_income;

solution_poor = solve_consumption(income_poor, prices, params);
solution_rich = solve_consumption(income_rich, prices, params);

utility_poor = calculate_utility(solution_poor(1), solution_poor(2), solution_poor(3), params);
utility_rich = calculate_utility(solution_rich(1), solution_rich(2), solution_rich(3), params);

expected_utility_B = 0.5 * utility_poor + 0.5 * utility_rich;

%% --------------------------------------------------
% CONFRONTO TRA A (Certezza) E B (Lottery)
% --------------------------------------------------
fprintf('Utility Economy A (Certezza): %.10f\n', utility_A);
fprintf('Expected Utility Economy B (Lottery): %.10f\n\n', expected_utility_B);

if utility_A > expected_utility_B
    fprintf('Rational Choice: Economy A (Risk aversion)\n');
    chosen = 'Economy A (Risk Averse)';
else
    fprintf('Rational Choice: Economy B (Risk propensity)\n');
    chosen = 'Economy B (Risk Loving)';
end

%% --------------------------------------------------
% GRAFICO RIASSUNTIVO
% --------------------------------------------------
figure('Name','Scenario 2d: Risk Aversion');
values = [utility_A, expected_utility_B];
labels = {'U(E[Y])  (Certainty)', 'E[U(Y)]  (Lottery)'};

h = bar(values);
h.FaceColor = 'flat';
h.CData(1,:) = [0 0.447 0.741];   % blu
h.CData(2,:) = [0.850 0.325 0.098]; % rosso
set(gca,'XTickLabel',labels);
ylabel('Utility level');
title('Certainty vs Lottery');
subtitle(['Rational Choice: ' chosen]);
grid on;

%% --------------------------------------------------
% FUNZIONI LOCALI (risolto il problema, relativo al CW)
% --------------------------------------------------

% --- Sistema delle FOC: -> restituisce le 4 equazioni da annullare ---
function F = foc_system(x, income, prices, params)
    c_a = x(1); c_m = x(2); c_s = x(3); lambda = x(4);
    rho = (params.epsilon - 1) / params.epsilon;

    % Derivate marginali dU/dc_i
    MU_a = params.omega_a * (c_a + params.c_bar_a)^(rho - 1);
    MU_m = params.omega_m * (c_m + params.c_bar_m)^(rho - 1);
    MU_s = params.omega_s * (c_s + params.c_bar_s)^(rho - 1);

    % FOC: MU_i / price_i = lambda       (*uguale per tutti*)
    F(1) = MU_a / prices(1) - lambda;
    F(2) = MU_m / prices(2) - lambda;
    F(3) = MU_s / prices(3) - lambda;

    % Budget Constraint
    F(4) = prices(1)*c_a + prices(2)*c_m + prices(3)*c_s - income;
end

% --- Utility CES-Stone-Geary ---
function U = calculate_utility(c_a, c_m, c_s, params)
    rho = (params.epsilon - 1) / params.epsilon;
    term = params.omega_a * (c_a + params.c_bar_a)^rho + ...
           params.omega_m * (c_m + params.c_bar_m)^rho + ...
           params.omega_s * (c_s + params.c_bar_s)^rho;
    U = term^(1/rho);
end