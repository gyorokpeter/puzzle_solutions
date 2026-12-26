d3p1:{coord:raze til[count x],/:'where each"#"=x;
    t:([]a:coord)cross([]b:coord);
    t2:select from t where all each a<b,(b[;0]-a[;0])=b[;1]-a[;1];
    exec sum ((a[;0],'b[;1])in coord)and(b[;0],'a[;1])in coord from t2};
d3p2:{coord:raze til[count x],/:'where each"#"=x;
    t:([]a:coord)cross([]b:coord);
    t2:select from t where a[;0]<=b[;0],a[;1]<b[;1];
    t3:select from t2 where ((a[;0]+b[;1]-a[;1]),'a[;1]-b[;0]-a[;0])in coord;
    t4:select from t3 where ((b[;0]+b[;1]-a[;1]),'b[;1]-b[;0]-a[;0])in coord;
    count t4};

x:x6


/
x:"\n"vs"#.###\n.##.#\n##.##\n.#.#.\n.##.#";
x2:"\n"vs"#.#.#\n.....\n#.#.#\n.....\n#.#.#";
x3:"\n"vs"#####\n#####\n#####\n#####\n#####";
x4:"\n"vs"#...#\n.....\n.....\n.....\n#...#";
x5:"\n"vs".#...\n....#\n.....\n#....\n...#.";
x6:"\n"vs"..#..\n.....\n#...#\n.....\n..#..";
x7:"\n"vs"....#..\n.......\n#......\n.......\n......#\n.......\n..#....";
x8:"\n"vs"#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#";
x9:"\n"vs"..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..";
x10:"\n"vs"#######\n#######\n#######\n#######\n#######\n#######\n#######";

d3p1 x  //1
d3p1 x2 //5
d3p1 x3 //30
d3p2 x4 //1
d3p2 x5 //1
d3p2 x6 //1
d3p2 x7 //1
d3p2 x8 //6
d3p2 x9 //6
d3p2 x  //5
d3p2 x10    //196
