.d9.fix:{[a]
    a0:a=".";
    a1:("#.-|F7LJ"!0 2 0 1 1 1 0 0)(-1 rotate a);
    a2:("#.-|F7LJ"!0 2 1 0 0 1 0 1)(1 rotate/:a);
    a3:("#.-|F7LJ"!0 2 0 1 0 0 1 1)(1 rotate a);
    a4:("#.-|F7LJ"!0 2 1 0 1 0 1 0)(-1 rotate/:a);
    b1:" F"a0 and((a1=0)and a4=0)or(a2=1)and a3=1;
    b2:" 7"a0 and((a1=0)and a2=0)or(a3=1)and a4=1;
    b3:" L"a0 and((a3=0)and a4=0)or(a1=1)and a2=1;
    b4:" J"a0 and((a2=0)and a3=0)or(a1=1)and a4=1;
    b5:" -"a0 and((a1=0)and a3=0)or(a2=1)and a4=1;
    b6:" |"a0 and((a2=0)and a4=0)or(a1=1)and a3=1;
    ^/[(a;b1;b2;b3;b4;b5;b6)]}/;
d9p1:{w:count first x;h:count x;
    f:enlist(w+2)#"#";
    a:f,("#",/:x,\:"#"),f;
    a:.d9.fix a;
    b:1_/:-1_/:1_-1_a;
    c:(".#|-F7LJ"!0 0 2 3 5 7 11 13)b;
    sum sum c*1+til[h]+\:1000*til w};
.d9.nxtdir:enlist[("-";1)]!enlist 1;
.d9.nxtdir[("-";3)]:3;
.d9.nxtdir[("|";0)]:0;
.d9.nxtdir[("|";2)]:2;
.d9.nxtdir[("F";0)]:1;
.d9.nxtdir[("F";3)]:2;
.d9.nxtdir[("7";0)]:3;
.d9.nxtdir[("7";1)]:2;
.d9.nxtdir[("L";2)]:1;
.d9.nxtdir[("L";3)]:0;
.d9.nxtdir[("J";2)]:3;
.d9.nxtdir[("J";1)]:0;
d9p2:{
    w:count first x;h:count x;
    f:enlist(w+2)#"#";
    a:f,("#",/:x,\:"#"),f;
    a:.d9.fix a;
    while[any any "."=a;
        comp:0N*a<>a;
        cmpid:0;
        while[count seg:raze til[count a],/:'where each null[comp] and a in"-|F7LJ";
            cmpid+:1;
            start:first seg;
            queue:([pos:start]),/:([]dir:("|-F7LJ"!(0 2;1 3;1 2;2 3;0 1;0 3))a . start;tile:a . start);
            while[count queue;
                comp:.[;;:;cmpid]/[comp;exec pos from queue];
                nxts:delete from queue where tile=".";
                nxts:update pos:pos+(-1 0;0 1;1 0;0 -1)dir from nxts;
                nxts:delete from nxts where pos~\:start;
                nxts:update tile:a ./:pos from nxts;
                nxts:update dir:.d9.nxtdir(tile,'dir) from nxts;
                queue:nxts;
            ];
        ];
        a0:a=".";
        a1:("#.-|F7LJ"!0 2 0 1 1 1 0 0)(-1 rotate a);
        a2:("#.-|F7LJ"!0 2 1 0 0 1 0 1)(1 rotate/:a);
        a3:("#.-|F7LJ"!0 2 0 1 0 0 1 1)(1 rotate a);
        a4:("#.-|F7LJ"!0 2 1 0 1 0 1 0)(-1 rotate/:a);
        c1:-1 rotate comp;
        c2:1 rotate/:comp;
        c3:1 rotate comp;
        c4:-1 rotate/:comp;
        b1:" F"a0 and(a1 in 0 2)and(a2 in 1 2)and (a3 in 1 2)and(a4 in 0 2)and c2<>c3;
        b2:" 7"a0 and(a1 in 0 2)and(a2 in 0 2)and (a3 in 1 2)and(a4 in 1 2)and c3<>c4;
        b3:" L"a0 and(a1 in 1 2)and(a2 in 1 2)and (a3 in 0 2)and(a4 in 0 2)and c1<>c2;
        b4:" J"a0 and(a1 in 1 2)and(a2 in 0 2)and (a3 in 0 2)and(a4 in 1 2)and c1<>c4;
        b5:" -"a0 and(a1 in 0 2)and(a2 in 1 2)and (a3 in 0 2)and(a4 in 1 2)and c2<>c4;
        b6:" |"a0 and(a1 in 1 2)and(a2 in 0 2)and (a3 in 1 2)and(a4 in 0 2)and c1<>c3;
        poss:(,''/[(b1;b2;b3;b4;b5;b6)])except\:\:" ";
        uniq:raze til[count poss],/:'where each 1=count each/:poss;
        a:.[;;:;]/[a;uniq;first each poss ./:uniq];
        show max max comp;
        if[0=count uniq;{'x}"nyi"];
    ];
    b:1_/:-1_/:1_-1_a;
    c:(".#|-F7LJ"!0 0 2 3 5 7 11 13)b;
    sum sum c*1+til[h]+\:1000*til w};

/
x:"\n"vs"...#..\n......\nF...F.\nL..7..\n......\n...#..";
x2:"\n"vs"F-7\n|#|\nL-J";
x3:"\n"vs"..........\n.|.F..|...\n..|....-..\n...L.F-..J\nL...#...-.\n.....-...|\n..7#L..|..";
x3,:"\n"vs"|.........\n..||..-.-.\n..........";

d9p1 x  //290521
d9p1 x2 //50104
d9p1 x3 //1853455
//d9p2 x
d9p2 x3 //2663193
