%% SHELL SIDE SPLITTERS AND MIXERS
unit20.type = 'splitter';
unit20.num_in = 1;
unit20.num_out = 3;
unit20.flows = {'f3','f4','f5','f6'};
unit20.temps = {'T3','T4','T5','T6'};

unit21.type = 'mixer';
unit21.num_in = 3;
unit21.num_out = 1;
unit21.flows = {'f7','f8','f9','f10'};
unit21.temps = {'T7','T8','T9','T10'};

unit22.type = 'mixer';
unit22.num_in = 2;
unit22.num_out = 1;
unit22.flows = {'f10','f15','f16'};
unit22.temps = {'T10','T15','T16'};

%% TUBE SIDE SPLITTERS AND MIXERS



%% HEAT EXCHANGERS: 1-6
HX1.type = 'HX';
% In the PLCA problems, all HE's are 1 to 1
% {in, out}
HX1.shell_flows = {'f1','f2'};
HX1.shell_temps = {'T1','T2'};
HX1.shell_Cp = 0.5;
% {in, out}
HX1.tube_flows = {'f203','f204'};
HX1.tube_temps = {'T203','T204'};
HX1.tube_Cp = 0.5;

HX2.type = 'HX';
% In the PLCA problems, all HE's are 1 to 1
% {in, out}
HX2.shell_flows = {'f2','f3'};
HX2.shell_temps = {'T2','T3'};
HX2.shell_Cp = 0.5;
% {in, out}
HX2.tube_flows = {'f201','f202'};
HX2.tube_temps = {'T201','T202'};
HX2.tube_Cp = 0.5;

HX3.type = 'HX';
% In the PLCA problems, all HE's are 1 to 1
% {in, out}
HX3.shell_flows = {'f4','f7'};
HX3.shell_temps = {'T4','T7'};
HX3.shell_Cp = 0.5;
% {in, out}
HX3.tube_flows = {'f207','f208'};
HX3.tube_temps = {'T207','T208'};
HX3.tube_Cp = 0.5;

HX4.type = 'HX';
% In the PLCA problems, all HE's are 1 to 1
% {in, out}
HX4.shell_flows = {'f5','f8'};
HX4.shell_temps = {'T5','T8'};
HX4.shell_Cp = 0.5;
% {in, out}
HX4.tube_flows = {'f206','f207'};
HX4.tube_temps = {'T206','T207'};
HX4.tube_Cp = 0.5;


HX5.type = 'HX';
% In the PLCA problems, all HE's are 1 to 1
% {in, out}
HX5.shell_flows = {'f6','f9'};
HX5.shell_temps = {'T6','T9'};
HX5.shell_Cp = 0.5;
% {in, out}
HX5.tube_flows = {'f205','f206'};
HX5.tube_temps = {'T205','T206'};
HX5.tube_Cp = 0.5;



A = []; b = [];
%% SHELL SIDE SPLITTERS AND MIXERS
[A,b] = add_unit1(A,b,unit20,x_all,vars);
[A,b] = add_unit1(A,b,unit21,x_all,vars);
[A,b] = add_unit1(A,b,unit22,x_all,vars);

%% TUBE SIDE SPLITTERS AND MIXERS


%% HEAT EXCHANGERS
[A,b] = add_unit1(A,b,HX1,x_all,vars);
[A,b] = add_unit1(A,b,HX2,x_all,vars);
[A,b] = add_unit1(A,b,HX3,x_all,vars);
[A,b] = add_unit1(A,b,HX4,x_all,vars);
[A,b] = add_unit1(A,b,HX5,x_all,vars);

