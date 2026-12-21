.d15.sect:{[part;sect]
    sc:0,first where"."=first sect;
    ec:(count[sect]-1),first where"."=last sect;
    nbr:(1 rotate/:sect;-1 rotate/:sect;1 rotate sect;-1 rotate sect);
    isjnc:(sect=".")and 2<sum nbr in".@";
    jnc:enlist[sc],({raze til[count x],/:'where each x}isjnc),enlist[ec];
    queue:([]pos:jnc;prv:count[jnc]#enlist 0N 0N;s:til count jnc;rs:0;len:0);
    edge:();
    while[count queue;
        queue:update len+1, nxts:pos+/:\:(-1 0;0 1;1 0;0 -1) from queue;
        queue:raze{(enlist[`nxts]_x),/:([]nxt:x`nxts)}each queue;
        queue:delete from queue where nxt~'prv;
        goal:select from queue where nxt in jnc;
        edge,:select from (select s,t:jnc?nxt,rs,len from goal) where s<t;
        queue:delete from queue where nxt in jnc;
        queue:delete from queue where (sect ./:nxt)in" #";
        queue:update rs:rs+1 from queue where "@"=sect ./:nxt;
        queue:delete nxt from update prv:pos,pos:nxt from queue;
    ];
    if[part=1;edge:update rs:1+til count rs from edge where 0<rs];
    edge:update e:i from edge;
    rsc:exec max rs from edge;
    edge2:([rs:`rs1;len:`len1])xcol edge,update s:t,t:s from edge;
    end:count[jnc]-1;
    queue:enlist([pos:0;prve:0N;prv:0N;len:0;rs:$[part=1;rsc#0b;0];prvrs:$[part=1;`boolean$();0N]]);
    plen:2!enlist([pos:0;rs:$[part=1;rsc#0b;0];len:0;prv:0N;prvrs:$[part=1;`boolean$();0N]]);
    best:([rs:`long$()]len:`long$());
    step:0;
    while[count queue;
        step+:1;
        nxts:select from queue where len=min len;
        if[0=step mod 1000;show exec min rs from nxts];
        if[count goal:$[part=1;
            select from nxts where pos=end,all each rs;
            select from nxts where pos=end,rs>=2026];
            if[part=3;
                seq:exec len from `rs xasc best where i=rs;
                dseq:deltas seq;
                pper:10+til[-10+count[dseq]div 2];
                period:max pper where(pper#'neg[2*pper]#\:dseq)~'neg[pper]#\:dseq;
                pstart:-1+count[dseq]-period;
                pcont:neg[period]#dseq;
                len1:seq pstart;
                len2:sum pcont;
                ps:(202620262026-pstart)div period;
                len3:len1+ps*len2;
                len4:sum ((202620262026-pstart)mod period)#pcont;
                :len3+len4;
            ];
            :exec min len from goal];
        if[part=3;if[count goal:select from nxts where pos=end;
            best,:select min len by rs from goal;
        ]];
        queue:delete from queue where len=min len;
        nxts:update nxt:{[e;pos]select from e where s=pos}[edge2]each pos from nxts;
        nxts:raze(enlist[`nxt]_nxts),/:'nxts`nxt;
        nxts:delete e from update prvrs:rs,prve:e from delete from nxts where e=prve;
        nxts:$[part=1;update rs:@[;;:;1b]'[rs;rs1-1] from nxts where 0<rs1;update rs:rs+rs1 from nxts];
        nxts2:select pos:t,prve,prv:pos,len+len1,rs,prvrs from nxts;
        plen:2!select from(0!plen),(delete prve from nxts2) where len=(min;len)fby([]pos;rs),i=(min;i)fby([]pos;rs);
        queue,:distinct delete from nxts2 where len>plen[([]pos;rs);`len];
        if[part>=2;plen:delete from plen where rs<exec min rs from queue];
    ];
    {'x}"not found"};
.d15.inp:{a0:flip x;
    a:.[;;:;"."]/[a0;raze til[count a0],/:'where each a0 in"SE"];
    a};
d15p1:{a:.d15.inp x;
    cs:distinct (0,where 1=sum each"."=a),count[a]-1;
    b:(-1_cs)_'(1+1_cs)#\:a;
    sum .d15.sect[1]each b};
d15p2:{.d15.sect[2;.d15.inp x]};
d15p3:{.d15.sect[3;.d15.inp x]};

/
x:();
x,:enlist"#####################################################";
x,:enlist"#.@.........#................#.....................##";
x,:enlist"#.#########@#.##############.#.###################.##";
x,:enlist"#.#.......#.#.##..........##.#.###..@..@......@###.##";
x,:enlist"#.#.#####.#.#.##.########.##.#.###@###########.###.##";
x,:enlist"#.#.#@@@#.#.#.##.##....##.##@#.###.###.....###.###.##";
x,:enlist"#.#.#.#.#.#.#.##.##.##.##.##.#.###.###.###.###.###.##";
x,:enlist"S...................................................E";
x,:enlist"#.#.#.#.#.#.#.##.##.##.##.##.#.###.###.###.###.###@##";
x,:enlist"#.#.#...#.#.#.##@##.@..##.##.#.###.###@....###.###.##";
x,:enlist"#.#.#####.#.#.##.########.##.#.###.###########.###.##";
x,:enlist"#.#.......#.#.##..@.......##.#.###.............###.##";
x,:enlist"#.#########.#.##############.#.###################.##";
x,:enlist"#...........#................#................@....##";
x,:enlist"#####################################################";

d15p1 x //184
d15p2 x //5448
d15p3 x //540320698784

d15p1 read0`:everybody_codes_e2026_q15_p1.txt
d15p2 read0`:everybody_codes_e2026_q15_p2.txt
d15p3 read0`:everybody_codes_e2026_q15_p3.txt
