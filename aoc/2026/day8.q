d8p1:{(s;p;l):"*JJ"$last each": "vs/:x;
    i:1;
    while[count[s]<p+l;
        s,:reverse(i-1;i)sublist s;
        i+:1;
    ];
    (p-1;l)sublist s};
d8p2:{(s;p;l):"*JJ"$last each": "vs/:x;
    off:100000000000000;
    s0:count s;
    ps:(off+p-1)+til l;
    while[any ps>=s0;
        step:floor(0.5+sqrt[(2*ps)+0.25-2*s0]);
        stpoff:step-ps-s0+(step*step-1)div 2;
        ps:?[ps<s0;ps;(step-2)+stpoff];
    ];
    s ps};

/
x:"\n"vs"Seed: abcde\nPassword start: 60\nPassword length: 8";

d8p1 x  //"dceacbed"
d8p2 x  //"edebcaac"
