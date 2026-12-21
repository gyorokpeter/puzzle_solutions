d14p1:{(sum sum differ each x,\:" ")+sum sum differ each flip[x],\:" "};
.d14.mkedge:{a:{f:enlist count[first x]#".";f,x,f}".",/:x,\:".";
    rl:{(-1_/:x),''1_/:x}a,reverse each a;
    rlc:raze rl@'where each(<>)./:/:rl;
    tb:{(-1_/:x),''1_/:x}{x,reverse each x}flip a;
    tbc:raze tb@'where each(<>)./:/:tb;
    edge:0!asc{2!(flip`s`t!flip key x),'([]w:value x)}count each group rlc,tbc;
    edge};
.d14.spancnt:{[edge;forest]
    span:0#edge;
    while[count edge;
        nxt:first edge;
        t1:where forest=forest nxt`s;
        t2:where forest=forest nxt`t;
        edge:delete from edge where all each(s,'t)in\:(t1,t2);
        if[not t1~t2;span,:enlist nxt];
        forest[t2]:forest nxt`s;
    ];
    exec sum w from span};
d14p2:{edge:.d14.mkedge x;
    forest:{x!til count x}exec distinct (s,t) from edge;
    .d14.spancnt[edge;forest]};
d14p3:{edge:.d14.mkedge x;
    neighbor:value"."_exec ((1#s),t) by s from edge;
    init:distinct{$[count x[0]inter x[1];enlist distinct raze x;x]}each raze{x(;)/:\:x}neighbor;
    forest:{x!til count x}exec distinct (s,t) from edge;
    forests:{@[;;:;]/[x;y;-1-til count y]}[forest]each init;
    min .d14.spancnt[edge]each forests};

forest:forests 0

/
x:"\n"vs"AAAEEEFFFF\nAADDDDDGFF\nBACDDIGGFF\nBABBIIIGGH\nBBBBIIIIHH";
x2:();
x2,:enlist"IIIIIILOHHHHHHHHGGGGGQSRRRRKKK";
x2,:enlist"IIIIIILOOHHHHHHGGXGGGQSRRRRKKK";
x2,:enlist"PPPPILLLOOOODDHBGGGGGQSSRRRKKK";
x2,:enlist"PPZPLLLLFFOODDBBBBGGQQQSSRKKKK";
x2,:enlist"PPPPLLLLFFFONDDDBBMGGQQSSKKJJJ";
x2,:enlist"PPPCCCCCCFFONNDDMMMGQQQSSSKJJJ";
x2,:enlist"PCCCCCCCCFFNNDDDDMAAQQQSSSKKJJ";
x2,:enlist"PPCCECCCFFNNNNDADMAATQTTSSSJJJ";
x2,:enlist"PPEEEEECCFFNNAAAMMATTTTTSTSSSJ";
x2,:enlist"PPEEEEEEEFFNNNAAAAAATTTTTTSSJJ";

d14p1 x //67
d14p2 x //12
d14p2 x2    //63
d14p3 x //0
d14p3 x2    //21

d14p1 read0`:everybody_codes_e2026_q14_p1.txt
d14p2 read0`:everybody_codes_e2026_q14_p2.txt
d14p3 read0`:everybody_codes_e2026_q14_p3.txt   //"NO EASTER EGG FOR THIS PART"? really?
