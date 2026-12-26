.d5.getfn:{$[not null d:"J"$x;'[d+;10*];
    "*"=first x;("J"$1_x)*;
    "/"=first x;div[;("J"$1_x)];
    x like"*->*";[(a;b):first each"->"vs x;'["J"$;'[ssr[;a;b];string]]];
    x~"oct";'[10 sv;8 vs];
    x~"bksp";div[;10];
    '`nyi]};
d5p1:{a:-1_/:1_/:" "vs first x;
    fns:.d5.getfn each a;
    nums:();
    queue:enlist 0;
    do[3;
        queue:distinct[raze fns@\:/:queue]except nums;
        nums,:queue;
    ];
    sum nums};
d5p2:{a:-1_/:1_/:" "vs first x;
    fns:.d5.getfn each a;
    nums:();
    queue:enlist 0;
    while[count queue;
        nums,:queue;
        queue:distinct[raze fns@\:/:queue]except nums;
        queue:queue where queue<10000;
    ];
    sum nums};

/
x:enlist"[9] [*9] [/2] [1->9] [oct] [bksp]";

d5p1 x  //4268
d5p2 x  //35332647
