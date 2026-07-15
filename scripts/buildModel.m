%% buildModel.m - Build the complete Simulink model
modelName = 'CrusherEM';

% Close if already open
if bdIsLoaded(modelName)
    close_system(modelName, 1);
end

% Create new model
new_system(modelName, 'Model');

% ========= Subsystem 1: Crusher Load =========
s1 = [modelName '/Crusher_Load'];
add_block('simulink/Ports and Subsystems/Subsystem', s1, ...
    'Position', [200 50 500 300]);
delete_block([s1 '/In1']);
delete_block([s1 '/Out1']);
add_block('simulink/Ports and Subsystems/In1', [s1 '/feed_rate'], ...
    'Position', [30 70 60 100]);
add_block('simulink/Ports and Subsystems/In1', [s1 '/omega_m'], ...
    'Position', [30 140 60 170]);
add_block('simulink/Ports and Subsystems/Out1', [s1 '/T_load'], ...
    'Position', [260 70 290 100]);
add_block('simulink/Ports and Subsystems/Out1', [s1 '/P_crush'], ...
    'Position', [260 140 290 170]);
add_block('simulink/Ports and Subsystems/Out1', [s1 '/omega_fw'], ...
    'Position', [260 210 290 240]);
% MATLAB Function
fcnBlk1 = [s1 '/CrusherFcn'];
add_block('simulink/User-Defined Functions/MATLAB Function', fcnBlk1, ...
    'Position', [130 70 210 240]);

% ========= Subsystem 2: Range Extender =========
s2 = [modelName '/RangeExt'];
add_block('simulink/Ports and Subsystems/Subsystem', s2, ...
    'Position', [200 370 500 620]);
delete_block([s2 '/In1']);
delete_block([s2 '/Out1']);
add_block('simulink/Ports and Subsystems/In1', [s2 '/P_req'], ...
    'Position', [30 70 60 100]);
add_block('simulink/Ports and Subsystems/In1', [s2 '/omega_e'], ...
    'Position', [30 140 60 170]);
add_block('simulink/Ports and Subsystems/Out1', [s2 '/fuel_rate'], ...
    'Position', [260 60 290 90]);
add_block('simulink/Ports and Subsystems/Out1', [s2 '/efficiency'], ...
    'Position', [260 130 290 160]);
add_block('simulink/Ports and Subsystems/Out1', [s2 '/T_opt'], ...
    'Position', [260 200 290 230]);
add_block('simulink/Ports and Subsystems/Out1', [s2 '/w_opt'], ...
    'Position', [260 270 290 300]);
fcnBlk2 = [s2 '/EngineFcn'];
add_block('simulink/User-Defined Functions/MATLAB Function', fcnBlk2, ...
    'Position', [130 60 210 280]);

% ========= Write MATLAB Function code programmatically =========
% Use the public API to set the function script
cCode = fileread('/Users/tannad/Crusher/models/crusherLoadModel.m');
% But MATLAB Function block expects a specific format, so let's set via
% the block's internal script
% We use set_param with 'MATLABFunction' parameter on the MATLAB Fcn block
% Actually, for MATLAB Function blocks we need to use the
% Simulink.MATLABFunctionBlock API

% Alternative: use Stateflow.Chart or just write a normal Fcn block
% Let's use Interpreted MATLAB Function instead for simplicity
% Remove the MATLAB Function block
delete_block(fcnBlk1);
delete_block(fcnBlk2);

% Use Interpreted MATLAB Fcn instead
add_block('simulink/User-Defined Functions/Interpreted MATLAB Function', ...
    [s1 '/CrusherFcn'], 'Position', [130 70 210 240]);
set_param([s1 '/CrusherFcn'], ...
    'MATLABFunction', 'crusherLoadModel', ...
    'OutputDimensions', '3');

add_block('simulink/User-Defined Functions/Interpreted MATLAB Function', ...
    [s2 '/EngineFcn'], 'Position', [130 60 210 280]);
set_param([s2 '/EngineFcn'], ...
    'MATLABFunction', 'engineEfficiencyModel', ...
    'OutputDimensions', '5');

% ========= Wiring inside subsystems =========
add_line(s1, 'feed_rate/1', 'CrusherFcn/1');
add_line(s1, 'omega_m/1', 'CrusherFcn/2');
add_line(s1, 'CrusherFcn/1', 'T_load/1');
add_line(s1, 'CrusherFcn/2', 'P_crush/1');
add_line(s1, 'CrusherFcn/3', 'omega_fw/1');

add_line(s2, 'P_req/1', 'EngineFcn/1');
add_line(s2, 'omega_e/1', 'EngineFcn/2');
add_line(s2, 'EngineFcn/1', 'fuel_rate/1');
add_line(s2, 'EngineFcn/2', 'efficiency/1');
add_line(s2, 'EngineFcn/3', 'T_opt/1');
add_line(s2, 'EngineFcn/4', 'w_opt/1');

% ========= Top level signals =========
add_block('simulink/Sources/Step', [modelName '/Feed_Rate'], ...
    'Position', [30 110 120 150], ...
    'Time', '10', 'Before', '50', 'After', '75');
add_block('simulink/Sources/Constant', [modelName '/Motor_Speed'], ...
    'Position', [30 190 120 230], ...
    'Value', '2000*pi/30');
add_block('simulink/Sources/Constant', [modelName '/Eng_Speed'], ...
    'Position', [30 450 120 490], ...
    'Value', '1500*pi/30');

% ========= Top level wiring =========
add_line(modelName, 'Feed_Rate/1', 'Crusher_Load/1');
add_line(modelName, 'Motor_Speed/1', 'Crusher_Load/2');
add_line(modelName, 'Eng_Speed/1', 'RangeExt/2');

% ========= Configuration =========
set_param(modelName, 'Solver', 'ode45', 'StopTime', '100');

% ========= Save =========
save_system(modelName, '/Users/tannad/Crusher/CrusherEM.slx');
disp('=== Model Build Complete ===');
disp(['Model saved: /Users/tannad/Crusher/CrusherEM.slx']);