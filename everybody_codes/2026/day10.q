d10:{[steps;hp;x]
    gh0:raze til[count x],/:'where each x in"^>v<";
    gh:([]c:gh0;hp;dir:"^>v<"?x ./:gh0);
    memo:enlist select c,dir from gh;
    memoH:enlist select hp from gh;
    total:0;
    step:0;
    do[steps;
        cnt0:count gh;
        step+:1;
        gh:update nxt:c+(-1 0;0 1;1 0;0 -1)dir from gh;
        gh:update coll:"#"=x ./:nxt from gh;
        total+:exec sum coll from gh;
        gh:update dir:(dir+1)mod 4,nxt:c,hp-1 from gh where coll;
        gh:select c:nxt,dir,hp from gh where 0<hp;
        gh:update coll:1<count i by c from gh;
        total+:exec sum coll from gh;
        gh:update dir:(dir+2)mod 4,hp-1 from gh where coll;
        gh:select c,dir,hp from gh where 0<hp;
        if[count[gh]<cnt0; -1 .Q.s1(step;count gh)];
        if[0=count gh;:(step;total)];
        ghm:select c,dir from gh;
        if[count[memo]>ind:memo?ghm;
            gh:gh,'select prevhp:hp from memoH[ind];
            gh:update delta:prevhp-hp from gh;
            skip:exec min (hp-1) div delta from gh;
            step+:skip*count[memo]-ind;
            gh:select c,dir,hp-skip*delta from gh;
            memo:();
            memoH:();
        ];
        memo,:enlist ghm;
        memoH,:enlist select hp from gh;
    ];
    (step;total)};
d10p1:{last d10[10;0W;x]};
d10p2:{[hp;x]first d10[0W;hp;x]};

/
x:();
x,:enlist"###########";
x,:enlist"#####.#####";
x,:enlist"###.....###";
x,:enlist"##.......##";
x,:enlist"##.>>.<<.##";
x,:enlist"#v...>...v#";
x,:enlist"##...v...##";
x,:enlist"##.......##";
x,:enlist"###.....###";
x,:enlist"#####.#####";
x,:enlist"###########";

x2:();
x2,:enlist"#######################";
x2,:enlist"###########.###########";
x2,:enlist"#######.^>.^.<^.#######";
x2,:enlist"#####..<.>.v^>>^^<#####";
x2,:enlist"####..v<^v.>.>v..^.####";
x2,:enlist"###.................###";
x2,:enlist"###.................###";
x2,:enlist"##.......<...<.<....>##";
x2,:enlist"##...v....>....v.v<.^##";
x2,:enlist"##........###........##";
x2,:enlist"##v......#####.......##";
x2,:enlist"#.<......#####......>.#";
x2,:enlist"##.......#####.......##";
x2,:enlist"##........###........##";
x2,:enlist"##...................##";
x2,:enlist"##...................##";
x2,:enlist"###.................###";
x2,:enlist"###.................###";
x2,:enlist"####...............####";
x2,:enlist"#####.............#####";
x2,:enlist"#######....v....#######";
x2,:enlist"###########.###########";
x2,:enlist"#######################";

d10p1 x //29
d10p2[10;x] //53
d10p2[10000;x] //50000
d10p2[1000000000000;x2] //13314695352588

d10p1 read0`:everybody_codes_e2026_q10_p1.txt
d10p2[10000;read0`:everybody_codes_e2026_q10_p2.txt]
d10p2[1000000000000;read0`:everybody_codes_e2026_q10_p3.txt]
