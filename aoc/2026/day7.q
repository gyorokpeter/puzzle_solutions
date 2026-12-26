d7:{[goal;x]a:" "vs/:x;
    obj:{(`$x[;0])!"J"$","vs/:x[;3]}a where a[;2]~\:"at";
    rel:{([]s:`$x[;4];t:`$x[;0];diff:"J"$","vs/:x[;2])}a where a[;3]~\:"from";
    btw:{([]s:`$x[;3];t:`$x[;5];p:`$x[;0])}a where a[;2]~\:"between";
    while[not goal in key obj;
        chg:0;
        if[count nxt:select from rel where s in key obj,not t in key obj;
            chg+:count nxt;obj,:exec t!obj[s]+diff from nxt];
        if[count nxt:select from rel where t in key obj,not s in key obj;
            chg+:count nxt;obj,:exec s!obj[t]-diff from nxt];
        if[count nxt:select from btw where s in key obj,t in key obj,not p in key obj;
            chg+:count nxt;obj,:exec p!(obj[s]+obj[t])div 2 from nxt];
        if[count nxt:select from btw where s in key obj,p in key obj,not t in key obj;
            chg+:count nxt;obj,:exec t!(2*obj p)-obj s from nxt];
        if[count nxt:select from btw where p in key obj,t in key obj,not s in key obj;
            chg+:count nxt;obj,:exec s!(2*obj p)-obj t from nxt];
        if[0=chg;{'x}"stall"];
    ];
    ","sv string obj goal};
d7p1:{d7[`SHOVEL;x]};
d7p2:{a:" "vs/:x;
    obj:{(`$x[;0])!"J"$","vs/:x[;3]}a where a[;2]~\:"at";
    rel:{([]s:`$x[;4];t:`$x[;0];diff:"J"$","vs/:x[;2])}a where a[;3]~\:"from";
    btw:{([]s:`$x[;3];t:`$x[;5];p:`$x[;0])}a where a[;2]~\:"between";
    allobj:asc distinct key[obj],(exec (s,t,p)from btw),exec(s,t) from rel;
    allobj:(allobj except`X),`X;

    eqns1:ungroup([]r:til count obj;c:(allobj?key obj),\:0 1+count allobj;v:1,/:value obj);
    eqns2:ungroup ungroup select r:i+count obj, c:(((allobj?s),'allobj?t),\:0 1+count allobj),v:(-1 1,/:diff) from rel;
    eqns3:ungroup ungroup select r:i+count[obj]+count[rel],c:((allobj?s),'(allobj?t),'allobj?p),v:count[i]#enlist -1 -1 2 from btw;
    eqns:update`float$v from 2!eqns1,eqns2,eqns3;

    rind:0;cind:0;
    while[cind<count allobj;
        ci:select from eqns where c=cind,r>=rind;
        if[count ci;
            toprow:exec first r from ci;
            eqns:update r:((rind;toprow)!(toprow;rind))r from eqns where r in (rind,toprow);
            rows:(exec r from ci)except toprow;
            while[count rows;
                row:first rows;
                dv:eqns[(row;cind);`v]%eqns[(rind;cind);`v];
                rmult:dv*update r:row from select from eqns where r=rind;
                eqns:`r`c xasc delete from eqns-rmult where 0=v;
                rows:1_rows;
            ];
            rind+:1;
        ];
        cind+:1;
    ];
    ","sv string exec v[1 2]%v[0] from eqns where r=max r};

/
x:();
x,:enlist"A is at 10606,13707";
x,:enlist"B is +17,-161 from A";
x,:enlist"C is -91,+60 from D";
x,:enlist"E is at 10379,13888";
x,:enlist"G is +0,-0 from H";
x,:enlist"SHOVEL is between F and C";
x,:enlist"F is at 9960,13817";
x,:enlist"D is between E and B";

d7p1 x  //"10185,13797"
d7p1"\n"vs"A is at 10,10\nB is at 20,10\nB is between A and SHOVEL" //30,10
d7p1"\n"vs"A is at 10,10\nB is at 20,10\nB is between SHOVEL and A" //30,10
//d7p2 x
