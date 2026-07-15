% Full build script
modelName = 'CrusherEM';
if bdIsLoaded(modelName), close_system(modelName,1); end
new_system(modelName);
% S1: Crusher Load
s1=[modelName '/Crusher'];
add_block('simulink/Ports and Subsystems/Subsystem',s1);
delete_block([s1 '/In1']);delete_block([s1 '/Out1']);
add_block('simulink/Ports and Subsystems/In1',[s1 '/fr'],'Position',[20 60 50 90]);
add_block('simulink/Ports and Subsystems/In1',[s1 '/om'],'Position',[20 120 50 150]);
add_block('simulink/Ports and Subsystems/Out1',[s1 '/TL'],'Position',[250 60 280 90]);
add_block('simulink/Ports and Subsystems/Out1',[s1 '/PC'],'Position',[250 120 280 150]);
add_block('simulink/Ports and Subsystems/Out1',[s1 '/OF'],'Position',[250 180 280 210]);
add_block('simulink/User-Defined Functions/MATLAB Function',[s1 '/F1'],'Position',[100 60 190 210]);
c1='function [t,p,o]=F1(f,m)
t=0;p=0;o=0;gr=6.5;Kc=1500;wcn=31.42;Bf=0.5;Tfc=200;wc=m/gr;Tcb=Kc*(f/100)^1.3*wcn^2;persistent st;if isempty(st),st=0;end;st=st+0.01;tc=rem(st,2*pi/max(wc,1e-3));ip=max(0.5,0.7+0.3*sin(pi*tc/(2*pi/max(wc,1e-3))));Tc=Tcb*ip;Tf=Bf*m+Tfc;t=(Tc+Tf)/gr;p=Tc*wc;o=wc;end';
set_param([s1 '/F1'],'MATLABFunction',c1);
add_line(s1,'fr/1','F1/1');
add_line(s1,'om/1','F1/2');
add_line(s1,'F1/1','TL/1');
add_line(s1,'F1/2','PC/1');
add_line(s1,'F1/3','OF/1');
% S2: Range Extender
s2=[modelName '/RE'];
add_block('simulink/Ports and Subsystems/Subsystem',s2);
delete_block([s2 '/In1']);delete_block([s2 '/Out1']);
add_block('simulink/Ports and Subsystems/In1',[s2 '/pr'],'Position',[20 60 50 90]);
add_block('simulink/Ports and Subsystems/In1',[s2 '/oe'],'Position',[20 130 50 160]);
add_block('simulink/Ports and Subsystems/Out1',[s2 '/fr2'],'Position',[250 50 280 80]);
add_block('simulink/Ports and Subsystems/Out1',[s2 '/eff'],'Position',[250 120 280 150]);
add_block('simulink/Ports and Subsystems/Out1',[s2 '/to'],'Position',[250 190 280 220]);
add_block('simulink/Ports and Subsystems/Out1',[s2 '/wo'],'Position',[250 260 280 290]);
add_block('simulink/User-Defined Functions/MATLAB Function',[s2 '/F2'],'Position',[100 50 190 290]);
c2='function [fr2,eff,to,wo]=F2(pr,oe)
fr2=0;eff=0;to=0;wo=0;Pr=180e3;wr=157.08;Tm=1200;eg=0.96;Pe=min(max(pr/eg,0),Pr);Te=min(Pe/max(oe,1e-3),Tm);Pa=Te*oe;wn=oe/wr;Tn=Te/Tm;ew=max(0.5,1-2.5*(wn-0.7)^2);eT=max(0.35,1-1.8*(Tn-0.7)^2);eta=min(max(0.42*ew*eT,0.10),0.42);Pf=Pa/max(eta,0.01);LHV=42.5e6;fr2=(Pf/LHV)*1000;eff=eta;to=0.7*Tm;wo=0.7*wr;end';
set_param([s2 '/F2'],'MATLABFunction',c2);
add_line(s2,'pr/1','F2/1');
add_line(s2,'oe/1','F2/2');
add_line(s2,'F2/1','fr2/1');
add_line(s2,'F2/2','eff/1');
add_line(s2,'F2/3','to/1');
add_line(s2,'F2/4','wo/1');
% Top level
add_block('simulink/Sources/Step',[modelName '/FeedRate'],'Time','10','Before','50','After','75');
add_block('simulink/Sources/Constant',[modelName '/MotSpd'],'Value','2000*pi/30');
add_block('simulink/Sources/Constant',[modelName '/EngSpd'],'Value','1500*pi/30');
add_line(modelName,'FeedRate/1','Crusher/1');
add_line(modelName,'MotSpd/1','Crusher/2');
add_line(modelName,'EngSpd/1','RE/2');
set_param(modelName,'Solver','ode45','StopTime','100');
save_system(modelName,'/Users/tannad/Crusher/CrusherEM.slx');
blocks=find_system(modelName);for i=1:length(blocks),fprintf('%s
',blocks{i});end
disp('DONE');
