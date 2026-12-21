gcd:{if[null x;'"domain"];$[x<0;.z.s[neg x;y];x=y;x;x>y;.z.s[y;x];x=0;y;.z.s[x;y mod x]]};
lcm:{(x*y)div gcd[x;y]};

d13p1:{stops:"J"$":"vs last" "vs x 0;
    circsize:lcm/[stops];
    stepsize:circsize div stops;
    dir:((("CW";"CCW")!1 -1)":"vs last" "vs x 1);
    speed:stepsize*dir;
    start:stepsize*"J"$":"vs last" "vs x 2;
    moves:"J"$":"vs last" "vs x 3;
    times:0,asc moves;
    timeline:select t0:-1_t,t1:1_t,spd:{y[where x=z]:0;y}[moves]\[speed;-1_t] from([]t:0,asc moves);
    timeline:update pos:-1_sums (enlist[start],spd*t1-t0) from timeline;
    erahits:{[c;x]
        relpos:x[`pos;1 2 0]-x[`pos;0 1 2];
        relspeed:x[`spd;1 2 0]-x[`spd;0 1 2];
        hits:{[c;t0;t1;st;sp]if[sp=0;:0];b:(st+(t0,t1)*sp)%c;b2:asc b;b3:(ceiling,floor)@'b2;
            (1+b3[1]-b3[0])-b[0]=ceiling b[0]};
        hits[c;0;x[`t1]-x[`t0]]'[relpos;relspeed]}[circsize];
    sum sum erahits each timeline};
d13p2:{sum d13p1 each(where 0=count each enlist[""],x)cut x};

/
x:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 2:4:8\nmove 9:7:4";
x2:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 1:2:2\nmove 10:12:15";
x3:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 1:2:2\nmove 10:12:20";
x4:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 2:4:8\nmove 9:7:4\n";
x4,:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 1:2:2\nmove 10:12:15\n";
x4,:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 1:2:2\nmove 10:12:20";

d13p1 x //5
d13p1 x2    //7
d13p1 x3    //9
d13p2 x4    //21
d13p2 read0`$"2ac5e77a-cc42-4964-8278-573e9363a80e.txt" //135370
d13p2 read0`$"f7871274-5b8a-4278-bedf-30453ddd0e08.txt" //984329851511

d13p1 read0`:everybody_codes_e2026_q13_p1.txt
d13p2 read0`:everybody_codes_e2026_q13_p2.txt
d13p2 read0`:everybody_codes_e2026_q13_p3.txt
