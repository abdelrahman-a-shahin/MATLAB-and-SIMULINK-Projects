clc; clear; close all;

%% UAV Parameters
mass = 1; % kg
Iyy = 0.08; % kg.m^2 (Pitch moment of inertia)
S = 0.5203; % m^2 (Wing area from previous calculations)
c_bar = (0.8 + 0.06) / 2; % Mean aerodynamic chord (MAC)
rho = 1.225; % kg/m^3 (Air density at sea level)

g = 9.81; % Gravity (m/s^2)

% Trim Conditions (from given CFD data)
V = [5, 10, 15, 20, 25]; % Velocity (m/s)
CL = [0.1105, 0.1161, 0.1436, 0.1671, 0.1576];
CD = [0.00615, 0.00314, 0.00599, 0.00604, 0.00527];
Cm_alpha = -0.5; % Estimated pitch moment coefficient derivative (stable aircraft)
Cm_q = -5.0; % Estimated pitch damping derivative
Cm_alpha_dot = -2.5; % Estimated added mass effect

% Aerodynamic center location (assuming close to quarter chord MAC)
Xac = 0.25 * c_bar; % m

% CG location (given in the data)
Xcg = 0.00; % m (assumed at leading edge for now)

% Static Margin Calculation
static_margin = (Xac - Xcg) / c_bar;

fprintf('Static Margin: %.3f (should be positive for stability)\n', static_margin);

%% Stability Derivatives Calculation
results = [];
stable_count = 0;
for i = 1:length(V)
    q = 0.5 * rho * V(i)^2; % Dynamic pressure
    Cm_0 = -static_margin * CL(i); % Approximated trim pitching moment coefficient
    
    % Dimensional stability derivatives
    M_alpha = Cm_alpha * q * S * c_bar;
    M_q = Cm_q * q * S * c_bar^2 / (2 * V(i));
    M_alpha_dot = Cm_alpha_dot * q * S * c_bar^2 / (2 * V(i));
    
    % Stability Matrix (Longitudinal Motion - Short Period Approximation)
    A = [0, 1;
        M_alpha/Iyy, M_q/Iyy];
    
    % Eigenvalues for stability assessment
    eig_vals = eig(A);
    
    fprintf('\nVelocity: %.1f m/s\n', V(i));
    fprintf('Eigenvalues: %.3f + %.3fi, %.3f + %.3fi\n', real(eig_vals(1)), imag(eig_vals(1)), real(eig_vals(2)), imag(eig_vals(2)));
    
    is_stable = all(real(eig_vals) < 0);
    if is_stable
        stability_status = 'Stable';
        stable_count = stable_count + 1;
    else
        stability_status = 'Unstable';
    end
    
    results = [results; V(i), real(eig_vals(1)), imag(eig_vals(1)), real(eig_vals(2)), imag(eig_vals(2)), is_stable];
end

% Stability percentage calculation
stability_percentage = (stable_count / length(V)) * 100;
fprintf('\nOverall Stability Percentage: %.2f%%\n', stability_percentage);

%% Plot Results
figure;
plot(V, results(:,2), 'bo-', 'DisplayName', 'Real Part of Eigenvalue 1'); hold on;
plot(V, results(:,4), 'ro-', 'DisplayName', 'Real Part of Eigenvalue 2');
plot(V, zeros(size(V)), 'k--', 'HandleVisibility', 'off');
legend;
xlabel('Velocity (m/s)'); ylabel('Eigenvalue Real Part');
title('Longitudinal Stability Analysis'); grid on;

%% Document Results as Table
table_results = array2table(results, 'VariableNames', {'Velocity', 'Eig1_Real', 'Eig1_Imag', 'Eig2_Real', 'Eig2_Imag', 'Stable'});
disp(table_results);

fprintf('\nFinal Stability Percentage: %.2f%%\n', stability_percentage);
