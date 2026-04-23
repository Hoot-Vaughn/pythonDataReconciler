
clear;clc;
%% READ INPUT FROM EXCEL FILE
[num,str] = xlsread('PCLA2_HE1_6.xlsx',2);
% Code also needs a .m script specifing all of the units - see ~line 39

vars = str;
x_all = num(:,1);
is_measured = num(:,3);
isnt_measured = abs(is_measured - 1);

measured_indices = logical(is_measured);
unmeasured_indices = logical(isnt_measured);

variances = num(measured_indices,2);
FI = diag(variances);

x = x_all(measured_indices);
u = x_all(unmeasured_indices);

x_labels = vars(measured_indices);
u_labels = vars(unmeasured_indices);


%% ITERATE
for i = 1:5
    fprintf('__________________\n')
    fprintf('i = %d\n',i);
    if i > 1
        % Update variable measurements
        x_all(measured_indices) = x_new;
        x_all(unmeasured_indices) = u_new;
        
        u = u_new;
        x = x_new;
    end

    %% DEFINE PROCESS UNITS - CREATE A MATRICES
    define_unit_HE1_6; % make sure vars match those given in the excel file
    
    
    A1 = A(:,measured_indices);
    A2 = A(:,unmeasured_indices);
    
    %% BEGIN DATA RECONCILIATION

    [m,n] = size(A2);

    % [A1,A2,n,m,xm,FI]=eval(name);

    [Q,R]=qr(A2);
    r=rank(R);

    Q1=Q(:,1:r);
    R1=R(1:r,1:r);
    Q2=Q(:,r+1:m);
    R2=R(1:r,r+1:n);
    Gx=Q2'*A1
    RI=inv(R1)*R2
%     IR1=inv(R1);
%     RI=IR1*R2;
%     disp('  RI matrix   ');
%     RI
% 	pause
%
% 	for i=1:n
% 		u(i)=i;
% 	end
% %
% 	u=E'*u;
%     u
    % need variance estimates in FI
    x_new=x-((FI*Gx')*(inv(Gx*FI*Gx'))*(Gx*x-Q2'*b));

    u = -inv(R1)*Q1'*A1*x_new + inv(R1)*Q1'*b; % System is determinable, find unmeasured variables

    u_new = u;

    %%
    fprintf('x = \n');
    for j = 1:length(x) 
        fprintf('%s    %f\n',x_labels{j},x_new(j));
    end

    fprintf('\n\n\n')

    fprintf('u = \n');
    for j = 1:length(u)
        fprintf('%s    %f\n',u_labels{j},u(j));
    end

end

% Cp1 = HX_13.shell_Cp;
% Cp2 = HX_13.tube_Cp;

% Q1=-u_new(1)*315*Cp1*(x_new(3)-u_new(6))
% Q2=-u_new(2)*315*Cp1*(x_new(4)-u_new(7))
% UA1=Q1/(((x_new(3)+u_new(6))/2)-((x_new(8)+u_new(13))/2))
% UA2=Q2/(((x_new(4)+u_new(7))/2)-((x_new(9)+u_new(14))/2))

fprintf('__________________\n')