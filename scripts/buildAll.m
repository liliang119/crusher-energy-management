% Build complete Simulink model
modelName = 'CrusherEnergyManagement';
if bdIsLoaded(modelName); close_system(modelName, 1); end
new_system(modelName, 'Model');
% ---- Subsystem 1: Crusher Load ----
s1 = [modelName '/Crusher_Load_Model'];
add_block('simulink/Ports & Subsystems/Subsystem', s1);
delete_block([s1 '/In1']); delete_block([s1 '/Out1']);
add_block('simulink/Ports & Subsystems/In1', [s1 '/feed_rate'], 'Position', [30 60 60 90]);
add_block('simulink/Ports & Subsystems/In1', [s1 '/omega_m'], 'Position', [30 120 60 150]);
add_block('simulink/Ports & Subsystems/Out1', [s1 '/T_load'], 'Position', [250 60 280 90]);
add_block('simulink/Ports & Subsystems/Out1', [s1 '/P_crush'], 'Position', [250 120 280 150]);
add_block('simulink/Ports & Subsystems/Out1', [s1 '/omega_fw'], 'Position', [250 180 280 210]);
add_block('simulink/User-Defined Functions/MATLAB Function', [s1 '/CFcn'], 'Position', [120 60 200 200]);
cCode = 'function [TL, PC, OF] = CFcn(FR, OM)';
cCode = [cCode newline 'gr=6.5;Kc=1500;wcn=31.42;Bf=0.5;Tfc=200;'];
cCode = [cCode newline 'wc=OM/gr;Tcb=Kc*(FR/100)^1.3*wcn^2;'];
cCode = [cCode newline 'Tp=2*pi/max(wc,1e-3);persistent st;if isempty(st),st=0;end'];
cCode = [cCode newline 'st=st+0.01;tc=rem(st,Tp);ip=max(0.5,0.7+0.3*sin(pi*tc/Tp));'];
cCode = [cCode newline 'Tc=Tcb*ip;Tf=Bf*OM+Tfc;TL=(Tc+Tf)/gr;PC=Tc*wc;OF=wc;end'];
set_param([s1 '/CFcn'], 'MATLABFunction', cCode);
add_line(s1, 'feed_rate/1', 'CFcn/1');
add_line(s1, 'omega_m/1', 'CFcn/2');
add_line(s1, 'CFcn/1', 'T_load/1');
add_line(s1, 'CFcn/2', 'P_crush/1');
add_line(s1, 'CFcn/3', 'omega_fw/1');
% ---- Subsystem 2: Range Extender ----
s2 = [modelName '/Range_Extender_Model'];
add_block('simulink/Ports & Subsystems/Subsystem', s2);
delete_block([s2 '/In1']); delete_block([s2 '/Out1']);
add_block('simulink/Ports & Subsystems/In1', [s2 '/P_req'], 'Position', [30 60 60 90]);
add_block('simulink/Ports & Subsystems/In1', [s2 '/omega_e'], 'Position', [30 120 60 150]);
add_block('simulink/Ports & Subsystems/Out1', [s2 '/fuel_rate'], 'Position', [250 50 280 80]);
add_block('simulink/Ports & Subsystems/Out1', [s2 '/efficiency'], 'Position', [250 110 280 140]);
add_block('simulink/Ports & Subsystems/Out1', [s2 '/T_opt'], 'Position', [250 170 280 200]);
add_block('simulink/Ports & Subsystems/Out1', [s2 '/w_opt'], 'Position', [250 230 280 260]);
add_block('simulink/User-Defined Functions/MATLAB Function', [s2 '/EFcn'], 'Position', [120 50 200 250]);
eCode = 'function [FR, EFF, TO, WO] = EFcn(PR, OE)';
eCode = [eCode newline 'Pr=180e3;wr=157.08;Tm=1200;eg=0.96;'];
eCode = [eCode newline 'Pe=min(max(PR/eg,0),Pr);Te=min(Pe/max(OE,1e-3),Tm);'];
eCode = [eCode newline 'Pa=Te*OE;wn=OE/wr;Tn=Te/Tm;'];
eCode = [eCode newline 'ew=max(0.5,1-2.5*(wn-0.7)^2);eT=max(0.35,1-1.8*(Tn-0.7)^2);'];
eCode = [eCode newline 'eta=min(max(0.42*ew*eT,0.10),0.42);'];
eCode = [eCode newline 'Pf=Pa/max(eta,0.01);LHV=42.5e6;FR=(Pf/LHV)*1000;EFF=eta;TO=0.7*Tm;WO=0.7*wr;end'];
set_param([s2 '/EFcn'], 'MATLABFunction', eCode);
add_line(s2, 'P_req/1', 'EFcn/1');
add_line(s2, 'omega_e/1', 'EFcn/2');
add_line(s2, 'EFcn/1', 'fuel_rate/1');
add_line(s2, 'EFcn/2', 'efficiency/1');
add_line(s2, 'EFcn/3', 'T_opt/1');
add_line(s2, 'EFcn/4', 'w_opt/1');
% ---- Top level signals ----
add_block('simulink/Sources/Step', [modelName '/Feed_Rate'], 'Time', '10', 'Before', '50', 'After', '75');
add_block('simulink/Sources/Constant', [modelName '/Motor_Speed'], 'Value', '2000*pi/30');
add_block('simulink/Sources/Constant', [modelName '/Eng_Speed'], 'Value', '1500*pi/30');
add_line(modelName, 'Feed_Rate/1', 'Crusher_Load_Model/1');
add_line(modelName, 'Motor_Speed/1', 'Crusher_Load_Model/2');
add_line(modelName, 'Eng_Speed/1', 'Range_Extender_Model/2');
% ---- Config ----
set_param(modelName, 'Solver', 'ode45', 'StopTime', '100');
save_system(modelName, '/Users/tannad/Crusher/CrusherEnergyManagement.slx');
disp('=== Model Build Complete ===');
