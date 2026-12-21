d1p1:{a:"J"$","vs first x;sum({x*x}ceiling sqrt a)-a};
d1p2:{a:"J"$","vs first x;sum(4+4*1 or ceiling(a-4)%4)-a};
    d1p3:{a:"J"$","vs first x;sum(-1+{x*x}1+2*ceiling(sqrt[a+1]-1)%2)-a};

/
x:enlist"3,11,12,16,24,25";

d1p1 x  //11
d1p2 x  //9
d1p3 x  //61

d1p1 read0`:everybody_codes_e2026_q01_p1.txt
d1p2 read0`:everybody_codes_e2026_q01_p2.txt
d1p3 read0`:everybody_codes_e2026_q01_p3.txt
