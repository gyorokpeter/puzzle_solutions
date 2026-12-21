.d9.grow:{[part;p]
    gr:p 0;
    lim:p 1;
    st:enlist[0]!enlist 1;
    if[part=2;st[0N]:1];
    step:0;
    while[lim>$[part=1;sum (1^key st)*value st;part=2;st 0N;'`nyi];
        nxt:$[part=1;1;gr-max key st];
        step+:nxt;
        st:(key[st]+nxt)!value st;
        if[gr in key st;
            st[gr div 2]+:2*st[gr];
            st[0N 1]+:st[gr];
            st:enlist[gr]_st;
        ];
    ];
    1 or step};
d9p1:{a:"J"$last each/:"="vs/:/:1_/:", "vs/:x;
    sum .d9.grow[1]each a};
d9p2:{a:"J"$last each/:"="vs/:/:1_/:", "vs/:x;
    sum .d9.grow[2]each a};

/
x:"\n"vs"id=1, growth=3, limit=10\nid=2, growth=5, limit=20\nid=3, growth=7, limit=30";

d9p1 x  //27
d9p2 x  //42

d9p1 read0`:everybody_codes_e2026_q09_p1.txt
d9p2 read0`:everybody_codes_e2026_q09_p2.txt
d9p2 read0`:everybody_codes_e2026_q09_p3.txt
