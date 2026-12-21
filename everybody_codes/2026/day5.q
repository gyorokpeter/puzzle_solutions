.d5.nb:(-1 -1;-1 0;-1 1;0 1;1 1;1 0;1 -1;0 -1);
.d5.tree:-2 -2+/:{raze til[count x],/:'where each x}(01110b;11111b;11111b;11111b;01110b);
.d5.adj:{[b]
    pos:raze til[count b],/:'where each b;
    nxt:distinct[raze pos+/:\:.d5.nb]except pos;
    nxt:nxt where nxt[;0]within 1,count[b]-2;
    nxt:nxt where nxt[;1]within 1,count[first b]-2;
    nxt};
.d5.land:{[thr;b;c]
    nxt:.d5.adj c;
    nxt2:nxt+/:\:.d5.nb;
    newl:nxt where thr<=sum each(b ./:/:nxt2)or c ./:/:nxt2;
    ./[c;newl;:;1b]};
d5p1:{a:"B"$/:/:x;
    w:count first a;h:count a;
    b:0b,/:(enlist[w#0b],a,enlist w#0b),\:0b;
    c:b<>b;
    c[1+h div 2;1+w div 2]:1b;
    d:.d5.land[5;b]/[c];
    sum sum d};
d5p2:{a:"B"$/:/:x;
    w:count first a;h:count a;
    b:0b,/:(enlist[w#0b],a,enlist w#0b),\:0b;
    c:b<>b;
    c[1+h div 2;1+w div 2]:1b;
    d:.d5.land[5;b]/[c];
    e:.d5.land[1;not d;not d]and d;
    sum sum .d5.land[5;e]/[e]};
d5p3:{a:"B"$/:/:x;
    w:count first a;h:count a;
    b:0b,/:(enlist[w#0b],a,enlist w#0b),\:0b;
    c:b<>b;
    c[1+h div 2;1+w div 2]:1b;
    d:.d5.land[5;b]/[c];
    e:.d5.land[1;not d;not d]and d;
    beach:.d5.land[5;e]/[e];
    land:d and not beach;
    lpos:raze til[count b],/:'where each land;
    tree:.[;;:;1b]/[b<>b;lpos where all each land ./:/:lpos+/:\:.d5.tree];
    buffer:.d5.land[1;beach;beach];
    tree2:.d5.land[4;tree;tree]and not buffer;
    tree3:.d5.land[4;tree2;tree2]and not buffer;
    sum sum tree3};

/
x:();
x,:enlist"010100100100001101000";
x,:enlist"111101001000001110000";
x,:enlist"101111011000101010011";
x,:enlist"001000101010000100000";
x,:enlist"000110100110011001100";
x,:enlist"000001110111111000000";
x,:enlist"101100010101011110000";
x,:enlist"001101100000001010011";
x,:enlist"001001001111010001001";
x,:enlist"100011011110011010101";
x,:enlist"001100101110010010000";

d5p1 x  //137
d5p2 x  //69
d5p3 x  //14

d5p1 read0`:everybody_codes_e2026_q05_p1.txt
d5p2 read0`:everybody_codes_e2026_q05_p2.txt
d5p3 read0`:everybody_codes_e2026_q05_p3.txt
