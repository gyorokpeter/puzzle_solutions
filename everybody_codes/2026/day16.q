d16:{[part;x]
    a:x;
    step:0;
    while[1b;
        st:where differ a," ";
        gr2:group (-1_a[st],'(1_deltas st),0)[;0];
        mv:where 1<count each gr2;
        if[0=count mv;:step];
        mv1:first mv;
        start:st 1+first gr2 mv1;
        end:st 1+last gr2 mv1;
        step+:$[part=1;1;end-start];
        a:(start#a),reverse[start _end#a],end _a;
    ];
    };
d16p1:{d16[1;first x]};
d16p2:{d16[2;(10*count first x)#first x]};
d16b:{
    a:x;
    total:0;
    st:where differ a," ";
    st2:((a -1_st),'1_deltas st),enlist(" ";1);
    while[1<count st2;
        mv:st2[0;0];
        b:(where differ st2[;0]=mv)cut st2;
        swapCnt:{x and reverse x}til[count b];
        total+:sum swapCnt*sum each b[;;1];
        b:(2 cut b)[;1];
        swapCnt:(2 cut swapCnt)[;1];
        b:@[b;where 1=swapCnt mod 2;reverse];
        finalInd:iasc(count[b]-1)-swapCnt;
        b:raze b finalInd;
        b:(where differ b[;0])cut b;
        st2:{x,{x[;0;0],'sum each x[;;1]}[y]}/[();100000 cut b];
        .Q.gc[];
    ];
    total};
d16p3:{d16b[(100*count first x)#first x]};

/
x:enlist"RRGGBBGRRGGBBG";
x2:enlist"BBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGGBBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGG";
x3:enlist"RRYGYBYG";
x4:enlist"RRYGGYBBYG";

d16p1 x //3
d16p1 x2    //26
d16[2;first x2] //838
d16p2 x3    //1053
d16b[first x2]  //838
d16b[{(10*count x)#x}first x3]  //1053
d16p3 x4    //135154

d16p1 read0`:everybody_codes_e2026_q16_p1.txt
d16p2 read0`:everybody_codes_e2026_q16_p2.txt
d16p3 read0`:everybody_codes_e2026_q16_p3.txt
