% Inputs
T1 = 283;
P1_kPa = 101;
PR = 12;
T3 = 1150;
eta_c = 0.86;
eta_t = 0.9;
eta_m = 1;
eta_comb = 0.97;
dP_comb = 0.06;
m_dot = 8;
LHV = 43e+6;

% Constants
gamma = 1.4;
cp = 1005;

% Convert
P1 = P1_kPa * 1000;

% Compressor
P2 = PR * P1
T2s = T1 * (P2/P1)^((gamma-1)/gamma);
T2 = T1 + (T2s-T1)* eta_c;

% Combustor
P3 = P2 * (1 - dP_comb);

% Turbine
P4 = P1
T4s = T3 * (P4/P3)^((gamma-1)/gamma)
T4 = T3 - eta_t * (T3-T4s);

% Work
W_c = cp * (T2-T1);
W_t = cp * (T3-T4);
W_net = W_t - W_c

W_shaft = W_net * m_dot * eta_m

q_in = cp * (T3-T2);
eta_th = W_net/q_in

fuel_flow = (m_dot * q_in) / (LHV * eta_comb)
SFC = (fuel_flow * 3600) / (W_shaft/1000)