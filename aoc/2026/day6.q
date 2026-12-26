.d6.inp:{a:"-"vs/:x;
    b:ungroup([]k:"J"$a[;0];v:"J"$","vs/:a[;1]);
    c:distinct select k:(k,v),v:(v,k)from b;
    d:exec v by k from c;
    d};
d6p1:{d:.d6.inp x;
    visited:();
    queue:where 2=count each d;
    while[count queue;
        visited,:queue;
        queue:distinct raze[d queue]except visited;
    ];
    last visited};
d6p2:{[fpos;goal;x]
    /fpos:1 2 3!(11 20;10 22;12 20);goal:7;
    d:.d6.inp x;
    grid:{(x,x)#0N}w:`long$sqrt count d;
    allpos:{x cross x}til[w];
    queue:1#where 2=count each d;
    grid[0;0]:queue[0];
    visited:queue;
    queue:d first queue;
    grid[1;0]:queue 0;
    grid[0;1]:queue 1;
    while[any any null grid;
        nxtpos:allpos where not null grid ./:allpos;
        nxtpos2:ungroup([]p:grid ./:nxtpos;nxt:nxtpos+/:\:(-1 0;0 1;1 0;0 -1));
        nxtpos3:select from nxtpos2 where nxt[;0]within (0,w-1),nxt[;1]within(0,w-1);
        nxtpos4:exec nxt by p from nxtpos3 where null grid ./:nxt;
        nxts1:ungroup([]p:key nxtpos4;nxt:d[key nxtpos4]except\:raze grid);
        nxts2:select pos:inter/[nxtpos4 p] by nxt from nxts1;
        nxts3:select from nxts2 where 1=count each pos;
        grid:exec .[;;:;]/[grid;first each pos;nxt]from nxts3;
    ];
    gposs:{(x;reverse each x)}{first raze x}each til[w],/:'/:where each/:grid=/:key[fpos],goal;
    vfpos:value fpos;
    xord:iasc vfpos[;0];
    yord:iasc vfpos[;1];
    dlt:{(y[1;x]-y[0;x];y[2;x]-y[1;x];y[2;x]-y[0;x])};
    xdlt:dlt[0;vfpos xord];
    ydlt:dlt[1;vfpos yord];
    g0dlt:dlt[0]each gposs@\:xord;
    g1dlt:dlt[1]each gposs@\:yord;
    xrat:g0dlt%\:xdlt;
    yrat:g1dlt%\:ydlt;
    xcorr:1=count each distinct each xrat except\:0n;
    ycorr:1=count each distinct each yrat except\:0n;
    goods:where xcorr and ycorr;
    if[1<>count goods;{'x}"nyi"];
    good:first goods;
    gpos:gposs good;
    xscale:first xrat[good]except 0n;
    yscale:first yrat[good]except 0n;
    scale:(xscale;yscale);
    ","sv string(vfpos[0]-gpos[0]*scale)+gpos[3]*scale};

/
x:"\n"vs"7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3";

d6p1 x  //6
d6p2[1 2 3!(11 20;10 22;12 20);7;x] //"12,22"
//d6p2[1 2 3!(47 30;29 59;56 35);2026;x]
