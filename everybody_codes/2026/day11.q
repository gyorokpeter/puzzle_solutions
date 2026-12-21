.d11.plen:{[p;s]
    plen:(p;p)#1000000;
    plen:.[;;:;1]/[plen;s];
    plen:.[;;:;0]/[plen;{x,'x}til p];
    plen:{[plen;k]plen and plen[k]+/:plen[;k]}/[plen;til p];
    sum sum plen};
d11p1:{p:"J"$last": "vs first x;
    a:p*({x*x-1}p div 2)+(1-p mod 2)*p div 2;
    s0:-1+"J"$" "vs/:2_x;
    s:(({(x,'x+1),x,'x-1}til p)mod p),s0,reverse each s0;
    b:.d11.plen[p;s];
    a-b};
d11p2:{p:"J"$last": "vs first x;
    s0:-1+"J"$" "vs/:2_x;
    s:(({raze x,/:'x+\:-3 -2 -1 1 2 3}til p)mod p);
    a:.d11.plen[p;s];
    s1:s,s0,reverse each s0;
    ns:(distinct asc each {(x cross x)except x,'x}til[p])except s1;
    b:min .d11.plen[p]each s1,/:{(x;reverse x)}each ns;
    a-b};
d11p3:{p:"J"$last": "vs first x;
    s0:-1+"J"$" "vs/:2_x;
    s:(({raze x,/:'x+\:-3 -2 -1 1 2 3}til p)mod p);
    a:.d11.plen[p;s];
    s1:s,s0,reverse each s0;
    space:p div 8;
    stone:til[space]+\:til[8]*space;
    pairs:{if[0=count x;:enlist()];raze(enlist each first[x],/:1_x),/:'
        .z.s each(1_x)_/:til count[x]-1}til 8;
    pairs:pairs,'reverse each/:pairs;
    ns:s1,/:raze stone@\:pairs;
    b:min .d11.plen[p]each ns;
    a-b};

/
x:"\n"vs"portals: 10\n\n5 10\n2 7";
x2:"\n"vs"portals: 32\n\n1 10\n20 30\n15 29\n13 10";
x3:"\n"vs"portals: 64\n\n1 40\n3 35\n5 42\n7 50";

d11p1 x //60
d11p2 x //6
d11p3 x2    //854
d11p3 x3    //9634

d11p1 read0`:everybody_codes_e2026_q11_p1.txt
d11p2 read0`:everybody_codes_e2026_q11_p2.txt
d11p3 read0`:everybody_codes_e2026_q11_p3.txt
