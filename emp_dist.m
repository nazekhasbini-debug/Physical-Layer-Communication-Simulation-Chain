function [symbols, p] = emp_dist(x)
    x = x(:);
    symbols = []; 
    counts = [];  
    
    for i = 1:length(x)
        value = x(i);
        pos = find(symbols == value, 1);
        
        if isempty(pos)
            symbols(end+1) = value;
            counts(end+1) = 1;
        else
            counts(pos) = counts(pos) + 1;
        end
    end
  
    total = sum(counts);
    p = counts / total;
end
