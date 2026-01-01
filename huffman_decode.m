function xhat = huffman_decode(bitstream, dict)
    keys = dict.keys;
    rev  = containers.Map('KeyType','char','ValueType','double');
    for i = 1:numel(keys)
        k = keys{i};
        rev(dict(k)) = k;         
    end

    xhat = [];
    temp = '';
    for i = 1:length(bitstream)
        temp = [temp bitstream(i)];
        if isKey(rev, temp)
            xhat(end+1,1) = rev(temp);  
            temp = '';
        end
    end
end
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
