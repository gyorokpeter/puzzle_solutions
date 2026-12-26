d11p1:{a:" "vs/:x;
    f:{[acc;ins]
        if[ins[5]~"if";
            if[not(("<>"!(<;>))ins[7;0])[acc;"J"$ins 8];:acc]];
        $[ins[3]~enlist"-";("J"$ins 2)-acc;acc+"J"$ins 4]};
    f/[2026;a]};
d11p2:{a:reverse" "vs/:x;
    f:{[accs;ins]
        pre:asc each$[ins[3]~enlist"-";("J"$ins 2)-accs;accs-"J"$ins 4];
        if[not ins[5]~"if";:pre];
        cndop:ins[7;0];
        cndv:"J"$ins 8;
        filt:{[cndop;cndv;true;intv]
            $[(cndop="<")and true;
                $[intv[1]<cndv;enlist intv;intv[0]>=cndv;();enlist intv[0],cndv-1];
            (cndop="<")and not true;
                $[intv[0]>=cndv;enlist intv;intv[1]<cndv;();enlist cndv,intv 1];
            (cndop=">")and true;
                $[intv[0]>cndv;enlist intv;intv[1]<=cndv;();enlist (cndv+1),intv 1];
            (cndop=">")and not true;
                $[intv[1]<=cndv;enlist intv;intv[0]>cndv;();enlist intv[0],cndv];
            '`nyi]};
        pre:raze filt[cndop;cndv;1b]each pre;
        accs:raze filt[cndop;cndv;0b]each accs;
        intvs:asc 0 1+/:pre,accs;
        intvs:0 -1+/:{[intvs]merges:where(-1_intvs[;1])>=1_intvs[;0];
            if[0=count merges;:intvs];
            merge:first merges;
            (merge#intvs),enlist[intvs[merge;0],max intvs[merge+0 1;1]],(merge+2)_intvs
            }/[intvs];
        intvs};
    sum{1+x[;1]-x[;0]}f/[enlist 2026 2026;a]};

/
x:();
x,:enlist"acc = acc + 48 if acc < 460";
x,:enlist"acc = 1538 - acc";
x,:enlist"acc = 2109 - acc if acc > 1055";
x,:enlist"acc = acc + 513";
x,:enlist"acc = acc + -8 if acc > 1554";
x,:enlist"acc = 3937 - acc";
x,:enlist"acc = 4773 - acc if acc > 2385";
x,:enlist"acc = acc + 1 if acc > 2380";
x,:enlist"acc = 4765 - acc if acc < 2382";
x,:enlist"acc = acc + -1 if acc < 2384";
x,:enlist"acc = 4769 - acc if acc < 2385";
x,:enlist"acc = acc + -359";

d11p1 x //3545
d11p2 x //40
