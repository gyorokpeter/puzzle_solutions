d4p1:{t:"J"$(!)./:"S= "0:/:x;
    exec sum time*i+1 from`time xasc select sum time by id from t};
d4p2:{t:"J"$(!)./:"S= "0:/:x;
    exec sum time*i+1 from`c xdesc`time xasc select c:count i,sum time by id from t};
d4p3:{t:"J"$(!)./:"S= "0:/:x;
    t2:update sums time by id,quest from`part xasc t;
    t3:select id,score:0 or fills?[differ time;(50*part)-til count time;0N] by quest,part
        from`time xasc t2;
    exec sum score*fills?[differ score;i+1;0N] from desc select sum score by id from ungroup t3};

/
x:"\n"vs"id=1 quest=1 part=1 time=187\nid=3 quest=1 part=1 time=413";
x,:"\n"vs"id=5 quest=1 part=3 time=744\nid=2 quest=1 part=3 time=745";
x,:"\n"vs"id=4 quest=1 part=2 time=558\nid=1 quest=1 part=2 time=299";
x,:"\n"vs"id=1 quest=1 part=3 time=362\nid=4 quest=1 part=3 time=1268";
x,:"\n"vs"id=4 quest=1 part=1 time=457\nid=5 quest=1 part=1 time=257";
x,:"\n"vs"id=2 quest=1 part=1 time=192\nid=3 quest=1 part=3 time=1168";
x,:"\n"vs"id=5 quest=1 part=2 time=346\nid=3 quest=1 part=2 time=455";
x,:enlist"id=2 quest=1 part=2 time=562";

x2:"\n"vs"id=2 quest=1 part=1 time=100\nid=4 quest=2 part=1 time=150";
x2,:"\n"vs"id=1 quest=2 part=1 time=140\nid=1 quest=1 part=2 time=180";
x2,:"\n"vs"id=2 quest=2 part=1 time=130\nid=4 quest=1 part=1 time=110";
x2,:"\n"vs"id=1 quest=2 part=2 time=210\nid=2 quest=2 part=2 time=240";
x2,:"\n"vs"id=1 quest=2 part=3 time=330\nid=2 quest=1 part=2 time=170";
x2,:"\n"vs"id=3 quest=1 part=1 time=90\nid=4 quest=1 part=2 time=175";
x2,:"\n"vs"id=3 quest=2 part=1 time=120\nid=1 quest=1 part=1 time=120";
x2,:"\n"vs"id=3 quest=2 part=2 time=220\nid=2 quest=2 part=3 time=350";
x2,:"\n"vs"id=3 quest=1 part=2 time=160";

x3:"\n"vs"id=2 quest=1 part=1 time=90\nid=4 quest=2 part=1 time=150";
x3,:"\n"vs"id=1 quest=2 part=1 time=130\nid=1 quest=1 part=2 time=180";
x3,:"\n"vs"id=2 quest=2 part=1 time=130\nid=4 quest=1 part=1 time=110";
x3,:"\n"vs"id=1 quest=2 part=2 time=210\nid=2 quest=2 part=2 time=220";
x3,:"\n"vs"id=1 quest=2 part=3 time=330\nid=2 quest=1 part=2 time=170";
x3,:"\n"vs"id=3 quest=1 part=1 time=90\nid=4 quest=1 part=2 time=170";
x3,:"\n"vs"id=3 quest=2 part=1 time=120\nid=1 quest=1 part=1 time=120";
x3,:"\n"vs"id=3 quest=2 part=2 time=220\nid=2 quest=2 part=3 time=350";
x3,:enlist"id=3 quest=1 part=2 time=170";

d4p1 x  //27598
d4p2 x2 //6470
d4p3 x2 //2998
d4p3 x3 //3004
d4p3 read0`$":76e6c3ab-d140-42c9-aeb0-28010dbd6bbe.txt" //6232480

d4p1 read0`:everybody_codes_e2026_q04_p1.txt
d4p2 read0`:everybody_codes_e2026_q04_p2.txt
d4p3 read0`:everybody_codes_e2026_q04_p3.txt
