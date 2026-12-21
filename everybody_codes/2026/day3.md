# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"ISO-3210 7654\nISO-8742 2468\nISO-1111 1111"
```
At first glance, this appears to be a candidate for the "base to integer" case of
[`sv`](https://code.kx.com/q/ref/sv/#base-to-integer), but in fact it doesn't fit as here we don't
have place values that are partial products of a sequence, rather we have different numbers that
happen to be expressed as increasing powers and we take a linear combination of them.

To parse the input, we drop the `"ISO-"` prefix (4 characters), split the lines on spaces, then
convert every character to a separate integer. Since we are converting on the character level, we
need to use the correct number of `/:` (each right) iterators to lower the operation to the correct
level.
```q
q)4_/:x
"3210 7654"
"8742 2468"
"1111 1111"
q)" "vs/:4_/:x
"3210" "7654"
"8742" "2468"
"1111" "1111"
q)a:"J"$/:/:/:" "vs/:4_/:x
q)a
3 2 1 0 7 6 5 4
8 7 4 2 2 4 6 8
1 1 1 1 1 1 1 1
```
To convert the numbers, we use the functions [`xexp`](https://code.kx.com/q/ref/exp/#xexp) (float
exponentiation) and [`wsum`](https://code.kx.com/q/ref/sum/#wsum) (float weighted sum, which is the
same operation as dot product). These functions operate on floats, but that doesn't cause any
problems in this case.
```q
q)reverse til count a[0;0]
3 2 1 0
q)a[;0]
3 2 1 0
8 7 4 2
1 1 1 1
q)a[;0]xexp\:reverse til count a[0;0]
27  4  1 1
512 49 4 1
1   1  1 1
q)a[;1]
7 6 5 4
2 4 6 8
1 1 1 1
q)(a[;0]xexp\:reverse til count a[0;0])wsum'a[;1]
222 1252 4f
q)sum(a[;0]xexp\:reverse til count a[0;0])wsum'a[;1]
1478f
```

## Part 2
Example input:
```q
x:"\n"vs"ISO-3210 7654\nISO-8742 2468\nISO-1 1111\nISO-13 777\nISO-34 140856\nISO-789 2465112"
x,:enlist"ISO-2341 945"
```
Input parsing is the same as in part 1:
```q
q)a:"J"$/:/:/:" "vs/:4_/:x
q)a
3 2 1 0 7 6 5 4
8 7 4 2 2 4 6 8
,1      1 1 1 1
1 3     7 7 7
3 4     1 4 0 8 5 6
7 8 9   2 4 6 5 1 1 2
2 3 4 1 9 4 5
```
The first difference is that we need to expand the list of bases to match the length of the number.
The `#` (take) operator can perform this kind of extension, but only towards the right, while we
need to expand towards the left. An easy fix to this is to reverse the list first, apply the
extension, then reverse it again:
```q
q){reverse x 0}each a
0 1 2 3
2 4 7 8
,1
3 1
4 3
9 8 7
1 4 3 2
q){count[x 1]#reverse x 0}each a
0 1 2 3
2 4 7 8
1 1 1 1
3 1 3
4 3 4 3 4 3
9 8 7 9 8 7 9
1 4 3
q){reverse count[x 1]#reverse x 0}each a
3 2 1 0
8 7 4 2
1 1 1 1
3 1 3
3 4 3 4 3 4
9 7 8 9 7 8 9
3 4 1
q)a[;0]:{reverse count[x 1]#reverse x 0}each a
q)a
3 2 1 0       7 6 5 4
8 7 4 2       2 4 6 8
1 1 1 1       1 1 1 1
3 1 3         7 7 7
3 4 3 4 3 4   1 4 0 8 5 6
9 7 8 9 7 8 9 2 4 6 5 1 1 2
3 4 1         9 4 5
```
The lengths are also no longer uniform, so when figuring out the exponents, we need to take the
count of that particular list:
```q
q){reverse til count x 0}each a
3 2 1 0
3 2 1 0
3 2 1 0
2 1 0
5 4 3 2 1 0
6 5 4 3 2 1 0
2 1 0
q){x[0]xexp reverse til count x 0}each a
27 4 1 1f
512 49 4 1f
1 1 1 1f
9 1 1f
243 256 27 16 3 1f
531441 16807 4096 729 49 8 1f
9 4 1f
q){(x[0]xexp reverse til count x 0)wsum x 1}each a
222 1252 4 77 1416 1158390 102f
q)sum{(x[0]xexp reverse til count x 0)wsum x 1}each a
1161463f
```

## Part 3
Example input:
```q
x:"\n"vs"ISO2-3 23\nISO2-61 149\nISO2-978 99\nISO2-5887 5923\nISO2-76988 123749"
x,:"\n"vs"ISO2-435657 929977\nISO2-3949 870737"
```

Input parsing is the same as in part 1, except we need to drop 5 characters due to the changed
prefix:
```q
q)a:"J"$/:/:/:" "vs/:5_/:x
q)a
,3          2 3
6 1         1 4 9
9 7 8       9 9
5 8 8 7     5 9 2 3
7 6 9 8 8   1 2 3 7 4 9
4 3 5 6 5 7 9 2 9 9 7 7
3 9 4 9     8 7 0 7 3 7
```
We apply an extension similarly to part 2:
```q
q)a[;0]:{reverse count[x 1]#reverse x 0}each a
q)a
3 3         2 3
1 6 1       1 4 9
7 8         9 9
5 8 8 7     5 9 2 3
8 7 6 9 8 8 1 2 3 7 4 9
4 3 5 6 5 7 9 2 9 9 7 7
4 9 3 9 4 9 8 7 0 7 3 7
```
We calculate the value of each place:
```q
q)b:`long${x[0]xexp reverse til count x 0}each a
q)b
3 1
1 6 1
7 1
125 64 8 1
32768 2401 216 81 8 1
1024 81 125 36 5 1
1024 6561 27 81 4 1
```
We also calculate the values of the corresponding numbers:
```q
q)c:`long$b wsum'a[;1]
q)c
9 34 72 1220 38826 10869 54705
```
We figure out the highest possible value of each digit by assuming that each digit is a 9:
```q
q)dmax:{reverse sums 9*reverse x}each b
q)b
3 1
1 6 1
7 1
125 64 8 1
32768 2401 216 81 8 1
1024 81 125 36 5 1
1024 6561 27 81 4 1
```
We use a recursive function to calculate all possible representations of the number. Unfortunately,
this is difficult to demonstrate with examples.

The recursive function takes three parameters: the number we want to represent (`n`), the place
values of each digit (`v`) and the maximum values obtainable for each digit (`mx`). The return value
is a list of lists, each list being the digits of one representation.
```q
    f:{[n;v;mx]
        ...
    };
```
If the number we need to represent is zero, we have a single representation by filling all the
remaining places with zeros:
```q
    if[0=n;:enlist count[v]#0];
```
If the number is negative, that means we have overshot and we return an empty list to indicate no
solution:
```q
    if[0>n;:()];
```
If we have no digits left and we haven't exited due to the previous cases, that means the number is
positive and there is no way to represent it with no digits:
```q
    if[0=count v;:()];
```
Finally, if the number is larger than the sum of maximal values, there is also no way to represent
the number:
```q
    if[n>sum mx;:()];
```
Otherwise, we try all 10 digits and try to represent the remaining number. The digits range from 0
to 9:
```q
    d:til 10;
```
We calculate the remainder when using every digit by subtracting the digit multiplied by the first
place value from the number to represent:
```q
    rm:n-d*first v;
```
We now have a smaller version of the problem where we need to represent a smaller number with one
fewer digit, so we recursively call the function, passing in the `v` and `mx` lists with one element
removed, and iterate this over all the possible remainders:
```q
    cont:.z.s[;1_v;1_mx]each rm;
```
To get the result, we prefix the digit to the sub-results from each remainder, then raze the
resulting lists:
```q
    raze d,/:'cont
```
With the recursive function in hand, we calculate the representations of all the numbers in the
input:
```q
q)f'[c;b;dmax]
(0 9;1 6;2 3;3 0)
(0 5 4;1 4 9;1 5 3;2 4 8;2 5 2;3 4 7;3 5 1;4 4 6;4 5 0;5 4 5;6 4 4;7 3 9;7 4 3;8 3 8;8 4 2;9 3 7;9..
,9 9
(5 9 2 3;6 7 2 6;7 5 2 9;7 5 3 1;8 3 3 4;9 1 3 7)
(1 2 3 7 4 9;1 2 3 7 5 1;1 2 4 4 8 4;1 2 5 2 1 6)
(9 2 9 9 7 7;9 2 9 9 8 2;9 3 9 7 5 8;9 3 9 7 6 3;9 4 8 8 7 6;9 4 8 8 8 1;9 4 8 9 0 5;9 4 8 9 1 0;9..
(2 8 0 2 0 7;2 8 0 2 1 3;2 8 2 1 7 6;2 8 2 1 8 2;2 8 3 1 0 7;2 8 3 1 1 3;2 8 5 0 7 6;2 8 5 0 8 2;2..
```
To find which is the smallest representation, we convert the digits to numbers in decimal, then take
the minimum of each:
```q
q)10 sv/:/:f'[c;b;dmax]
9 16 23 30
54 149 153 248 252 347 351 446 450 545 644 739 743 838 842 937 941
,99
5923 6726 7529 7531 8334 9137
123749 123751 124484 125216
929977 929982 939758 939763 948876 948881 948905 948910 949539 949544 957989 957994 958657 958662 ..
280207 280213 282176 282182 283107 283113 285076 285082 286007 286013 870737 870743 873637 873643 ..
q)minrep:min each 10 sv/:/:f'[c;b;dmax]
q)minrep
9 54 99 5923 123749 929977 280207
```
The answer is the sum of the numbers that are equal to the original representation interpreted in
decimal:
```q
q)10 sv/:a[;1]
23 149 99 5923 123749 929977 870737
q)(10 sv/:a[;1])=minrep
0011110b
q)c where (10 sv/:a[;1])=minrep
72 1220 38826 10869
q)sum c where (10 sv/:a[;1])=minrep
50987
```
