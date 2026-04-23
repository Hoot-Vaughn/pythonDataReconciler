 function [A,b] = add_unit(A,b,unit,x,vars)
% Adds heat exchanger, splitter, or mixer mass and energy balances to the
% matrices being used for data reconciliation: A and b. Updated matricies
% are output.
%
%
% A is a matrix where rows are equations coming from mass and energy
%   balances and columns are the different variables in those equations being
%   reconciled.
% B holds the extra constant terms arising from the linearization of
%   nonlinear balance equations.
% UNIT is the struct that is read by ADD_UNIT to determine the equations to
%   add to A
% X holds the initial values of all the measurements to be reconciled
% VARS holds strings containing the variable names of all the measurements
%   to be reconciled

% Finished 9/25/2013.
% Add documentation and splitter energy balance 5/7/2014

% For squeaky cleaner code, you could add a function that adds a row to a
% column, but you shouldn't get carried away...
switch unit.type
    case 'splitter'
        fprintf('Adding a splitter...\n')
        
        %% MASS BALANCES
        massbal_eqn = zeros(1,(unit.num_in + unit.num_out));

        massbal_eqn(1,1:unit.num_in) = 1;
        massbal_eqn(1,(unit.num_in+1):end) = -1;
        % Get the column number for each value in the equation
        % You'll add a row of zeros (length=number of vars) , and set the 
        % corresponding element in that row to the variable's coeff in the 
        % massbal_eqn vector
        
        column_number = zeros(1,length(unit.flows));

        for i = 1:length(unit.flows)
            % To get the column number for each flow variable's coeff...
            for j = 1:length(vars)
                % ...iterate through vars vector to get index
                if strcmp(vars{j}, unit.flows{i})
                    column_number(i) = j;
                end
            end
        end
        
        % Read the column_numbers, make the elements in the new row match
        % the equation for the splitter
        
        new_row = zeros(1,length(vars));
        for ii = 1:length(unit.flows)
            new_row(column_number(ii)) = massbal_eqn(ii);
        end
        
        %% Add new row to the A matrix
        A = [A;new_row];
        b = [b;0];
        
        %% ENERGY BALANCES
        
      
        % **************************************************************%
        %% Energy balance equations - FROM MIXER CASE
        % After this, the only difference between the splitter and mixer is
        % that the out T's are the same in the splitter.
        
        % this time, we'll find the column numbers one stream at a time and
        % put thim in this vector:
        column_number = [];
        
        % b will also be totaled gradually:
        new_b_row = 0; % using linearization: f10*T10+f20*T20 - f30*T30
        
        EB_vars = cell(1,2*(unit.num_in+unit.num_out));
        for flow = (1:(unit.num_in+unit.num_out))
            % Putting flows and temperatures into the equation
            % Order is flow1, temp1, flow2, temp2, etc - flows are odd 
            % entries, temps are even:
            
            EB_vars{2*flow-1} = unit.flows{flow}; % add the flow measurment
            EB_vars{2*flow} = unit.temps{flow}; % add the temp measurment
        end
        
        % NOW: assign the corresponding coeffcients. Will need measurements
        EB_eqn = zeros(1,2*(unit.num_in+unit.num_out));
        
        for in_flow = 2*(1:unit.num_in)
            % Get the variables their coefficients:
            
            % Take out the variables about to get a coefficient:
            terms = [EB_vars(in_flow-1) EB_vars(in_flow)];
            
            % VAR_NUMBER holds the indices of the variables about to get
            % coefficients:
            var_number = zeros(1,2); % EB has flow and temp - will take it 2 vars @ a time
            for l = 1:length(terms)
                % To get the column number for each flow variable's coeff...
                for j = 1:length(vars)
                    % ...iterate through vars vector to get index
                    if strcmp(vars{j}, terms{l})
                        var_number(l) = j; % j is the index in VARS vector
                    end
                end
            end
            column_number = [column_number, var_number];
            
            
            EB_eqn(in_flow-1) = x(var_number(2));
            EB_eqn(in_flow) = x(var_number(1));
            % 2 then 1 because the terms are something like:
            %   T1_0*f1 + f1_0*T1 ... 
            new_b_row = new_b_row + x(var_number(1))*x(var_number(2));
        end
        
        % NOW: in flows have coefficients.
        % NEXT: give out flows coefficients:
        
        for out_flow = 2*(1:unit.num_out)
            % for 1 outflow, in MATLAB: 1:1 = 1
            
            % Get the variables their coefficients:
            
            % Take out the variables about to get a coefficient:
            % Now that we're in outflow, we're using terms after the in
            % flows.
            terms = [EB_vars(2*unit.num_in+out_flow-1) EB_vars(2*unit.num_in+out_flow)];
            
            % VAR_NUMBER holds the indices of the variables about to get
            % coefficients:
            var_number = zeros(1,2); % EB has flow and temp - will take it 2 vars @ a time
            for l = 1:length(terms)
                % To get the column number for each flow variable's coeff...
                for j = 1:length(vars)
                    % ...iterate through vars vector to get index
                    if strcmp(vars{j}, terms{l})
                        var_number(l) = j; % j is the index in VARS vector
                    end
                end
            end
            column_number = [column_number, var_number];
            
            % out flows are subtracted:
            EB_eqn(2*unit.num_in+out_flow-1) = -x(var_number(2));
            EB_eqn(2*unit.num_in+out_flow) = -x(var_number(1));
            % 2 then 1 because the terms are something like:
            %   T1_0*f1 + f1_0*T1 ... 
            new_b_row = new_b_row - x(var_number(1))*x(var_number(2));
        end
        %% ADD NEW ROWS
        
        new_row = zeros(1,length(vars));
        for var_index = 1:length(EB_eqn)
            new_row(column_number(var_index)) = EB_eqn(var_index);
        end
        
        A = [A;new_row];
        b = [b;new_b_row];
        
        
%% <><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>
%% <><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>        
%% <><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>        
    case 'mixer'
        fprintf('Adding a mixer...\n')
        
        %% MASS BALANCES
        massbal_eqn = zeros(1,(unit.num_in + unit.num_out));

        massbal_eqn(1,1:unit.num_in) = 1;
        massbal_eqn(1,(unit.num_in+1):end) = -1;
        % Get the column number for each value in the equation
        % You'll add a row of zeros, and set the corresponding element in that
        % row to the variable's coeff in the massbal_eqn vector
        column_number = zeros(1,length(unit.flows));

        for i = 1:length(unit.flows)
            for j = 1:length(vars)
                if strcmp(vars{j}, unit.flows{i})
                    column_number(i) = j;
                end
            end
        end
        
        % Read the column_numbers, make the elements in the new row match
        % the equation for the splitter
        
        new_row = zeros(1,length(vars));
        for ii = 1:length(unit.flows)
            new_row(column_number(ii)) = massbal_eqn(ii);
        end
        
        A = [A;new_row];
        b = [b;0];
        
        
        % **************************************************************%
        %% Energy balance equations
        
        % this time, we'll find the column numbers one stream at a time and
        % put thim in this vector:
        column_number = [];
        
        % b will also be totaled gradually:
        new_b_row = 0; % using linearization: f10*T10+f20*T20 - f30*T30
        
        EB_vars = cell(1,2*(unit.num_in+unit.num_out));
        for flow = (1:(unit.num_in+unit.num_out))
            % Putting flows and temperatures into the equation
            % Order is flow1, temp1, flow2, temp2, etc - flows are odd 
            % entries, temps are even:
            
            EB_vars{2*flow-1} = unit.flows{flow}; % add the flow measurment
            EB_vars{2*flow} = unit.temps{flow}; % add the temp measurment
        end
        
        % NOW: assign the corresponding coeffcients. Will need measurements
        EB_eqn = zeros(1,2*(unit.num_in+unit.num_out));
        
        for in_flow = 2*(1:unit.num_in)
            % Get the variables their coefficients:
            
            % Take out the variables about to get a coefficient:
            terms = [EB_vars(in_flow-1) EB_vars(in_flow)];
            
            % VAR_NUMBER holds the indices of the variables about to get
            % coefficients:
            var_number = zeros(1,2); % EB has flow and temp - will take it 2 vars @ a time
            for l = 1:length(terms)
                % To get the column number for each flow variable's coeff...
                for j = 1:length(vars)
                    % ...iterate through vars vector to get index
                    if strcmp(vars{j}, terms{l})
                        var_number(l) = j; % j is the index in VARS vector
                    end
                end
            end
            column_number = [column_number, var_number];
            
            
            EB_eqn(in_flow-1) = x(var_number(2));
            EB_eqn(in_flow) = x(var_number(1));
            % 2 then 1 because the terms are something like:
            %   T1_0*f1 + f1_0*T1 ... 
            new_b_row = new_b_row + x(var_number(1))*x(var_number(2));
        end
        
        % NOW: in flows have coefficients.
        % NEXT: give out flows coefficients:
        
        for out_flow = 2*(1:unit.num_out)
            % for 1 outflow, in MATLAB: 1:1 = 1
            
            % Get the variables their coefficients:
            
            % Take out the variables about to get a coefficient:
            % Now that we're in outflow, we're using terms after the in
            % flows.
            terms = [EB_vars(2*unit.num_in+out_flow-1) EB_vars(2*unit.num_in+out_flow)];
            
            % VAR_NUMBER holds the indices of the variables about to get
            % coefficients:
            var_number = zeros(1,2); % EB has flow and temp - will take it 2 vars @ a time
            for l = 1:length(terms)
                % To get the column number for each flow variable's coeff...
                for j = 1:length(vars)
                    % ...iterate through vars vector to get index
                    if strcmp(vars{j}, terms{l})
                        var_number(l) = j; % j is the index in VARS vector
                    end
                end
            end
            column_number = [column_number, var_number];
            
            % out flows are subtracted:
            EB_eqn(2*unit.num_in+out_flow-1) = -x(var_number(2));
            EB_eqn(2*unit.num_in+out_flow) = -x(var_number(1));
            % 2 then 1 because the terms are something like:
            %   T1_0*f1 + f1_0*T1 ... 
            new_b_row = new_b_row - x(var_number(1))*x(var_number(2));
        end
        %% ADD NEW ROWS
        
        new_row = zeros(1,length(vars));
        for var_index = 1:length(EB_eqn)
            new_row(column_number(var_index)) = EB_eqn(var_index);
        end
        
        A = [A;new_row];
        b = [b;new_b_row];
        


%% <><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>
%% <><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>        
%% <><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><><>    
    case 'HX'
        
        fprintf('Adding a HX...\n');
        
        %% MASS BALANCES
        % Assuming that in = out, and only one stream on each side
        massbal_eqn = [1 -1];
        massbal_shell_vars = unit.shell_flows;
        massbal_tube_vars = unit.tube_flows;
        
        column_number = zeros(1,2);
        for i = 1:length(massbal_shell_vars)
            % To get the column number for each flow variable's coeff...
            for j = 1:length(vars)
                % ...iterate through vars vector to get index
                if strcmp(vars{j},massbal_shell_vars{i})
                    column_number(i) = j;
                end
            end
        end
        
        % Read the column_numbers, make the elements in the new row match
        % the equation for the mass balance
        new_row = zeros(1,length(vars));
        for ii = 1:length(massbal_shell_vars)
            new_row(column_number(ii)) = massbal_eqn(ii);
        end
        
        %% Add new row to the A matrix
        A = [A;new_row];
        b = [b;0];
        
        % REPEAT FOR THE TUBE SIDE:
        column_number = zeros(1,2);
        for i = 1:length(massbal_tube_vars)
            % To get the column number for each flow variable's coeff...
            for j = 1:length(vars)
                % ...iterate through vars vector to get index
                if strcmp(vars{j}, massbal_tube_vars{i})
                    column_number(i) = j;
                end
            end
        end
        
        % Read the column_numbers, make the elements in the new row match
        % the equation for the mass balance
        new_row = zeros(1,length(vars));
        for ii = 1:length(massbal_tube_vars)
            new_row(column_number(ii)) = massbal_eqn(ii);
        end
        
        %% Add new row to the A matrix
        A = [A;new_row];
        b = [b;0];
        
        
        
        % **************************************************************%
        %% Energy balance equations - HE
        
        % this time, we'll find the column numbers one stream at a time and
        % put thim in this vector:
        column_number = [];
        
        % b will also be totaled gradually:
        new_b_row = 0; % using linearization: f10*T10+f20*T20 - f30*T30
        
        flows = {unit.shell_flows{1} unit.tube_flows{1} unit.shell_flows{2}  unit.tube_flows{2}};
        temps = {unit.shell_temps{1} unit.tube_temps{1} unit.shell_temps{2}  unit.tube_temps{2}};
        
        EB_vars = cell(1,8);
        for flow = (1:4) % Assuming four streams entering and leaving HE
            % Putting flows and temperatures into the equation
            % Order is flow1, temp1, flow2, temp2, etc - flows odd, temps
            % even:
            
            EB_vars{2*flow-1} = flows{flow}; % add the flow measurment
            EB_vars{2*flow} = temps{flow}; % add the temp measurment
        end
        
        % NOW: assign the corresponding coeffcients. Will need measurements
        EB_eqn = zeros(1,8);
        
        for in_flow = 2*(1:2)
            % Get the variables their coefficients:
            
            % Take out the variables about to get a coefficient:
            terms = [EB_vars(in_flow-1) EB_vars(in_flow)];
            
            % VAR_NUMBER holds the indices of the variables about to get
            % coefficients:
            var_number = zeros(1,2); % EB has flow and temp - will take it 2 vars @ a time
            for l = 1:length(terms)
                % To get the column number for each flow variable's coeff...
                for j = 1:length(vars)
                    % ...iterate through vars vector to get index
                    if strcmp(vars{j}, terms{l})
                        var_number(l) = j; % j is the index in VARS vector
                    end
                end
            end
            column_number = [column_number, var_number];
            
            if in_flow == 2*1 % will be shell side
                Cp = unit.shell_Cp;
            elseif in_flow == 2*2 
                Cp = unit.tube_Cp;
            else
                error('Error in assigning C values')
            end
            
            EB_eqn(in_flow-1) = Cp*x(var_number(2));
            EB_eqn(in_flow) = Cp*x(var_number(1));
            
            
            % 2 then 1 because the terms are something like:
            %   T1_0*f1 + f1_0*T1 ... 
            new_b_row = new_b_row + Cp*x(var_number(1))*x(var_number(2));
        end
        
        % NOW: in flows have coefficients.
        % NEXT: give out flows coefficients:
        
        for out_flow = 2*(1:2)
            % Get the variables their coefficients:
            
            % Take out the variables about to get a coefficient:
            % Now that we're in outflow, we're using terms after the in
            % flows.
            % <Code taken from mixer EB, hence the 2*2 for 2*two_in_flows>
            terms = [EB_vars(2*2+out_flow-1) EB_vars(2*2+out_flow)];
            
            % VAR_NUMBER holds the indices of the variables about to get
            % coefficients:
            var_number = zeros(1,2); % EB has flow and temp - will take it 2 vars @ a time
            for l = 1:length(terms)
                % To get the column number for each flow variable's coeff...
                for j = 1:length(vars)
                    % ...iterate through vars vector to get index
                    if strcmp(vars{j}, terms{l})
                        var_number(l) = j; % j is the index in VARS vector
                    end
                end
            end
            column_number = [column_number, var_number];
            
            
            if in_flow == 2*1 % will be shell side
                Cp = unit.shell_Cp;
            elseif in_flow == 2*2 
                Cp = unit.tube_Cp;
            else
                error('Error in assigning C values')
            end
            
            % out flows are subtracted:
            % <Code taken from mixer EB, hence the 2*2 for 2*two_in_flows>
            EB_eqn(2*2+out_flow-1) = -Cp*x(var_number(2));
            EB_eqn(2*2+out_flow) = -Cp*x(var_number(1));
            % 2 then 1 because the terms are something like:
            %   T1_0*f1 + f1_0*T1 ... 
            new_b_row = new_b_row - Cp*x(var_number(1))*x(var_number(2));
        end
        %% ADD NEW ROWS
        
        new_row = zeros(1,length(vars));
        for var_index = 1:length(EB_eqn)
            new_row(column_number(var_index)) = EB_eqn(var_index);
        end
        
        A = [A;new_row];
        b = [b;new_b_row];
        
        
end