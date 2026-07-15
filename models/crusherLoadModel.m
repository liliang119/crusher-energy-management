function [T_load, P_crush, omega_flywheel] = crusherLoadModel(feed_rate, omega_motor, params)
% crusherLoadModel 破碎机机械负载动力学模型
%   输入:
%     feed_rate    - 给料速度 [0-100%]
%     omega_motor  - 电机转速 [rad/s]
%     params       - 结构体参数
%   输出:
%     T_load       - 负载扭矩 [Nm]
%     P_crush      - 破碎功率 [W]
%     omega_flywheel - 飞轮转速 [rad/s]
%
%   模型描述:
%     模拟鄂式破碎机的机械负载特性，包含:
%     1. 飞轮惯性能量存储/释放
%     2. 周期性破碎冲击负载 (1-2Hz)
%     3. 给料速度与破碎力的非线性关系
%     4. 空载摩擦损耗

% 参数提取
J_flywheel = params.J_flywheel;       % 飞轮转动惯量 [kg.m^2]
B_friction = params.B_friction;       % 粘性摩擦系数 [Nm.s/rad]
T_friction_const = params.T_friction_const; % 库仑摩擦扭矩 [Nm]
gear_ratio = params.gear_ratio;       % 减速比
K_crush = params.K_crush;             % 破碎系数
omega_crush_nom = params.omega_crush_nom; % 标称破碎转速 [rad/s]

% 减速后的破碎机转速
omega_crush = omega_motor / gear_ratio;  % [rad/s]

% 1. 为计算破碎力，先计算给料速度对应的基础破碎扭矩
%    给料速度与破碎扭矩呈非线性关系（物料越多，破碎力越大）
T_crush_base = K_crush * (feed_rate / 100)^1.3 * omega_crush_nom^2;

% 2. 周期性冲击负载（鄂式破碎机特征：动颚周期性摆动）
%    冲击频率约1-2Hz，取决于转速和偏心轴设计
T_period = 2 * pi / omega_crush;  % 破碎周期 [s]
t_current = rem(params.sim_time, T_period);

% 冲击函数：在破碎行程中负载增加，回程时降低
impact_profile = 0.7 + 0.3 * sin(pi * t_current / T_period);
impact_profile = max(0.5, impact_profile);  % 限制最小负载不低于50%

% 3. 总破碎扭矩
T_crush = T_crush_base * impact_profile;

% 4. 飞轮动力学微分方程:
%    J * d(omega)/dt = T_motor * gear_ratio - T_crush - T_friction
%    此处计算稳态或准稳态负载扭矩（假设d(omega)/dt ≈ 0）
T_friction = B_friction * omega_motor + T_friction_const;

% 5. 折算到电机侧的等效负载扭矩
T_load = (T_crush + T_friction) / gear_ratio;

% 6. 破碎功率
P_crush = T_crush * omega_crush;  % [W]

% 7. 飞轮转速（理想情况等于破碎机转速）
omega_flywheel = omega_crush;

end