d3p1:{a:"J"$/:/:/:" "vs/:4_/:x;
    sum(a[;0]xexp\:reverse til count a[0;0])wsum'a[;1]};
d3p2:{a:"J"$/:/:/:" "vs/:4_/:x;
    a[;0]:{reverse count[x 1]#reverse x 0}each a;
    sum{(x[0]xexp reverse til count x 0)wsum x 1}each a};
d3p3:{a:"J"$/:/:/:" "vs/:5_/:x;
    a[;0]:{reverse count[x 1]#reverse x 0}each a;
    b:`long${x[0]xexp reverse til count x 0}each a;
    c:`long$b wsum'a[;1];
    dmax:{reverse sums 9*reverse x}each b;
    f:{[n;v;mx]
        if[0=n;:enlist count[v]#0];
        if[0>n;:()];
        if[0=count v;:()];
        if[n>sum mx;:()];
        d:til 10;
        rm:n-d*first v;
        cont:.z.s[;1_v;1_mx]each rm;
        raze d,/:'cont};
    minrep:min each 10 sv/:/:f'[c;b;dmax];
    sum c where (10 sv/:a[;1])=minrep};

/
x:"\n"vs"ISO-3210 7654\nISO-8742 2468\nISO-1111 1111";

x2:"\n"vs"ISO-3210 7654\nISO-8742 2468\nISO-1 1111\nISO-13 777\nISO-34 140856\nISO-789 2465112";
x2,:enlist"ISO-2341 945";

x3:"\n"vs"ISO2-3 23\nISO2-61 149\nISO2-978 99\nISO2-5887 5923\nISO2-76988 123749";
x3,:"\n"vs"ISO2-435657 929977\nISO2-3949 870737";

d3p1 x  //1478
d3p2 x2 //1161463
d3p3 x3 //50987

d3p1 read0`:everybody_codes_e2026_q03_p1.txt
d3p2 read0`:everybody_codes_e2026_q03_p2.txt
d3p3 read0`:everybody_codes_e2026_q03_p3.txt
