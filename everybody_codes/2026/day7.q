d7in:{a:last each/:"="vs/:/:", "vs/:x;
    ids:"J"$a[;0];
    ens:ids!"J"$a[;1];
    conns:ids!"J"$","vs/:a[;2];
    (ens;conns)};
d7sim:{[lim;ens;conns;en0;orig]
    st:([]id:enlist orig;en:en0;cnt:1);
    while[count st;
        ens+:exec sum en*cnt by id from st;
        expl:where ens>=lim;
        st,:([]id:expl;en:count[expl]#11;cnt:1);
        st2:ungroup update nxt:conns id,en-1 from st;
        st:0!select sum cnt by id:nxt,en from st2 where en>0,not nxt in expl;
        conns[expl]:count[expl]#enlist`long$();
        conns:conns except\:expl;
        ens[expl]:0;
    ];
    sum ens};
d7p12:{[en0;x]
    (ens;conns):d7in x;
    d7sim[0W;ens;conns;en0;first where{x=max x}count each conns]};
d7p1:{d7p12[5;x]};
d7p2:{d7p12[10;x]};
d7p3:{[lim;x]
    (ens;conns):d7in x;
    max d7sim[lim;ens;conns;10]each key conns};

/
x:();
x,:enlist"id=1, energy=5, connections=2,5,7";
x,:enlist"id=2, energy=9, connections=6,7";
x,:enlist"id=3, energy=3, connections=4";
x,:enlist"id=4, energy=8, connections=3";
x,:enlist"id=5, energy=1, connections=6,7";
x,:enlist"id=6, energy=7, connections=1,7";
x,:enlist"id=7, energy=6, connections=5";

x2:();
x2,:enlist"id=1, energy=5, connections=2,3,5,7";
x2,:enlist"id=2, energy=9, connections=1,3,4,5,6,7";
x2,:enlist"id=3, energy=3, connections=1,2,4,6,7";
x2,:enlist"id=4, energy=8, connections=1,2,7";
x2,:enlist"id=5, energy=1, connections=2,3,4,6";
x2,:enlist"id=6, energy=7, connections=1,2,3,4";
x2,:enlist"id=7, energy=6, connections=1,2,4,6";

d7p1 x  //102
d7p2 x  //1316
d7p2 x2 //1214633
d7p3[100;x] //187
d7p3[1000000;read0`$"aac78916-56dd-4654-afb1-3419c840e6c6.txt"] //34777023

d7p1 read0`:everybody_codes_e2026_q07_p1.txt
d7p2 read0`:everybody_codes_e2026_q07_p2.txt
d7p3[1000000;read0`:everybody_codes_e2026_q07_p3.txt]
