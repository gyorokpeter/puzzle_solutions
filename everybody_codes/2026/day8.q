d8:{[a]b:(("J"$/:/:a)except\:0N)except enlist`long$();
    sum first each{(x[0]+x[1]<y;-1+y or x 1)}/[0 0;]each b};
d8p1:{f:til[count x]#\:".";
    d8 flip reverse[f],'x,'f};
d8p2:{f:til[count x]#\:".";
    sum d8 each(
    flip reverse[f],'x,'f;
    flip f,'x,'reverse f;
    reverse each x;
    flip reverse reverse[f],'x,'f;
    flip reverse f,'x,'reverse f;
    x)};
d8p3:{en:"J"$/:/:x;
    f0:enlist 0N 0N;
    f:til[count x]#\:f0;
    a:?[;;count[first x]#f0]'[x<>".";til[count x],/:\:til count first x];
    cs0:(flip reverse[f],'a,'f;
        flip f,'a,'reverse f;
        reverse each a;
        flip reverse reverse[f],'a,'f;
        flip reverse f,'a,'reverse f;
        a)except\:\:f0;
    cs:@[cs0;0 1 3 4;except[;enlist()]];
    i:0;
    te:0;wr:0;
    while[wr<100000;
        gr:({$[y>0;(x[0],x[1]<y;-1+y or x 1);(x[0],0b;-1+x 1)]}/[(();0);]each en ./:/:cs i)[;0];
        cgr:raze cs[i]@'where each gr;
        te+:count cgr;
        en:.[;;+;1]/[en;cgr];
        wr+:sum sum 10=en;
        en:en-13*en=10;
        en+:en within -3 0;
        i:(i+1)mod count cs;
    ];
    te};

/
x:();
x,:enlist"....1.9.6.1.7....";
x,:enlist"...9.2.3.3.8.1...";
x,:enlist"..7.8.3.5.1.4.3..";
x,:enlist".4.6.7.4.1.1.8.9.";
x,:enlist"4.5.3.6.5.8.9.4.9";
x,:enlist".9.5.1.5.6.2.8.9.";
x,:enlist"..7.7.6.4.6.2.4..";
x,:enlist"...9.3.8.3.8.4...";
x,:enlist"....1.6.6.2.8....";

d8p1 x  //32
d8p2 x  //187
d8p3 x  //899889

d8p1 read0`:everybody_codes_e2026_q08_p1.txt
d8p2 read0`:everybody_codes_e2026_q08_p2.txt
d8p3 read0`:everybody_codes_e2026_q08_p3.txt
