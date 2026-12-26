.d2.map:{c:1+til count x;x!(c rotate\:x)!\:c}"roygbv";
d2p1:{a:first x;
    sum"r"{.d2.map[y;x]}':a};
d2p2:{a:first x;
    g:count each group a;
    mv:sum 6*-1+g;
    pos:"r";gk:key g;
    while[count gk;
        nxt:desc gk#.d2.map pos;
        mv+:first value nxt;
        pos:first key nxt;
        gk:gk except pos;
    ];
    mv};

/
x:enlist"obbvb";
x2:enlist"rybryb";

d2p1 x  //16
d2p1 enlist"roygbv" //11
d2p1 enlist"vbgyor" //30
d2p1 enlist"vvvvvv" //35
d2p2 x2 //32
d2p2 enlist"vrvbvg" //33
d2p2 enlist"groovyyoyo" //55
d2p2 enlist"roygbvroygbvroygbv" //103
