function params = initParams()
% initParams 初始化所有模型参数
%   返回包含所有部件参数的结构体

%% 破碎机参数 (基于Sandvik QJ341)
params.crusher = struct();
params.crusher.J_flywheel = 2 * 850;        % 飞轮转动惯量 [kg.m^2]
params.crusher.B_friction = 0.5;             % 粘性摩擦系数 [Nm.s/rad]
params.crusher.T_friction_const = 200;       % 库仑摩擦扭矩 [Nm]
params.crusher.gear_ratio = 6.5;             % 减速比
params.crusher.K_crush = 1500;               % 破碎系数
params.crusher.omega_crush_nom = 300 * pi/30; % 标称破碎转速 [rad/s] (300rpm)

%% 发动机参数 (增程器)
params.engine = struct();
params.engine.P_eng_rated = 180e3;           % 额定功率 [W] (180kW)
params.engine.omega_eng_rated = 1500 * pi/30; % 额定转速 [rad/s] (1500rpm)
params.engine.T_eng_max = 1200;              % 最大扭矩 [Nm]
params.engine.eta_gen = 0.96;                % 发电机效率

%% 电机参数
params.motor = struct();
params.motor.P_motor_rated = 250e3;          % 额定功率 [W] (250kW)
params.motor.P_motor_peak = 380e3;           % 峰值功率 [W] (380kW)
params.motor.omega_motor_rated = 2000 * pi/30; % 额定转速 [rad/s] (2000rpm)
params.motor.T_motor_max = 2800;             % 峰值扭矩 [Nm]
params.motor.eta_motor = 0.95;               % 电机效率

%% 电池参数
params.battery = struct();
params.battery.Capacity = 60;                 % 容量 [kWh]
params.battery.V_nom = 700;                   % 标称电压 [V]
params.battery.SOC_init = 0.5;                % 初始SOC [0-1]
params.battery.SOC_min = 0.2;                 % 最低SOC
params.battery.SOC_max = 0.9;                 % 最高SOC
params.battery.R_int = 0.05;                  % 内阻 [ohm]
params.battery.eta_charge = 0.95;             % 充电效率
params.battery.eta_discharge = 0.95;          % 放电效率

%% 仿真控制参数
params.sim = struct();
params.sim.Ts = 0.01;                         % 采样时间 [s]
params.sim.T_total = 3600;                    % 总仿真时间 [s] (1小时)
params.sim.solver = 'ode45';                  % 求解器

end