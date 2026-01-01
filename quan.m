function xq = quan(x, thr, lvl)
    x  = x(:).';
    thr = thr(:).';
    lvl = lvl(:).';
  
    for i = 1:length(x)
        numGreater = sum(x(i) > thr);
        idx(i) = numGreater + 1;
        xq(i) = lvl(idx(i));
    end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
