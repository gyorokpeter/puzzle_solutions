# Breakdown

## Part 1
Example input:
```q
x:()
x,:enlist"A is at 10606,13707"
x,:enlist"B is +17,-161 from A"
x,:enlist"C is -91,+60 from D"
x,:enlist"E is at 10379,13888"
x,:enlist"G is +0,-0 from H"
x,:enlist"SHOVEL is between F and C"
x,:enlist"F is at 9960,13817"
x,:enlist"D is between E and B"
```
As a failed experiment to make a generic solution for both parts, the actual solution logic is in a
separate function called `d7` that takes the goal (`SHOVEL` for part 1) as a parameter along with
the input.
```q
q)goal:`SHOVEL

    d7:{[goal;x] ... };
```
We split the input on spaces:
```q
q)a:" "vs/:x
q)a
(,"A";"is";"at";"10606,13707")
(,"B";"is";"+17,-161";"from";,"A")
(,"C";"is";"-91,+60";"from";,"D")
(,"E";"is";"at";"10379,13888")
(,"G";"is";"+0,-0";"from";,"H")
("SHOVEL";"is";"between";,"F";"and";,"C")
(,"F";"is";"at";"9960,13817")
(,"D";"is";"between";,"E";"and";,"B")
```
We find the rules for fixed objects by looking at the instructions where the element at index 2 is
`"at"`. We convert the object name to a symbol and the location as integers (after splitting on
commas):
```q
q)obj:{(`$x[;0])!"J"$","vs/:x[;3]}a where a[;2]~\:"at"
q)obj
A| 10606 13707
E| 10379 13888
F| 9960  13817
```
We find the relative rules by looking at the instructions where the element at index 3 is `"from"`.
We put them into a table, convert the two object names to symbols and the difference to integers
(the `"J"$` cast fortunately disregards the `+` signs so we don't have to remove them):
```q
q)rel:{([]s:`$x[;4];t:`$x[;0];diff:"J"$","vs/:x[;2])}a where a[;3]~\:"from"
q)rel
s t diff
------------
A B 17  -161
D C -91 60
H G 0   0
```
We find the "between" rules and convert them in a similar manner:
```q
q)btw:{([]s:`$x[;3];t:`$x[;5];p:`$x[;0])}a where a[;2]~\:"between"
q)btw
s t p
----------
F C SHOVEL
E B D
```
We perform an iteration until the goal is in the known object map:
```q
    while[not goal in key obj;
        ...
    ];
```
In the iteration, we apply the various rules by checking if we know the position of one of the
objects in the rule but not the other. We fill in the coordinates of the unknown object.

For a relative rule, this needs two checks, one when we know the location of `s` but not `t`, and
one when we know `t` but not `s`. In the latter case, the difference must be negated.
```q
    if[count nxt:select from rel where s in key obj,not t in key obj;
        obj,:exec t!obj[s]+diff from nxt];
    if[count nxt:select from rel where t in key obj,not s in key obj;
        obj,:exec s!obj[t]-diff from nxt];

q)obj
A| 10606 13707
E| 10379 13888
F| 9960  13817
B| 10623 13546
```
For a between rule, we do three checks, since any of the three components of the between rule may be
missing. If the middle is missing, we average the positions of the two ends to find the position of
the middle object. If one of the ends is missing, we multiply the coordinates of the middle object
by 2 and subtract the object that we know so we get the missing one.
```q
    if[count nxt:select from btw where s in key obj,t in key obj,not p in key obj;
        obj,:exec p!(obj[s]+obj[t])div 2 from nxt];
    if[count nxt:select from btw where s in key obj,p in key obj,not t in key obj;
        obj,:exec t!(2*obj p)-obj s from nxt];
    if[count nxt:select from btw where p in key obj,t in key obj,not s in key obj;
        obj,:exec s!(2*obj p)-obj t from nxt];

q)obj
A| 10606 13707
E| 10379 13888
F| 9960  13817
B| 10623 13546
D| 10501 13717
```
The code for the iteration ends here. After the iteration, we have the coordinates for the goal in
the `obj` variable:
```q
q)obj
A     | 10606 13707
E     | 10379 13888
F     | 9960  13817
B     | 10623 13546
D     | 10501 13717
C     | 10410 13777
SHOVEL| 10185 13797
```
The answer must be returned by concatenating the stringified coordinates with a comma:
```q
q)","sv string obj goal
"10185,13797"
```

## Part 2
No example provided for this part.
```q
q)md5 raze x
0x5b5d9fa0d8f5f32f394f3fed82301c67
```
Because the inputs are copyrighted, I cannot include them in this breakdown.

The method of part 1 won't find the `X` because it will stall before being able to map all of the
objects. At first, it seemed that it might be possible to process multiple rules at the same time
(e.g. if we don't know the positions of `A` and `B` but we have two rules that both reference `A`
and `B`, we might be able to deduce info on other objects that appear in those rules) but this
didn't work out. Eventually I gave up and checked the AoC discord. At that point, the only general
solutions were done using z3 or by Gaussian elimination. Since there is no official wrapper for z3
as of this writing, the only feasible solution was to use Gaussian elimination.

We generate the tables for the rules as in part 1:
```q
q)a:" "vs/:x
q)obj:{(`$x[;0])!"J"$","vs/:x[;3]}a where a[;2]~\:"at"
q)rel:{([]s:`$x[;4];t:`$x[;0];diff:"J"$","vs/:x[;2])}a where a[;3]~\:"from"
q)btw:{([]s:`$x[;3];t:`$x[;5];p:`$x[;0])}a where a[;2]~\:"between"
q)obj
FRDH  | 9915  14318
FR    | 10490 12879
PHK   | 15394 14579
CMQRN | 13894 15197
DGCNCK| 13797 15213
..
q)rel
s      t      diff
-----------------------
KDWFSJ B      -86  95
CNH    WJG    104  -254
PTVT   THNFF  -252 29
QTSDDB TCMJM  119  231
MQCNQC SHV    143  -36
..
q)btw
s      t      p
--------------------
HVVBM  QDTF   X
JRTR   DFTCQ  MCDW
HKDG   TJRQ   WQNF
VKKRPW PRDT   TVJ
BGV    FFVCSK NPJTG
..
```
We generate a list of all of the objects by extracting the object names from the rules and taking
the distinct list of joining them together. A trick is to put `X` at the end (although in my input
it was already the last one alphabetically, I added code to explicitly put it there), which will
make sure that this is will be the last variable that is normalized by the Gaussian elimination, so
we can directly read out its value without having to substitute variables backwards.
```q
q)allobj:asc distinct key[obj],(exec (s,t,p)from btw),exec(s,t) from rel
q)allobj:(allobj except`X),`X
q)allobj
`B`BB`BBMRP`BBMTQ`BBNB`BBNNPH`BBRR`BBS`BCHBJB`BDV`BFSQG`BFT`BGF`BGJCF`BGM`BGMM`BGPW`BGV`BH`BHKR`BH..
q)-5#allobj
`WVWVQ`WWH`WWPV`WWWJ`X
```
We store the equations as a sparse matrix, represented by a table with a field for row, column and
value. There are two columns for the right side, one for each coordinate.

We generate equations for the known objects. These have one variable with the coefficient of 1 plus
the values for the two coordinates:
```q
q)([]r:til count obj;c:(allobj?key obj),\:0 1+count allobj;v:1,/:value obj)
r  c           v
----------------------------
0  192 907 908 1 9915  14318
1  191 907 908 1 10490 12879
2  533 907 908 1 15394 14579
3  69  907 908 1 13894 15197
4  107 907 908 1 13797 15213
..
q)eqns1:ungroup([]r:til count obj;c:(allobj?key obj),\:0 1+count allobj;v:1,/:value obj)
q)eqns1
r c   v
-----------
0 192 1
0 907 9915
0 908 14318
1 191 1
1 907 10490
1 908 12879
..
```
We generate the equations for the relative rules. These are in the form `y=x+diff`, which we
rearrange as `x-y=diff`:
```q
q)ungroup select r:i+count obj, c:(((allobj?s),'allobj?t),\:0 1+count allobj),v:(-1 1,/:diff) from rel
r   c               v
----------------------------------
115 381 0   907 908 -1 1 -86  95
116 70  871 907 908 -1 1 104  -254
117 563 756 907 908 -1 1 -252 29
118 620 743 907 908 -1 1 119  231
119 458 696 907 908 -1 1 143  -36
..
q)eqns2:ungroup ungroup select r:i+count obj, c:(((allobj?s),'allobj?t),\:0 1+count allobj),v:(-1 1,/:diff) from rel
q)eqns2
r   c   v
------------
115 381 -1
115 0   1
115 907 -86
115 908 95
116 70  -1
116 871 1
116 907 104
116 908 -254
..
```
(The double `ungroup` is due to a quirk of how q generates tables as a result to a `select` query.
For some reason, the whole result ends up being packed into a single row, although with the correct
content. The first ungroup undoes this and returns the proper table. The second one is there because
we need to split up the four different values in the equation into separate rows.)

We generate the equations for the between rules. These are in the form `(x+y)%2=z`, which we
rearrange as `2*z-x-y=0`:
```q
q)ungroup select r:i+count[obj]+count[rel],c:((allobj?s),'(allobj?t),'allobj?p),v:count[i]#enlist -1 -1 2 from btw
r   c           v
-----------------------
453 308 582 906 -1 -1 2
454 356 105 425 -1 -1 2
455 281 759 888 -1 -1 2
456 819 553 790 -1 -1 2
457 17  168 504 -1 -1 2
..
q)eqns3:ungroup ungroup select r:i+count[obj]+count[rel],c:((allobj?s),'(allobj?t),'allobj?p),v:count[i]#enlist -1 -1 2 from btw
q)eqns3
r   c   v
----------
453 308 -1
453 582 -1
453 906 2
454 356 -1
454 105 -1
454 425 2
..
```
We join the three equation tables together and convert the `v` column to float for consistency (it
might have been necessary to represent rational numbers to avoid float rounding errors, but this
wasn't necessary):
```q
q)eqns:update`float$v from 2!eqns1,eqns2,eqns3
q)eqns
r c  | v
-----| -----
0 192| 1
0 907| 9915
0 908| 14318
1 191| 1
1 907| 10490
1 908| 12879
..
q)count eqns
2741
```
We initialize a row and column index to walk through the matrix:
```q
q)rind:0;cind:0
```
We iterate until we reach the end of the object list with the column index:
```q
    while[cind<count allobj;
        ...
    ];
```
In the iteration, we first extract any coefficients in the column indicated by the column index, but
only in rows starting from the row index:
```q
q)ci:select from eqns where c=cind,r>=rind
q)ci
r   c| v
-----| --
115 0| 1
592 0| -1
```
We check if there are any coefficients that we found. If not, we skip the entire remaining logic of
the iteration. However, at the end we increment the column index in any case:
```q
    if[count ci;
        ...
    ];
    cind+:1;
```
If we find any coefficients, the first step is to swap one of the rows with a found index to the
position indicated by the row index. We extract the row number of the first such coefficient:
```q
q)toprow:exec first r from ci
q)toprow
115
```
To perform the swap, we map the row number of each cell in the source and target rows using a
mapping that maps each row number to the opposite one:
```q
q)eqns:update r:((rind;toprow)!(toprow;rind))r from eqns where r in (rind,toprow)
q)eqns
r   c  | v
-------| -----
115 192| 1
115 907| 9915
115 908| 14318
1   191| 1
1   907| 10490
1   908| 12879
..
q)select from eqns where r=0
r c  | v
-----| ---
0 381| -1
0 0  | 1
0 907| -86
0 908| 95
```
We find the row numbers of every other row that we found:
```q
q)rows:(exec r from ci)except toprow
q)rows
,592
```
The remaining part of the iteration is to eliminate these rows one by one, by subtracting multiples
of the main row (the one that was just swapped into the row index position) such that the
coefficient under the column index is zero. We do this in a sub-iteration, after which we increment
the row index.
```q
    while[count rows;
        ...
    ];
    rind+:1;
```
In the sub-iteration, we first extract the first row that needs to be eliminated:
```q
q)row:first rows
q)row
592
```
We find the multiplier that we need to apply during the subtraction by dividing the coefficients in
the current column:
```q
q)dv:eqns[(row;cind);`v]%eqns[(rind;cind);`v]
q)dv
-1f
```
We multiply the coefficients in the current row by the multiplier and create a temporary table where
the row number is changed to the row being eliminated:
```q
q)rmult:dv*update r:row from select from eqns where r=rind
q)rmult
r   c  | v
-------| ---
592 381| 1
592 0  | -1
592 907| 86
592 908| -95
```
The actual elimination can then be done by subtracting this temporary table from the real equations
table:
```q
q)select from eqns where r=592
r   c  | v
-------| --
592 401| -1
592 0  | -1
592 424| 2
q)select from eqns-rmult where r=592
r   c  | v
-------| ---
592 401| -1
592 0  | 0
592 424| 2
592 381| -1
592 907| -86
592 908| 95
```
The elimination leaves zero values in the table, so we delete those:
```q
q)eqns:`r`c xasc delete from eqns-rmult where 0=v
q)select from eqns where r=592
r   c  | v
-------| ---
592 381| -1
592 401| -1
592 424| 2
592 907| -86
592 908| 95
```
We remove the first element from the list of rows to be eliminated:
```q
q)rows:1_rows
q)rows
`long$()
```
The code for the sub-iteration ends here, and with the increments of the row and column indices, the
main iteration does as well. After the iteration, we have the matrix of coefficients in upper
echelon form:
```q
q)eqns
r c  | v
-----| -----
0 0  | 1
0 381| -1
0 907| -86
0 908| 95
1 1  | 1
1 738| -1
1 907| 153
1 908| 351
..
```
Because of the trick to put `X` a the last variable, it is now possible to read out the solution by
looking at the last row of the matrix:
```q
q)select from eqns where r=max r
r   c  | v
-------| -----
800 906| 2
800 907| 28518
800 908| 28472
```
We divide the right sides of the equation by the coefficient, then stringify the numbers and join
them with a comma:
```q
q)exec v[1 2]%v[0] from eqns where r=max r
14259 14236f
q)","sv string exec v[1 2]%v[0] from eqns where r=max r
"14259,14236"
```
