function x_hat = mlse_qpsk_viterbi(y, h, S)
y = y(:);
h = h(:);
S = S(:).'; 
N = length(y);
M = 4;  
num_states = M; 

INF = 1e10;
path_metric = INF * ones(num_states, 1);
path_metric(1) = 0;  
decisions = zeros(num_states, N);

% trellis
for i = 1:N
    new_metric = INF * ones(num_states, 1);
    new_decision = zeros(num_states, 1);
    
    for next_state = 1:num_states
        s_curr = S(next_state);  
        
        for prev_state = 1:num_states
            if path_metric(prev_state) >= INF
                continue; 
            end
            
            s_prev = S(prev_state);
            
            if i == 1
                y_exp = h(1) * s_curr;
            else
                % Normal case: y_i = h(1)*s_i + h(2)*s_{i-1}
                y_exp = h(1) * s_curr + h(2) * s_prev;
            end
            
            branch_metric = abs(y(i) - y_exp)^2;
            metric = path_metric(prev_state) + branch_metric;
            
            if metric < new_metric(next_state)
                new_metric(next_state) = metric;
                new_decision(next_state) = prev_state;
            end
        end
    end

    path_metric = new_metric;
    decisions(:, i) = new_decision;
end

[~, final_state] = min(path_metric);
x_hat = zeros(N, 1);
state = final_state;
x_hat(N) = S(state);

for i = N:-1:2
    state = decisions(state, i);
    x_hat(i-1) = S(state);
end
end