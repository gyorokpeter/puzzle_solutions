d12p1:{hor:2 cut/:where each 1_/:differ each(".",/:x,\:".")="#";
    hrng:distinct raze hor;
    vert:2 cut/:where each 1_/:differ each 0b,/:flip[hrng in/:hor],\:0b;
    rect:raze hrng,/:'vert;
    sum(rect[;1]-rect[;0])and rect[;3]-rect[;2]};
d12p2:{hor:(2 cut/:where each 1_/:differ each(".",/:x,\:".")="#"),enlist();
    f:{[(arc;st);nxt]
        ind:(st[;0]?nxt[;0])and st[;1]?nxt[;1];
        exi:where ind<count st;
        new:nxt where ind=count st;
        ex:nxt exi;
        ind:ind exi;
        if[count ex;st[ind]:ex,'(2_/:st[ind]),'ex[;1]-ex[;0]];
        missing:til[count st]except ind;
        arc,:2_/:st missing;
        st:st ind except count st;
        st,:new,'new[;1]-new[;0];
    (arc;st)};
    blocks:first f/[(();());hor];
    w:max each blocks;
    w2:min each blocks;
    h:count each blocks;
    h2:sum each w='blocks;
    sum min(w;h;w2+h2)};
d12p3:{
    shapes:();
    map:x;
    while[count c:raze til[count map],/:'where each map="#";
        queue:1#c;
        cst:();
        while[count queue;
            cst,:queue;
            map:.[;;:;"."]/[map;queue];
            nxts:distinct[raze queue+/:\:(-1 0;0 1;1 0;0 -1)]except cst;
            queue:nxts where"#"=map ./:nxts;
        ];
        shapes,:enlist asc cst;
    ];
    c1:min each shapes;
    c2:max each shapes;
    hw:1+c2-c1;
    rectind:where isrect:(hw[;0]*hw[;1])=count each shapes;
    corners:enlist'[c1;c1[;0],'c2[;1];c2[;0],'c1[;1];c2];
    boxind:where isbox:not[isrect]and all each corners in'shapes;
    ellind:where isell:not isrect or isbox;
    cuts:count[shapes]#0N;
    cuts[rectind]:min each hw[rectind];
    cuts[ellind]:{ws:value count each group x[;0];
        w:max ws;w2:min ws;h:count ws;h2:sum w=ws;
        min(w;h;w2+h2)}each shapes[ellind];
    cuts[boxind]:{a:value exec c by r from ([]r:x[;0];c:x[;1]);
        w:count first a;h:count a;am:a~\:first a;
        h1:first where not am;h3:h-1+last where not am;h2:h-h1+h3;
        b:value exec r by c from ([]r:x[;0];c:x[;1]);bm:b~\:first b;
        w1:first where not bm;w3:w-1+last where not bm;w2:w-w1+w3;
        min(h1+h3+2*h2;w1+w3+2*w2;w1+h;w3+h;h1+w;h3+w;h1+h3+w1+w3)}each shapes[boxind];
    sum cuts};

/
x:"\n"vs"........#.\n.##.......\n.##..####.\n.##..####.\n.....####.\n.###......";
x2:"\n"vs"........#.\n.##.......\n.##..####.\n.#...#....\n.....#....\n.####.....";
x3:();
x3,:enlist"...............................";
x3,:enlist".####....#####..#######........";
x3,:enlist".####....#####..#######........";
x3,:enlist".####....#####..#######........";
x3,:enlist".........#####.......##........";
x3,:enlist".........########....##........";
x3,:enlist".........########....##........";
x3,:enlist"...............................";
x3,:enlist".######....#.....#.....###.....";
x3,:enlist"...........#...........###.....";
x3,:enlist"...........#......########.....";
x3,:enlist"...........#......########.....";
x3,:enlist"...........#......########.....";
x3,:enlist"..................########.....";
x3,:enlist"...............................";
x4:"\n"vs"........#.\n.##.......\n.##..####.\n.#...#..#.\n.....####.\n.###......";
x5:();
x5,:enlist"..............................";
x5,:enlist".##########....##.....#######.";
x5,:enlist".##########.##.##..#..#######.";
x5,:enlist".####..####.##.##.....#.#####.";
x5,:enlist".##########.##.#####..#.#####.";
x5,:enlist".##########.##........#######.";
x5,:enlist"..............................";
x5,:enlist".##########..################.";
x5,:enlist".##########..#..............#.";
x5,:enlist".#######..#..#..............#.";
x5,:enlist".#######..#..################.";
x5,:enlist".##########..################.";
x5,:enlist"..............................";
x6:();
x6,:enlist"..............................";
x6,:enlist".############################.";
x6,:enlist".##.......................###.";
x6,:enlist".##..################.###.###.";
x6,:enlist".##..######.........#.###.###.";
x6,:enlist".##..################.###.###.";
x6,:enlist".##...................###.###.";
x6,:enlist".##..####################.###.";
x6,:enlist".##..####################.###.";
x6,:enlist".##.......................###.";
x6,:enlist".############################.";
x6,:enlist"..............................";

d12p1 x //7
d12p2 x2    //6
d12p2 x3    //23
d12p3 x4    //8
d12p3 x5    //29
d12p3 x6    //16

d12p1 read0`:everybody_codes_e2026_q12_p1.txt
d12p2 read0`:everybody_codes_e2026_q12_p2.txt
d12p3 read0`:everybody_codes_e2026_q12_p3.txt
