d18p1:{c:"J"$last each/:"="vs/:/:" "vs/:x;
    p:c[;0];dp:deltas p;
    h:c[;1];top:max h;mid:first where h=top;
    t1:sum(maxs mid#h)*mid#1_dp;
    t2:sum(maxs reverse(1+mid)_h)*reverse(1+mid)_dp;
    t1+top+t2};
d18p2:{c:"J"$last each/:"="vs/:/:" "vs/:x;
    st:c[;0];
    end:c[;0]+c[;2]-1;
    h:c[;1];top:max h;
    m1:first where h=top;
    m2:last where h=top;
    t1:sum(maxs m1#h)*m1#1_deltas st;
    t2:sum(maxs reverse (1+m2)_h)*reverse(1+m2)_deltas end;
    t3:top*1+end[m2]-st[m1];
    t1+t2+t3};

/
x:"\n"vs"x=0 y=5\nx=5 y=7\nx=6 y=8\nx=7 y=1\nx=8 y=3\nx=10 y=6\nx=15 y=3\nx=18 y=4";

x2:"\n"vs"x=0 y=5 width=1\nx=1 y=4 width=3\nx=5 y=3 width=2\nx=7 y=9 width=1\nx=8 y=8 width=1";
x2,:"\n"vs"x=9 y=9 width=3\nx=12 y=3 width=1\nx=16 y=7 width=1\nx=19 y=3 width=5";
x2,:"\n"vs"x=25 y=5 width=1\nx=29 y=1 width=2\nx=31 y=6 width=1";

d18p1 x //96
d18p2 x2    //205

d18p1 read0`:everybody_codes_e2026_q18_p1.txt
d18p2 read0`:everybody_codes_e2026_q18_p2.txt
d18p2 read0`:everybody_codes_e2026_q18_p3.txt
