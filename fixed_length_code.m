function [bitstream, L] = fixed_length_code(x, symbols)
    numSymbols = length(symbols);
    L = ceil(log2(numSymbols));
    codebook = cell(1, numSymbols);

    for i = 1:numSymbols
        codebook{i} = dec2bin(i-1, L);
    end

    bitstream = [];  
    for k = 1:length(x)
        current_symbol = x(k);
        code = ''; 
        for i = 1:numSymbols
            if current_symbol == symbols(i)
                code = codebook{i};
                break;
            end
        end

        bits = str2num(code(:))';    
        bitstream = [bitstream bits];
    end
end
