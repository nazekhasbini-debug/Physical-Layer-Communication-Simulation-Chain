function [bitstream, avgLen] = huffman_encode(x, dict)
    n = numel(x);
    bitsCell  = cell(n,1);
    totalBits = 0;
    for i = 1:n
        code = dict(x(i));        
        bitsCell{i} = code;
        totalBits   = totalBits + length(code);
    end
    bitstream = [bitsCell{:}];
    avgLen    = totalBits / n;
end
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
