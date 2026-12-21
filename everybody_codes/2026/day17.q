d17p1:{goal:-1+count[x],count[first x];
    queue:enlist 0 0;
    step:0;
    while[count queue;
        if[goal in queue;:step];
        step+:1;
        x:.[;;:;"."]/[x;queue];
        nxts:raze queue+/:\:(-1 0;0 1;1 0;0 -1);
        queue:nxts where"#"=x ./:nxts;
    ];
    '"not found"};
d17p2:{
    a:sum sum 1_/:differ each".",/:x,\:".";
    b:sum sum 1_/:differ each ".",/:flip[x],\:".";
    a+b};
.d17.nextdir:enlist[("...#";0)]!enlist 1;
.d17.nextdir[("...#";1)]:1;
.d17.nextdir[("...#";2)]:2;
.d17.nextdir[("...#";3)]:2;
.d17.nextdir[("..#.";1)]:2;
.d17.nextdir[("..#.";0)]:3;
.d17.nextdir[("..##";1)]:1;
.d17.nextdir[("..##";3)]:3;
.d17.nextdir[(".#.#";0)]:0;
.d17.nextdir[(".#.#";2)]:2;
.d17.nextdir[(".#..";2)]:1;
.d17.nextdir[(".#..";3)]:0;
.d17.nextdir[(".##.";0)]:3;
.d17.nextdir[(".##.";1)]:2;
.d17.nextdir[(".##.";2)]:1;
.d17.nextdir[(".##.";3)]:0;
.d17.nextdir[(".###";1)]:0;
.d17.nextdir[(".###";2)]:3;
.d17.nextdir[("#...";1)]:0;
.d17.nextdir[("#...";2)]:3;
.d17.nextdir[("#..#";0)]:1;
.d17.nextdir[("#..#";1)]:0;
.d17.nextdir[("#..#";2)]:3;
.d17.nextdir[("#..#";3)]:2;
.d17.nextdir[("#.#.";0)]:0;
.d17.nextdir[("#.#.";2)]:2;
.d17.nextdir[("#.##";2)]:1;
.d17.nextdir[("#.##";3)]:0;
.d17.nextdir[("##..";1)]:1;
.d17.nextdir[("##..";3)]:3;
.d17.nextdir[("##.#";0)]:3;
.d17.nextdir[("##.#";1)]:2;
.d17.nextdir[("###.";3)]:2;
.d17.nextdir[("###.";0)]:1;
d17p3:{queue:(0 0 1;0 0 2);
    step:0;
    goal:count[x],count first x;
    while[1b;
        if[goal in 2#/:queue;:step];
        step+:1;
        sq:("."^x ./:/:(-1 -1;-1 0;0 -1;0 0)+\:/:2#/:queue)(;)'last each queue;
        nextdir:.d17.nextdir sq;
        if[any null nextdir;'`missingdir];
        queue[;2]:nextdir;
        queue[;0 1]+:(-1 0;0 1;1 0;0 -1)nextdir;
    ];
    };

/
x:();
x,:enlist"####.######";
x,:enlist"#.#.##..#..";
x,:enlist"##.##.##..#";
x,:enlist"#.#.###.###";
x,:enlist"#.###.###.#";
x,:enlist"###.##.#.##";

d17p1 x //21
d17p2 x //94
d17p3 x //31

d17p1 read0`:everybody_codes_e2026_q17_p1.txt
d17p2 read0`:everybody_codes_e2026_q17_p2.txt
d17p3 read0`:everybody_codes_e2026_q17_p3.txt
