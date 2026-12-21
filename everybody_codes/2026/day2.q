d2p1:{
    n:{[a]b:" "vs a;
    c:key desc count each group b@'2*"><"?b[;1];
    "J"$c union"12345"}each x;
    sum n};
d2p2:{
    n:{[a]b:" "vs a;
    ids:asc distinct raze b[;0 2];
    pairs:raze ids,/:'(1+til count ids)_\:ids;
    enlist[missing]:pairs except asc each b[;0 2];
    g:b@'2*"><"?b[;1];
    b,:enlist missing[0],("><"(<). count each group[g]missing),missing 1;
    c:key desc count each group b@'2*"><"?b[;1];
    "J"$c union ids}each x;
    sum n};
d2p3:{
    n:{[a]b:" "vs a;
    ids:asc distinct raze b[;0 2];
    b2:(b@'2*"<>"?b[;1]),'b@'2*"><"?b[;1];
    b3:{m:x[;1]group x[;0];distinct x,raze x[;0],/:'m x[;1]}/[b2];
    c:key desc count each group b3[;1];
    "J"$c union ids}each x;
    sum n};

/
x:();
x,:enlist"4<3 2<5 3>1 1>2 1<5 4<1 3>2 4<2 3>5 4<5";
x,:enlist"4>1 2>1 3>2 1<5 4>5 2<5 3>1 4>3 2<4 5<3";
x,:enlist"5>1 5>2 4>1 2<4 3>2 3<4 1>2 3>5 1<3 4>5";

x2:();
x2,:enlist"2<5 3>1 1>2 1<5 4<1 3>2 4<2 3>5 4<5";
x2,:enlist"2>1 3>2 1<5 4>5 2<5 3>1 4>3 2<4 5<3";
x2,:enlist"5>1 5>2 4>1 3>2 3<4 1>2 3>5 1<3 4>5";

x3:();
x3,:enlist"3>1 1>2 1<5 4<2 3>5";
x3,:enlist"2>1 2<5 3>1 4>3 2<4 5<3";
x3,:enlist"5>1 3<4 1>2 3>5";

d2p1 x  //122157
d2p2 x2 //122157
d2p3 x3 //122157

d2p1 read0`:everybody_codes_e2026_q02_p1.txt
d2p2 read0`:everybody_codes_e2026_q02_p2.txt
d2p3 read0`:everybody_codes_e2026_q02_p3.txt
