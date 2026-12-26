d12:{a:4 cut{1_/:(where 0=count each x)cut x}enlist[""],x;
    id:a[;0;0;6];
    rm:a[;1];
    mm:a[;2];
    mlink:{[map]
        start:raze til[count map],/:'where each map=".";
        start:(start where start[;0]=0),(start where start[;1]=0),(start where start[;0]=count[map]-1),start where start[;1]=count[first map]-1;
        queue:([]orig:"ULDR";pos:start;ppos:count[start]#enlist 0N 0N);
        links:();
        step:0;
        while[count queue;
            if[step;if[count done:select from queue where pos in\:start;
                links,:exec(;;)'[orig;"ULDR"start?pos;step] from done]];
            step+:1;
            nxts:update npos+pos from raze queue,/:\:([]npos:(-1 0;0 1;1 0;0 -1));
            nxts:select from nxts where not npos~'ppos;
            nxts:select from nxts where "."=map ./:npos;
            queue:select distinct orig,pos:npos,ppos:pos from nxts;
        ];
        links};
    mlinks:id!mlink each mm;
    rlink:{[olinks;map]
        start:(til[count map],\:0,"L"),(0,/:til[count map 0],\:"U"),
            (til[count map],\:(count[map 0]-1),"R"),(count[map]-1),/:til[count map],\:"D";
        links:([]s:();t:();d:0);
        visited:([]orig:();pos:());
        queue:([]orig:start;pos:start;d:0);
        while[count queue;
            nxts:select from queue where d=min d;
            visited,:select orig,pos from nxts;
            queue:delete from queue where d=min d;
            if[count done:select from nxts where pos in start,d>0;
                links,:select s:orig,t:pos,d from done];
            nxts1:raze{x,/:([]npos:y)}'[nxts;exec olinks map ./:pos[;0 1] from nxts];
            if[count nxts1;
                nxts1:delete from nxts1 where pos[;2]<>npos[;0];
                nxts1:update npos:(pos[;0 1],'npos[;1]),d+npos[;2] from nxts1;
                nxts1:delete from nxts1 where ([]orig;pos:npos) in visited;
                nxts1:select orig,pos:npos,d from nxts1;
            ];
            nxts2:update npos:(pos[;0 1]+("URDL"!(-1 0;0 1;1 0;0 -1))pos[;2]) from nxts;
            nxts2:update npos:(npos,'("URDL"!"DLUR")pos[;2]),d+1 from nxts2;
            nxts2:delete from nxts2 where null map ./:npos[;0 1];
            nxts2:delete from nxts2 where ([]orig;pos:npos) in visited;
            nxts2:select orig,pos:npos,d from nxts2;
            queue:select from distinct queue,nxts1,nxts2 where d=(min;d)fby([]orig;pos);
        ];
        hmid:count[map 0]div 2;
        vmid:count[map]div 2;
        hend:count[map 0]-1;
        vend:count[map]-1;
        edges:"URDL"!((0;hmid;"U");(vmid;hend;"R");(vend;hmid;"D");(vmid;0;"L"));
        links2:exec (;;)'[edges?s;edges?t;d] from links;
        if[any null links2[;0],links2[;1];{'x}`nyi];
        links2};
    rlinks9:{[f;id;rm;x]0N!id!f[x]each rm}[rlink;id;rm]/[9;mlinks];
    {last first x where(x[;0]="L")and x[;1]="R"}rlinks9["T"]};

/
x:"\n"vs"Room \"T\":\n\n92tt9\n2929t\nTTt2T\nttt29\n99t9t\n\n##.##\n##..#\n..#..\n#...#\n##.##\n\n";
x,:"\n"vs"Room \"t\":\n\nt9tt9\n9t2tt\nt9t9t\ntt22t\n9tt29\n\n##.##\n##..#\n..#..\n#..##\n##.##\n\n";
x,:"\n"vs"Room \"9\":\n\n92229\nttt9t\nt2ttt\nt9t29\n9tt9t\n\n##.##\n###.#\n..#..\n#.###\n##.##\n\n";
x,:"\n"vs"Room \"2\":\n\n92299\n222t2\n222t2\n9t222\n29229\n\n##.##\n#..##\n..#..\n##..#\n##.##";

d12 x   //19472200
