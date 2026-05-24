clear all; clc; close all;
w1 = 450;
w2 = 800;
rL = 0.07;
rB = 0.15;
alpha = 0.38;
endowement_C1 = w1;
endowement_C2 = w2;

% 1. Determination of the Optimal Regimen
c1_L = alpha * ( w1 + w2/ (1+rL) ); 

if c1_L <= w1
    r_star = rL;
    disp ('L'' optimum is in the Savings regime. r* = rL is used' );
elseif c1_L > w1
   
    c1_B = alpha * (w1+w2/(1+rB));
    % I check if the borrowing optimum is in the borrowing quadrant (c1_B >= w1)
    if c1_B >= w1 
        r_star = rB;
        disp('L''optimum is in the Debt regime (borrowing). r* = rB is used');
    else
        r_star = NaN;
        disp ('L'' optimum is in the Autarky point.');
    end
end

% 2. Calculation of Optimal Consumption and Utility
if ~isnan(r_star)
    c1_star = alpha * (w1 + w2 / (1 + r_star));
    c2_star = (1 - alpha) * (1 + r_star) * (w1 + w2 / (1 + r_star));
else
    c1_star = w1;
    c2_star = w2;
end

U_star = c1_star^alpha * c2_star^(1-alpha);

% 3. Preparation of the Budget Constraint (BC) for the Plot

C1_max = w1 + w2 / (1 + rB); 
C2_max = w2 + ( 1 +rL )*w1; 

C1_range_B = linspace(w1, C1_max, 100); 
C2_range_B = w2 - (1 + rB ) * (C1_range_B - w1 );
C1_range_L = linspace(0,w1,100);
C2_range_L = w2 + (1 + rL) * (w1 - C1_range_L); 
C1_BC = [C1_range_L, C1_range_B(2:end)];
C2_BC = [C2_range_L, C2_range_B(2:end)];

% 4. Optimal Indifference Curve (IC)
IC_C1_range = linspace(min(C1_BC), max(C1_BC), 200);
IC_C2_range = (U_star ./ IC_C1_range.^alpha).^(1/(1-alpha));

% 5. Chart Plot - Using handle for Legend
figure;
hold on;
grid on;

h1 = plot(C1_BC, C2_BC, 'Color', [0.17, 0.63, 0.17], 'LineWidth', 2);
h2 = plot(endowement_C1, endowement_C2, 'o', 'MarkerFaceColor', 'b', 'MarkerSize', 8); % Endowement
h3 = plot(c1_star, c2_star, 'p', 'MarkerFaceColor', 'r', 'MarkerSize', 10, 'LineWidth', 1.5); % used 'p' for clarity)
h4 = plot(IC_C1_range, IC_C2_range, 'r--', 'LineWidth', 1.5); % Indifference Curve

text(endowement_C1 + 5, endowement_C2, ' (w1, w2)', 'FontSize', 10);
text(c1_star + 5, c2_star, ' (c*1, c*2)', 'FontSize', 10, 'Color', 'r');

title('Intertemporal Choice with Imperfect Credit Markets');
xlabel('Consumption in Period 1 (c_1)');
ylabel('Consumption in Period 2 (c_2)');
xlim([0, C1_max * 1.05]);
ylim([0, C2_max * 1.05]);

legend([h1, h2, h3, h4], ...
     {'Budget Constraint', 'Endowement (w1, w2)', 'Optimum (c*1, c*2)', 'Optimal Indifference Curve'}, ...
       'Location', 'SouthWest');

hold off;