d6p1:{a:":"vs/:x;
    b:(`$a[;0])!`$","vs/:a[;1];
    c:{[b;x]asc distinct x,raze b x}[b]/[`NULL];
    count[c]-1};
d6p2:{a:":"vs/:x;
    b:exec k by v from ungroup([k:`$a[;0]]v:`$","vs/:a[;1]);
    c:{[b;x]asc distinct x,raze b x}[b]/[`NULL];
    count[c]-1};
d6p3:{a:":"vs/:x;
    b:ungroup([k:`$a[;0]]v:`$","vs/:a[;1]);
    ing:exec distinct (k,v) from b;
    nll:ing where ing like"NULL*";
    b2:exec k by v from b;
    c:{[b;x]asc distinct x,raze b x}[b2]/'[nll];
    sum 1<count each group raze[c]except nll};

/
x:"\n"vs"BRDS:FLWR,SLTT,YSTS\nFLWR:SLTT,YSTS\nSLTT:YSTS,MLKK,BTTR\nNULL:BRDS,FLWR,SLTT";
x,:"\n"vs"YSTS:BRDS,FLWR\nMLKK:SPCS,NULL\nHNYN:BRDS,FLWR,SLTT,YSTS";

x2:"\n"vs"BRDS:FLWR,SLTT,YSTS\nFLWR:SLTT,YSTS\nSLTT:YSTS,MLKK,BTTR\nNULL:BRDS,FLWR,SLTT";
x2,:"\n"vs"YSTS:BRDS,FLWR\nMLKK:SPCS,NULL\nHNYN:BRDS,FLWR,SLTT,YSTS";

x3:"\n"vs"MEAL:BRDS,CAKE,DOUG\nBRDS:DOUG,FLWR\nCAKE:DOUG,FLWR,NULLv2,NULLv3";
x3,:"\n"vs"DOUG:FLWR,YSTS,SLTT,NULLv1\nFLWR:BRDS,DOUG\nYSTS:SPCS\nSOUP:BRDS,CAKE,DOUG,FLWR";

d6p1 x  //7
d6p2 x2 //6
d6p3 x3 //3

d6p1 read0`:everybody_codes_e2026_q06_p1.txt
d6p2 read0`:everybody_codes_e2026_q06_p2.txt
d6p3 read0`:everybody_codes_e2026_q06_p3.txt
