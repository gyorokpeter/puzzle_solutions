d10p1:{as:-1_/:(where 0=count each enlist[""],x)cut x;
    s1:{[a]
        start:raze til[count a],/:'where each a="@";
        goal:raze til[count a],/:'where each a="S";
        a:.[;;:;"."]/[a;start,goal];
        queue:([]pos:start;id:til count start;ppos:count[start]#enlist 0N 0N);
        step:0;
        total:0;
        while[count queue;
            step+:1;
            nxts:update npos+pos from raze queue,/:\:([]npos:(-1 0;0 1;1 0;0 -1));
            nxts:delete from nxts where "."<>a ./:npos;
            nxts:delete from nxts where npos~'ppos;
            queue:select pos:npos,id,ppos:pos from nxts;
            done:select from queue where pos in goal;
            if[count done;
                ids:exec distinct id from done;
                total+:count[ids]*step;
                queue:delete from queue where id in ids;
            ];
        ];
        total};
    prd s1 each as};
d10p2:{as:-1_/:(where 0=count each enlist[""],x)cut x;
    s1:{[a]
    start:raze til[count a],/:'where each a="@";
    goal:raze til[count a],/:'where each a="S";
    a:.[;;:;"."]/[a;start,goal];
    pos:raze til[count a],/:'where each a=".";
    nxt:pos+/:\:(-1 0;0 1;1 0;0 -1);
    nb:pos!nxt@'where each"."=a ./:/:nxt;
    h:0N*a<>a;
    queue:goal;
    step:0;
    while[count queue;
        h:.[;;:;step]/[h;queue];
        step+:1;
        queue:distinct raze nb queue;
        queue:queue where null h ./:queue;
    ];
    nodes:([pos:enlist start]open:enlist 1b;g:0;f:max h ./:start);
    while[exec sum open from nodes;
        nxts:select from nodes where open,f=min f;
        -1 .Q.s1(count nodes;count nxts;exec min g from nxts;exec min f from nxts);
        if[count done:select from nxts where goal~/:pos;:exec min g from done];
        nodes[key nxts;`open]:0b;
        nxts:update g+1, npos:pos+\:'npos from raze(0!nxts),/:\:([]npos:(-1 0;0 1;1 0;0 -1));
        nxts:distinct update npos:?'["."=a ./:/:npos;npos;pos] from nxts;
        nxts:select from nxts where g=(min;g)fby npos;
        nxts:select from nxts where g<0W^nodes[([]pos:npos);`g];
        nxts:select pos:npos,open:1b,g,f:g+max each h ./:/:npos from nxts;
        nodes,:nxts;
    ];
    };
    prd s1 each as};

/
x:();
x,:enlist"###################";
x,:enlist"#@#...#@....#@....#";
x,:enlist"#.#.#.#.###.#.#####";
x,:enlist"#...#.#.#.#.#.#...#";
x,:enlist"#.#####.#.#.#.#.#.#";
x,:enlist"#....S#...#S#...#S#";
x,:enlist"###################";
x,:enlist"";
x,:enlist"#########################";
x,:enlist"#@..#.#@....#@..#.#@....#";
x,:enlist"#.###.#.#####.#.#.#####.#";
x,:enlist"#.....#.#...#.#.#.#.#...#";
x,:enlist"#####.#.#.###.###.#.#.###";
x,:enlist"#....S#....S#....S#....S#";
x,:enlist"#########################";
x,:enlist"";
x,:enlist"#########################";
x,:enlist"#@..#...#@....#.#@......#";
x,:enlist"#.#.#.#.#.#####.#.#.#####";
x,:enlist"#.#...#.#.#.....#.#.....#";
x,:enlist"#.#######.#.###.#.#####.#";
x,:enlist"#...#...#.#...#.#.#...#.#";
x,:enlist"#.#.#.###.###.#.#.###.#.#";
x,:enlist"#.#....S#.....#S#...#..S#";
x,:enlist"#########################";

d10p1 x //48384
d10p2 x //11424

x:read0`:day10.in
as:-1_/:(where 0=count each enlist[""],x)cut x
s1 as 0 //29
s1 as 1 //26
s1 as 2 //30
s1 as 3 //95
s1 as 4 //443   //10 min
