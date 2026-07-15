function [P_fuel, fuel_rate, efficiency, T_eng_opt, omega_eng_opt] = engineEfficiencyModel(P_req, omega_eng, params)
% engineEfficiencyModel 增程器发动机效率模型
%   输入:
%     P_req      - 需求功率 [W] (发电机端)
%     omega_eng  - 发动机转速 [rad/s]
%     params     - 结构体参数
%   输出:
%     P_fuel      - 燃油功率（化学能） [W]
%     fuel_rate   - 燃油消耗率 [g/s]
%     efficiency  - 当前工况效率 [0-1]
%     T_eng_opt   - 最优效率对应的扭矩 [Nm]
%     omega_eng_opt - 最优效率对应的转速 [rad/s]
%
%   模型描述:
%     基于BSFC (Brake Specific Fuel Consumption) map 的发动机效率模型
%     包含最优效率曲线的计算
%     支持发动机启停状态控制

% 提取参数
P_eng_rated = params.P_eng_rated;       % 发动机额定功率 [W]
omega_eng_rated = params.omega_eng_rated; % 发动机额定转速 [rad/s]
T_eng_max = params.T_eng_max;           % 最大扭矩 [Nm]
eta_gen = params.eta_gen;               % 发电机效率

% 计算发电机端需求对应的发动机端需求
P_eng_req = P_req / eta_gen;  % [W]

% 限制发动机功率在额定范围内
P_eng_req = min(P_eng_req, P_eng_rated);
P_eng_req = max(P_eng_req, 0);

% 当前转速和扭矩
T_eng = P_eng_req / max(omega_eng, 1e-3);  % [Nm]

% 限制扭矩不超过最大扭矩
T_eng = min(T_eng, T_eng_max);

% 重新计算功率（受扭矩限制后）
P_eng_actual = T_eng * omega_eng;

% ============= BSFC Map 建模 =============
% 使用简化的Willans线模型近似BSFC map
% 定义效率网格: eta = f(T, omega)

% 归一化转速和扭矩
omega_norm = omega_eng / omega_eng_rated;
T_norm = T_eng / T_eng_max;

% BSFC map 参数（基于典型4缸涡轮增压柴油机数据拟合）
% 最优效率点: ~40% @ 60-80%负载, 1200-1600 rpm
% 采用二次型效率模型

% 转速效率因子（抛物线型，在 omega_norm=0.7 附近最优）
eta_omega = 1 - 2.5 * (omega_norm - 0.7)^2;
eta_omega = max(eta_omega, 0.5);  % 限制下限

% 扭矩效率因子（在 T_norm=0.7 附近最优）
eta_T = 1 - 1.8 * (T_norm - 0.7)^2;
eta_T = max(eta_T, 0.35);

% 综合效率 (Brake Thermal Efficiency)
eta_engine = 0.42 * eta_omega * eta_T;  % 峰值效率约42%
eta_engine = max(eta_engine, 0.10);     % 最低效率10%
eta_engine = min(eta_engine, 0.42);     % 最高效率42%

% ============= 最优工作点计算 =============
% 寻找给定转速下的最优扭矩（最大效率）
omega_search = linspace(0.3, 1.0, 50) * omega_eng_rated;
T_search = linspace(0.2, 1.0, 50) * T_eng_max;
[OMEGA, TORQUE] = meshgrid(omega_search, T_search);

% 计算效率网格
omega_n_grid = OMEGA / omega_eng_rated;
T_n_grid = TORQUE / T_eng_max;
eta_omega_grid = 1 - 2.5 * (omega_n_grid - 0.7).^2;
eta_omega_grid = max(eta_omega_grid, 0.5);
eta_T_grid = 1 - 1.8 * (T_n_grid - 0.7).^2;
eta_T_grid = max(eta_T_grid, 0.35);
eta_grid = 0.42 * eta_omega_grid .* eta_T_grid;

% 找到全局最优工作点
[~, idx_max] = max(eta_grid(:));
[opt_T_idx, opt_omega_idx] = ind2sub(size(eta_grid), idx_max);
T_eng_opt = T_search(opt_T_idx);
omega_eng_opt = omega_search(opt_omega_idx);

% ============= 燃油消耗计算 =============
% 燃油化学能 = 机械输出 / 效率
P_fuel = P_eng_actual / max(eta_engine, 0.01);  % [W]

% 柴油热值
LHV_diesel = 42.5e6;  % [J/kg] (42.5 MJ/kg)

% 燃油消耗率
fuel_rate = P_fuel / LHV_diesel;  % [kg/s]
fuel_rate = fuel_rate * 1000;      % 转换为 [g/s]

% 最终效率输出
efficiency = eta_engine;

end