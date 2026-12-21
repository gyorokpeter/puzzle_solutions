# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"5 - 4 = 9 - 8\n2 + 1 = 3 + 0\n6 + 7 = 4 + 9\n1 + 2 = 3 + 4"
```
We hardcode the segment counts for each digit and operator (including `A` for part 2 and 3):
```q
.d20.segc:("0123456789A+-= "!6 2 5 5 4 5 6 3 7 6 6 2 1 2 0)
```
We extract the numbers from the input lines, which are at fixed indices on each line:
```q
q)num:"J"$/:/:x[;0 4 8 12]
q)num
5 4 9 8
2 1 3 0
6 7 4 9
1 2 3 4
```
We also extract the operators, once again at fixed indices:
```q
q)op:("+-"!(+;-))x[;2 10]
q)op
- -
+ +
+ +
+ +
```
We find which solutions are good by applying the operator to its operands:
```q
q)op[;0].'num[;0 1]
1 3 13 3
q)op[;1].'num[;2 3]
1 3 13 7
q)good:(op[;0].'num[;0 1])=op[;1].'num[;2 3]
q)good
1110b
```
We filter the list of equations to the good ones, then apply the segment count map to the equations:
```q
q)x where good
"5 - 4 = 9 - 8"
"2 + 1 = 3 + 0"
"6 + 7 = 4 + 9"
q).d20.segc x where good
5 0 1 0 4 0 2 0 6 0 1 0 7
5 0 2 0 2 0 2 0 5 0 2 0 6
6 0 2 0 3 0 2 0 4 0 2 0 6
q)sum sum .d20.segc x where good
75
```

## Part 2
Example input:
```q
x:"\n"vs"10 + 2A = 13 + 27\n98 - 54 = 76 - 32\n10 + 12 = 30 - 9\n20 - 10 = 5 + 5"
```
We hardcode the mapping from the digits as characters to their integer values:
```q
q).d20.b11:"0123456789A"!til 11
```
Since the numbers may now contain multiple digits, we split the input lines on spaces, and we also
use the `.d20.b11` mapping to convert them instead of the usual `"J"$` conversion:
```q
q).d20.b11:"0123456789A"!til 11
q)a:" "vs/:x
q)a
"10" ,"+" "2A" ,"=" "13" ,"+" "27"
"98" ,"-" "54" ,"=" "76" ,"-" "32"
"10" ,"+" "12" ,"=" "30" ,"-" ,"9"
"20" ,"-" "10" ,"=" ,"5" ,"+" ,"5"
q)a[;0 2 4 6]
"10" "2A" "13" "27"
"98" "54" "76" "32"
"10" "12" "30" ,"9"
"20" "10" ,"5" ,"5"
q).d20.b11 a[;0 2 4 6]
1 0  2 10 1 3  2 7
9 8  5 4  7 6  3 2
1 0  1 2  3 0  ,9
2 0  1 0  ,5   ,5
```
We use the "base to integer" feature of `sv` to convert the base-11 numbers to integers:
```q
q)num:11 sv/:/:.d20.b11 a[;0 2 4 6]
q)num
11  32 14 29
107 59 83 35
11  13 33 9
22  11 5  5
```
The parsing of the operators and the checking of which equations are good are the same as in part 1:
```q
q)op:("+-"!(+;-))a[;1 5;0]
q)op
+ +
- -
+ -
- +
q)good:(op[;0].'num[;0 1])=op[;1].'num[;2 3]
q)good
1110b
```
When returning the result, there is an additional step to break apart the numbers to base 11 digits
and then use the `.d20.b11` mapping to convert them to their character representations. The return
value is a string to allow for `A` to appear in the result.
```q
q).d20.segc a where good
2 6 ,2 5 6 ,2 2 5 ,2 5 3
6 7 ,1 5 4 ,2 3 6 ,1 5 5
2 6 ,2 2 5 ,2 5 6 ,1 ,6
q)sum each/:.d20.segc a where good
8  2 11 2 7  2 8
13 1 9  2 9  1 10
8  2 7  2 11 1 6
q)sum sum sum each/:.d20.segc a where good
122
q)11 vs sum sum sum each/:.d20.segc a where good
1 0 1
q).d20.b11?11 vs sum sum sum each/:.d20.segc a where good
"101"
```

## Part 3
Example input:
```q
x:"\n"vs"1 + 1 = 5 - 1\n1 + 1 = 3 - 3\n0 - 1 = 1 + 7\n1 + 1 = 1 - 6\n1 + 1 = 2 - 1"
x,:"\n"vs"1 + 1 = 5 + 7\n1 + 4 = 9 - 9\n1 + 1 = 2 + 9\n1 + 1 = 1 + 2"
```
For this part, we need the actual layout of the segments of each digit. We represent digits as a
list of 7 booleans, going from top down and left to right. We also represent `+` as a single true
value and `-` as a single false value, which will be useful when moving segments within an equation.
```q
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
```
We find the good equations as in part 2. We split the list of equations into a good and a bad part.
```q
q)a:" "vs/:x
q)num:11 sv/:/:.d20.b11 a[;0 2 4 6]
q)op:("+-"!(+;-))a[;1 5;0]
q)good:(op[;0].'num[;0 1])=op[;1].'num[;2 3]
q)b1:a where good;b2:a where not good;
q)b1
q)b2
,"1" ,"+" ,"1" ,"=" ,"5" ,"-" ,"1"
,"1" ,"+" ,"1" ,"=" ,"3" ,"-" ,"3"
,"0" ,"-" ,"1" ,"=" ,"1" ,"+" ,"7"
,"1" ,"+" ,"1" ,"=" ,"1" ,"-" ,"6"
,"1" ,"+" ,"1" ,"=" ,"2" ,"-" ,"1"
,"1" ,"+" ,"1" ,"=" ,"5" ,"+" ,"7"
,"1" ,"+" ,"4" ,"=" ,"9" ,"-" ,"9"
,"1" ,"+" ,"1" ,"=" ,"2" ,"+" ,"9"
,"1" ,"+" ,"1" ,"=" ,"1" ,"+" ,"2"
```
We process each "not yet good" equation in a nested function.
```q
q)x:b2 0
q)x
,"1"
,"+"
,"1"
,"="
,"5"
,"-"
,"1"
```
In the nested function, we create a bit string encoding of the equation by taking the segments of
the numbers and the operators:
```q
q).d20.segs x[0 2 4 6 1 5]
0010010b
0010010b
1101011b
0010010b
,1b
,0b
q)enc:raze raze .d20.segs x[0 2 4 6 1 5]
q)enc
001001000100101101011001001010b
```
We cache the indices of both the true and false elements of the encoding:
```q
q)s:where enc
q)s
2 5 9 12 14 15 17 19 20 23 26 28
q)t:where not enc
q)t
0 1 3 4 6 7 8 10 11 13 16 18 21 22 24 25 27 29
```
We generate modified encodings by taking the cross product of the true and false lists, and flipping
the bits indicated by the positions in each pairing:
```q
q)encs:@[enc;;:;01b]each s cross t
q)encs
100001000100101101011001001010b
010001000100101101011001001010b
000101000100101101011001001010b
000011000100101101011001001010b
000001100100101101011001001010b
..
```
Some of these don't actually result in valid encodings of digits, so we break the encodings apart
and look up the segment layouts in the mapping:
```q
q)({x,1+last x}(7*til 1+4*count first x))cut/:encs
1000010b 0010010b 1101011b 0010010b ,1b ,0b
0100010b 0010010b 1101011b 0010010b ,1b ,0b
0001010b 0010010b 1101011b 0010010b ,1b ,0b
0000110b 0010010b 1101011b 0010010b ,1b ,0b
0000011b 0010010b 1101011b 0010010b ,1b ,0b
..
q)encs2:.d20.segs?({x,1+last x}(7*til 1+4*count first x))cut/:encs
q)encs2
" 151+-"
" 151+-"
" 151+-"
" 151+-"
" 151+-"
" 751+-"
..
```
We keep only those modified equations that don't contain a space (the null value from a failed
reverse lookup in the dictionary):
```q
q)encs3:encs2 where not" "in/:encs2
q)encs3
"1131+-"
"7151--"
"1751--"
"1191--"
"1161--"
"1157--"
"1151-+"
```
Since the decoded equations contain all the numbers smooshed together, we split them up such that
only the digits forming a single number are at the same level:
```q
q)encs4:(count[first x]*til 5)cut/:encs3
q)encs4
,"1" ,"1" ,"3" ,"1" "+-"
,"7" ,"1" ,"5" ,"1" "--"
,"1" ,"7" ,"5" ,"1" "--"
,"1" ,"1" ,"9" ,"1" "--"
,"1" ,"1" ,"6" ,"1" "--"
,"1" ,"1" ,"5" ,"7" "--"
,"1" ,"1" ,"5" ,"1" "-+"
```
From here, we can parse the digits and operations as before and figure out which equations are good:
```q
q)nums:11 sv/:/:.d20.b11 encs4[;til 4]
q)nums
1 1 3 1
7 1 5 1
1 7 5 1
1 1 9 1
1 1 6 1
1 1 5 7
1 1 5 1
q)ops:("+-"!(+;-))encs4[;4]
q)ops
+ -
- -
- -
- -
- -
- -
- +
q)(ops[;0].'nums[;0 1])=(ops[;1].'nums[;2 3])
1000000b
```
The return value from the nested function is a single boolean: whether there are any good equations
after trying all possible moves of a segment.
```q
q)any (ops[;0].'nums[;0 1])=(ops[;1].'nums[;2 3])
1b
```
We call the nested function on all of the "not yet good" equations:
```q
    g3:{ ... }each b2;

q)g3
111111110b
```
We can now filter the list to the equations that can be made good, join it with the equations that
were already good, and calculate the sum of the segment counts as in part 2:
```q
q)b3:b2 where g3
q)b3
,"1" ,"+" ,"1" ,"=" ,"5" ,"-" ,"1"
,"1" ,"+" ,"1" ,"=" ,"3" ,"-" ,"3"
,"0" ,"-" ,"1" ,"=" ,"1" ,"+" ,"7"
,"1" ,"+" ,"1" ,"=" ,"1" ,"-" ,"6"
,"1" ,"+" ,"1" ,"=" ,"2" ,"-" ,"1"
,"1" ,"+" ,"1" ,"=" ,"5" ,"+" ,"7"
,"1" ,"+" ,"4" ,"=" ,"9" ,"-" ,"9"
,"1" ,"+" ,"1" ,"=" ,"2" ,"+" ,"9"
q)sum sum sum each/:.d20.segc b1,b3
148
q).d20.b11?11 vs sum sum sum each/:.d20.segc b1,b3
"125"
```
