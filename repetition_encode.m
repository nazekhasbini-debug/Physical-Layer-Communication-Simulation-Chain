function c = repetition_encode(b, rate)
    n = round(1/rate);
    b = b(:)';
    c = repmat(b, n, 1);
    c = c(:)';
end