function ber = calculate_ber(b_tx, b_rx)
    b_tx = b_tx(:)';
    b_rx = b_rx(:)';
    
    min_len = min(length(b_tx), length(b_rx));
    errors = sum(b_tx(1:min_len) ~= b_rx(1:min_len));
    ber = errors / min_len;
end