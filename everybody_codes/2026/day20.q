.d20.segc:("0123456789A+-= "!6 2 5 5 4 5 6 3 7 6 6 2 1 2 0);
d20p1:{num:"J"$/:/:x[;0 4 8 12];
    op:("+-"!(+;-))x[;2 10];
    good:(op[;0].'num[;0 1])=op[;1].'num[;2 3];
    sum sum .d20.segc x where good};
.d20.b11:"0123456789A"!til 11;
d20p2:{a:" "vs/:x;
    num:11 sv/:/:.d20.b11 a[;0 2 4 6];
    op:("+-"!(+;-))a[;1 5;0];
    good:(op[;0].'num[;0 1])=op[;1].'num[;2 3];
    .d20.b11?11 vs sum sum sum each/:.d20.segc a where good};
.d20.segs:enlist["0"]!enlist 1110111b;
.d20.segs["1"]:0010010b;
.d20.segs["2"]:1011101b;
.d20.segs["3"]:1011011b;
.d20.segs["4"]:0111010b;
.d20.segs["5"]:1101011b;
.d20.segs["6"]:1101111b;
.d20.segs["7"]:1010010b;
.d20.segs["8"]:1111111b;
.d20.segs["9"]:1111011b;
.d20.segs["A"]:1111110b;
.d20.segs["+"]:enlist 1b;
.d20.segs["-"]:enlist 0b;
d20p3:{a:" "vs/:x;
    num:11 sv/:/:.d20.b11 a[;0 2 4 6];
    op:("+-"!(+;-))a[;1 5;0];
    good:(op[;0].'num[;0 1])=op[;1].'num[;2 3];
    b1:a where good;b2:a where not good;
    g3:{enc:raze raze .d20.segs x[0 2 4 6 1 5];
        s:where enc;
        t:where not enc;
        encs:@[enc;;:;01b]each s cross t;
        encs2:.d20.segs?({x,1+last x}(7*til 1+4*count first x))cut/:encs;
        encs3:encs2 where not" "in/:encs2;
        encs4:(count[first x]*til 5)cut/:encs3;
        nums:11 sv/:/:.d20.b11 encs4[;til 4];
        ops:("+-"!(+;-))encs4[;4];
        any (ops[;0].'nums[;0 1])=(ops[;1].'nums[;2 3])}each b2;
    b3:b2 where g3;
    .d20.b11?11 vs sum sum sum each/:.d20.segc b1,b3};

/
x:"\n"vs"5 - 4 = 9 - 8\n2 + 1 = 3 + 0\n6 + 7 = 4 + 9\n1 + 2 = 3 + 4";
x2:"\n"vs"10 + 2A = 13 + 27\n98 - 54 = 76 - 32\n10 + 12 = 30 - 9\n20 - 10 = 5 + 5";
x3:"\n"vs"1 + 1 = 5 - 1\n1 + 1 = 3 - 3\n0 - 1 = 1 + 7\n1 + 1 = 1 - 6\n1 + 1 = 2 - 1";
x3,:"\n"vs"1 + 1 = 5 + 7\n1 + 4 = 9 - 9\n1 + 1 = 2 + 9\n1 + 1 = 1 + 2";
x4:"\n"vs"4469 - 5934 = 1631 - 2AA7\n8471 - 2276 = 4510 + 2736\nA767 - 6104 = 1825 + 2538";
x4,:"\n"vs"9961 + 1140 = 5963 + 2974\n9188 - 406A = 3598 + 1533\n96A6 - 1606 = 4676 - 3524";
x4,:"\n"vs"9114 - 15A2 = 5258 + 2371\n7023 - 2209 = 1433 + 3436\n921A - 2696 = 2A91 + 3688";
x4,:"\n"vs"8492 - 2055 = 4186 + 3260\n1234 + 4567 = 8901 + 2345";

d20p1 x //75
d20p2 x2    //"101"
d20p3 x3    //"125"
d20p3 x4    //"693"

d20p1 read0`:everybody_codes_e2026_q20_p1.txt
d20p2 read0`:everybody_codes_e2026_q20_p2.txt
d20p3 read0`:everybody_codes_e2026_q20_p3.txt
