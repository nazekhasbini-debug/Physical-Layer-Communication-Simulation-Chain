function dict = build_huffman(symbols, p)
    symbols = symbols(:).';
    p       = p(:).';

    if numel(symbols) == 1
        dict = containers.Map('KeyType','double','ValueType','char');
        dict(symbols(1)) = '0';
        return;
    end

    nodes = cell(1, numel(symbols));
    for i = 1:numel(symbols)
        nodes{i} = struct('sym', symbols(i), 'w', p(i), 'L', [], 'R', []);
    end

    while numel(nodes) > 1
        [~, ord] = sort(cellfun(@(n)n.w, nodes), 'ascend');
        nodes = nodes(ord);
        a = nodes{1}; b = nodes{2};
        parent = struct('sym', nan, 'w', a.w+b.w, 'L', a, 'R', b);
        nodes = [{parent}, nodes(3:end)];
    end
    root = nodes{1};

    dict = containers.Map('KeyType','double','ValueType','char');
    stack = {root, ''};
    while ~isempty(stack)
        code = stack{end}; stack(end) = [];
        node = stack{end}; stack(end) = [];
        if ~isnan(node.sym)  
            if isempty(code), code = '0'; end
            dict(node.sym) = code;
        else
            stack{end+1} = node.R; stack{end+1} = [code '1'];
            stack{end+1} = node.L; stack{end+1} = [code '0'];
        end
    end
end