# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"CCCCC\nMMMMM\nYYYYY\nKKKKK\nCCMYY\n\nCMYKC\nCMYKC\nCMYKC\nCMYKC\nCMYKC"
```
We look for the empty line in the input, cut it into three pieces (including the starting section),
convert the letters to an arbitrary numeric ID, and only keep the two outer ones:
```q
q)first where 0=count each x
5
q)0,0 1+first where 0=count each x
0 5 6
q)(0,0 1+first where 0=count each x)cut x
("CCCCC";"MMMMM";"YYYYY";"KKKKK";"CCMYY")
,""
("CMYKC";"CMYKC";"CMYKC";"CMYKC";"CMYKC")
q)"KCMY"?(0,0 1+first where 0=count each x)cut x
(1 1 1 1 1;2 2 2 2 2;3 3 3 3 3;0 0 0 0 0;1 1 2 3 3)
,`long$()
(1 2 3 0 1;1 2 3 0 1;1 2 3 0 1;1 2 3 0 1;1 2 3 0 1)
q)(m1;;m2):"KCMY"?(0,0 1+first where 0=count each x)cut x
q)m1
1 1 1 1 1
2 2 2 2 2
3 3 3 3 3
0 0 0 0 0
1 1 2 3 3
q)m2
1 2 3 0 1
1 2 3 0 1
1 2 3 0 1
1 2 3 0 1
1 2 3 0 1
```
We use a mapping to figure out what the combination of two colors results in:
```q
q).d19.map:(0 0 0 0;0 1 4 5;0 4 2 7;0 5 7 3)
q).d19.map
0 0 0 0
0 1 4 5
0 4 2 7
0 5 7 3
```
We use this map to find out the resulting colors for mixing the two layers from the input:
```q
q).d19.map[m1]@''m2
1 4 5 0 1
4 2 7 0 4
5 7 3 0 5
0 0 0 0 0
1 4 7 0 5
```
To find the three most frequent colors, we raze the matrix and group it, then put the counts in
descending order:
```q
q)count each group raze .d19.map[m1]@''m2
1| 3
4| 4
5| 4
0| 9
2| 1
7| 3
3| 1
q)desc count each group raze .d19.map[m1]@''m2
0| 9
4| 4
5| 4
1| 3
7| 3
2| 1
3| 1
q)3#desc count each group raze .d19.map[m1]@''m2
0| 9
4| 4
5| 4
q)prd 3#desc count each group raze .d19.map[m1]@''m2
144
```

## Part 2
Example input:
```q
x:"\n"vs"CCCCC\nMMMMM\nYYYYY\nKKKKK\nCCMYY\n\n14231\n14231\n14231\n14231\n14231"
```
We split the input, although we don't apply the color letter to number mapping yet:
```q
q)(m1a;;m2a):(0,0 1+first where 0=count each x)cut x
q)m1a
"CCCCC"
"MMMMM"
"YYYYY"
"KKKKK"
"CCMYY"
q)m2a
"14231"
"14231"
"14231"
"14231"
"14231"
```
We apply the mapping only to the first section:
```q
q)m1:"KCMY"?m1a
q)m1
1 1 1 1 1
2 2 2 2 2
3 3 3 3 3
0 0 0 0 0
1 1 2 3 3
```
For the other section, we parse the numbers as integers and subtract one to make them zero-based:
```q
q)m2:-1+"J"$/:/:m2a
q)m2
0 3 1 2 0
0 3 1 2 0
0 3 1 2 0
0 3 1 2 0
0 3 1 2 0
```
We generate all the permutations of the numbers from 0 to 3 using a helper function:
```q
q)perms:{$[0=count x;enlist x;raze x,/:'.z.s each x except/:x]}
q)perms[til 4]
0 1 2 3
0 1 3 2
0 2 1 3
0 2 3 1
0 3 1 2
..
```
We use the permutations to generate all possible assignments of colors to the second grid:
```q
q)m2s:perms[til 4]@\:m2
q)m2s
0 3 1 2 0 0 3 1 2 0 0 3 1 2 0 0 3 1 2 0 0 3 1 2 0
0 2 1 3 0 0 2 1 3 0 0 2 1 3 0 0 2 1 3 0 0 2 1 3 0
0 3 2 1 0 0 3 2 1 0 0 3 2 1 0 0 3 2 1 0 0 3 2 1 0
0 1 2 3 0 0 1 2 3 0 0 1 2 3 0 0 1 2 3 0 0 1 2 3 0
0 2 3 1 0 0 2 3 1 0 0 2 3 1 0 0 2 3 1 0 0 2 3 1 0
..
```
We use the same mapping as in part 1 to find what the mixed colors are:
```q
q).d19.map[m1]@''/:m2s
0 5 1 4 0 0 7 4 2 0 0 3 5 7 0 0 0 0 0 0 0 5 4 7 0
0 4 1 5 0 0 2 4 7 0 0 7 5 3 0 0 0 0 0 0 0 4 4 3 0
0 5 4 1 0 0 7 2 4 0 0 3 7 5 0 0 0 0 0 0 0 5 2 5 0
0 1 4 5 0 0 4 2 7 0 0 5 7 3 0 0 0 0 0 0 0 1 2 3 0
0 4 5 1 0 0 2 7 4 0 0 7 3 5 0 0 0 0 0 0 0 4 7 5 0
..
```
We use the same logic as in part 1 to find the product of the top 3 colors for each assignment:
```q
q){prd 3#desc count each group raze x}each .d19.map[m1]@''/:m2s
117 104 104 52 117 104 135 144 135 108 144 144 144 144 180 180 180 180 135 144 144 144 108 135
```
The answer is the maximum of these results:
```q
q)max{prd 3#desc count each group raze x}each .d19.map[m1]@''/:m2s
180
```

## Part 3
Example input:
```q
x:"\n"vs"CCCCYMMM\nCCMMMYYY\nCCCYYYMM\nMMCCCYYY\nYYYMMMCC\nCCYYMMKK\nMMYYCCKK\nYYYCCMMM"
```
This solution was stolen from the EC discord, but of course it was not written in q originally, and
it didn't come with a fully detailed justification.

The idea is that regardless of the actual colors, we try to maximize the product of three numbers
with a fixed sum, and due to the [AM-GM inequality](https://en.wikipedia.org/wiki/AM%E2%80%93GM_inequality),
we know that the product is maximal when the numbers are equal. Since we can't change the black
squares, we can only work with 3 colors, but no matter how those colors are distributed on the input
grid, we should be able to pick the most frequent one, use it as one third of the non-black squares
on the grid, and overlay it with the color that shares its mixed color with the other two colors to
make one third each of two more colors. Things would get more complex if there were too many black
squares, since then it might be better to use black as one of the top 3 colors and divide the other
squares in half, but this does not occur in the example or real inputs.

We get the frequencies of the colors on the starting grid:
```q
q)a:count each group raze x
q)a
C| 20
Y| 20
M| 20
K| 4
```
Ideally, the answer would be the arithmetic mean of the `CMY` numbers raised to the third power.
However, since we are dealing with integers and the arithmetic mean may not be an integer, we
instead add 0, 1 and 2 to the sum of the three counts and then use `div` to divide it by 3, which
rounds down. This way, the sum of the three results will be equal to the original sum, and we can
take the product of the three to get the answer.
```q
q)a"CMY"
20 20 20
q)sum[a"CMY"]+0 1 2
60 61 62
q)(sum[a"CMY"]+0 1 2) div 3
20 20 20
q)prd(sum[a"CMY"]+0 1 2) div 3
8000
```
