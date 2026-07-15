% Wire the Simulink model
modelName = 'CrusherEnergyManagement';
s1 = [modelName '/Crusher_Load_Model'];
add_line(s1, 'feed_rate/1', 'Crusher_Fcn/1', 'autorouting', 'on');
add_line(s1, 'omega_motor/1', 'Crusher_Fcn/2', 'autorouting', 'on');
add_line(s1, 'Crusher_Fcn/1', 'T_load/1', 'autorouting', 'on');
add_line(s1, 'Crusher_Fcn/2', 'P_crush/1', 'autorouting', 'on');
add_line(s1, 'Crusher_Fcn/3', 'omega_fw/1', 'autorouting', 'on');
s2 = [modelName '/Range_Extender_Model'];
add_line(s2, 'P_req/1', 'Engine_Fcn/1', 'autorouting', 'on');
add_line(s2, 'omega_eng/1', 'Engine_Fcn/2', 'autorouting', 'on');
add_line(s2, 'Engine_Fcn/1', 'fuel_rate/1', 'autorouting', 'on');
add_line(s2, 'Engine_Fcn/2', 'efficiency/1', 'autorouting', 'on');
add_line(s2, 'Engine_Fcn/3', 'T_opt/1', 'autorouting', 'on');
add_line(s2, 'Engine_Fcn/4', 'w_opt/1', 'autorouting', 'on');
% Top level
add_line(modelName, 'Feed_Rate/1', 'Crusher_Load_Model/1', 'autorouting', 'on');
add_line(modelName, 'Motor_Speed/1', 'Crusher_Load_Model/2', 'autorouting', 'on');
add_line(modelName, 'Eng_Speed/1', 'Range_Extender_Model/2', 'autorouting', 'on');
disp('All wirings completed');
