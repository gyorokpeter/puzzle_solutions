.d19.map:(0 0 0 0;0 1 4 5;0 4 2 7;0 5 7 3);
d19p1:{(m1;;m2):"KCMY"?(0,0 1+first where 0=count each x)cut x;
    prd 3#desc count each group raze .d19.map[m1]@''m2};
perms:{$[0=count x;enlist x;raze x,/:'.z.s each x except/:x]};
d19p2:{(m1a;;m2a):(0,0 1+first where 0=count each x)cut x;
    m1:"KCMY"?m1a;
    m2:-1+"J"$/:/:m2a;
    m2s:perms[til 4]@\:m2;
    max{prd 3#desc count each group raze x}each .d19.map[m1]@''/:m2s};
d19p3:{a:count each group raze x;
    prd(sum[a"CMY"]+0 1 2) div 3};

/
x:"\n"vs"CCCCC\nMMMMM\nYYYYY\nKKKKK\nCCMYY\n\nCMYKC\nCMYKC\nCMYKC\nCMYKC\nCMYKC";
x2:"\n"vs"CCCCC\nMMMMM\nYYYYY\nKKKKK\nCCMYY\n\n14231\n14231\n14231\n14231\n14231";
x3:"\n"vs"CCMM\nYYKK";
x4:"\n"vs"CCCMMM\nCCMMYY\nCCCYKK\nCMMYYK";
x5:"\n"vs"CCCCYMMM\nCCMMMYYY\nCCCYYYMM\nMMCCCYYY\nYYYMMMCC\nCCYYMMKK\nMMYYCCKK\nYYYCCMMM";

d19p1 x //144
d19p2 x2    //180
d19p3 x3    //8
d19p3 x4    //343
d19p3 x5    //8000

d19p1 read0`:everybody_codes_e2026_q19_p1.txt
d19p2 read0`:everybody_codes_e2026_q19_p2.txt
d19p3 read0`:everybody_codes_e2026_q19_p3.txt
