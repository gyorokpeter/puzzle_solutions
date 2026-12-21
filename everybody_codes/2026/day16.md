# Breakdown
Example input:
```q
x:enlist"BBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGGBBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGG"
```

## Common for part 1 and 2
The common function takes the part number and the single line of input:
```q
q)part:1
q)x:"BBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGGBBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGG"
```
This version fully performs all the reversals on the string in an iteration.

We initialize a variable to store the mutable string, as well as a step counter:
```q
q)a:x
q)step:0
```
We perform an iteration with no end condition:
```q
    while[1b;
        ...
    ];
```
In the iteration, we find the indices where the characters are different from the previous
character:
```q
q)st:where differ a," "
q)st
0 2 3 5 7 8 10 11 13 14 15 16 18 20 21 24 25 27 30 31 32 33 35 37 38 40 42 43 45 46 48 49 50 51 53..
```
We can use this list to generate a list of groups of identical characters. The deltas of the list
provides the lengths of the groups, except the last one (which is why we suffixed a space at the
previous step). We pair up the characters with the lengths, then drop the last element corresponding
to the "sentinel":
```q
q)(1_deltas st),0
2 1 2 2 1 2 1 2 1 1 1 2 2 1 3 1 2 3 1 1 1 2 2 1 2 2 1 2 1 2 1 1 1 2 2 1 3 1 2 3 1 1 1 2 0
q)-1_a[st],'(1_deltas st),0
"B" 2
"R" 1
"G" 2
"R" 2
"G" 1
"B" 2
..
```
We group the letters, using their indices in this condensed list:
```q
q)(-1_a[st],'(1_deltas st),0)[;0]
"BRGRGBRGBRGBRBRBGRBGBGBRGRGBRGBRGBRBRBGRBGBG"
q)gr2:group (-1_a[st],'(1_deltas st),0)[;0]
q)gr2
B| 0 5 8 11 13 15 18 20 22 27 30 33 35 37 40 42
R| 1 3 6 9 12 14 17 23 25 28 31 34 36 39
G| 2 4 7 10 16 19 21 24 26 29 32 38 41 43
```
We find which letters have more than one group. The first one of these is the one we need to fix
first.
```q
q)mv:where 1<count each gr2
q)mv
"BRG"
```
If there are no more letters to fix, we return the step counter:
```q
    if[0=count mv;:step];
```
Otherwise, we pick the letter to move:
```q
q)mv1:first mv
q)mv1
"B"
```
We find the start position by mapping back to the original list of indices (`st`) via the grouping:
```q
q)start:st 1+first gr2 mv1
q)start
2
```
We also find the end position in a similar way:
```q
q)end:st 1+last gr2 mv1
q)end
68
```
We increase the step counter by 1 for part 1 and the length of the reversed sequence for part 2:
```q
q)step+:$[part=1;1;end-start]
q)step
1
```
We generate the updated string by taking the unmodified string before the start position, the
reversed string between the start and end position, and the unmodified string after the end
position:
```q
q)a:(start#a),reverse[start _end#a],end _a
q)a
"BBBGBRRRGGBRRRBRRBBGRBGGRBBGRRGGRBBGGBGBRRRGGBRRRBRRBBGRBGGRBBGRRGGRGG"
```
The code for the iteration ends here. Eventually, the string is in order and the `step` variable
contains the answer.
```q
q)a
"BBBBBBBBBBBBBBBBBBBBBBGGGGGGGGGGGGGGGGGGGGGGRRRRRRRRRRRRRRRRRRRRRRRRRR"
q)step
26
```

## Part 1
By convention, the input is a list of strings, but there is only one line, so we take the first
element. We call the common function.
```q
q)x:enlist"BBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGGBBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGG"
q)d16[1;first x]
26
```

## Part 2
Similar to part 1, but we repeat the string 10 times.
```q
q)d16[2;(10*count first x)#first x]
82288
```

## Part 3
Due to the number of different segments in the string, doing the reversals individually would take
too much time. So the strategy for part 3 is to do one letter at a time and put the segments in the
right order in one go, taking advantage of the pattern that each segment follows after the
reversals. Note that this solution is heavily butchered to make it not run out of memory, including
reusing variables, performing operations in batches, and an explicit `.Q.gc` call. In a traditional
language, there could be a solution that iterates over the string and rearranges it using swaps,
also only using one pass per letter, but the equivalent of that in q would be "embarrassingly
sequential" (each step depends on the output of the previous step, the antithesis of what q is
optimized for, which is massively parallel independent operations).

We initialize the mutable variable and the total counter:
```q
q)a:"BBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGGBBRGGRRGBBRGGBRGBBRRBRRRBGGRRRBGBGG"
q)total:0
```
We generate the list of change indices and the groups of identical characters:
```q
q)st
0 2 3 5 7 8 10 11 13 14 15 16 18 20 21 24 25 27 30 31 32 33 35 37 38 40 42 43 45 46 48 49 50 51 53..
q)st2:((a -1_st),'1_deltas st),enlist(" ";1)
q)st2
"B" 2
"R" 1
"G" 2
"R" 2
"G" 1
..
```
In this version, we drop each letter from the string once we finish sorting it, so the end condition
is when there are no more segments left:
```q
    while[1<count st2;
        ...
    ];
```
We pick the letter to move, which is the one in the first segment:
```q
q)mv:st2[0;0]
q)mv
"B"
```
We cut up the segment list based on where the letter changes between being equal to the moved letter
and not being equal:
```q
q)st2[;0]=mv
100001001001010100101010000100100101010010100b
q)where differ st2[;0]=mv
0 1 5 6 8 9 11 12 13 14 15 16 18 19 20 21 22 23 27 28 30 31 33 34 35 36 37 38 40 41 42 43
q)b:(where differ st2[;0]=mv)cut st2
q)b
,("B";2)
(("R";1);("G";2);("R";2);("G";1))
,("B";2)
(("R";1);("G";2))
,("B";1)
(("R";1);("G";1))
,("B";2)
..
```
We calculate how many reversals each batch of segments is subject to. The first and last batch gets
0 reversals, the next one from each side gets 1 etc. So we can generate this by taking the integers
up to the count of the list, then taking the minimum of these numbers and their reversed list:
```q
q)swapCnt:{x and reverse x}til[count b]
q)swapCnt
0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 0
```
We add the number of swaps to the total. We can get this by multiplying the reversal counts by the
total lengths of the segments in each batch.
```q
q)sum each b[;;1]
2 6 2 3 1 2 2 2 1 3 1 5 1 1 1 2 2 6 2 3 1 2 2 2 1 3 1 5 1 1 1 3
q)swapCnt*sum each b[;;1]
0 6 4 9 4 10 12 14 8 27 10 55 12 13 14 30 30 84 26 36 11 20 18 16 7 18 5 20 3 2 1 0
q)total+:sum swapCnt*sum each b[;;1]
q)total
525
```
We drop the moved letters as we no longer need them:
```q
q)2 cut b
,("B";2) (("R";1);("G";2);("R";2);("G";1))
,("B";2) (("R";1);("G";2))
,("B";1) (("R";1);("G";1))
"B" 2    "R" 2
"B" 1    "R" 3
,("B";1) (("G";2);("R";3))
"B" 1    "G" 1
"B" 1    "G" 2
,("B";2) (("R";1);("G";2);("R";2);("G";1))
,("B";2) (("R";1);("G";2))
,("B";1) (("R";1);("G";1))
"B" 2    "R" 2
"B" 1    "R" 3
,("B";1) (("G";2);("R";3))
"B" 1    "G" 1
,("B";1) (("G";2);(" ";1))
q)b:(2 cut b)[;1]
q)b
(("R";1);("G";2);("R";2);("G";1))
(("R";1);("G";2))
(("R";1);("G";1))
,("R";2)
,("R";3)
(("G";2);("R";3))
,("G";1)
,("G";2)
(("R";1);("G";2);("R";2);("G";1))
(("R";1);("G";2))
(("R";1);("G";1))
,("R";2)
,("R";3)
(("G";2);("R";3))
,("G";1)
(("G";2);(" ";1))
```
We do a similar filtering on the reversal count list:
```q
q)swapCnt:(2 cut swapCnt)[;1]
q)swapCnt
1 3 5 7 9 11 13 15 14 12 10 8 6 4 2 0
```
We apply the `reverse` function to the batches where the reversal count is odd (these end up being
reversed in the final string):
```q
q)b:@[b;where 1=swapCnt mod 2;reverse]
q)b
(("G";1);("R";2);("G";2);("R";1))
(("G";2);("R";1))
(("G";1);("R";1))
,("R";2)
,("R";3)
(("R";3);("G";2))
,("G";1)
,("G";2)
(("R";1);("G";2);("R";2);("G";1))
(("R";1);("G";2))
(("R";1);("G";1))
,("R";2)
,("R";3)
(("G";2);("R";3))
,("G";1)
(("G";2);(" ";1))
```
The batches are still in their original order, so we calculate their final indices:
```q
q)(count[b]-1)-swapCnt
14 12 10 8 6 4 2 0 1 3 5 7 9 11 13 15
q)finalInd:iasc(count[b]-1)-swapCnt
q)finalInd
7 8 6 9 5 10 4 11 3 12 2 13 1 14 0 15
```
We reorder the batches and raze them:
```q
q)b:raze b finalInd
q)b
"G" 2
"R" 1
"G" 2
"R" 2
"G" 1
"G" 1
..
```
The move may have caused groups of identical letters to end up next to each other. So we cut again
on where the letter changes:
```q
q)b:(where differ b[;0])cut b
q)b
,("G";2)
,("R";1)
,("G";2)
,("R";2)
(("G";1);("G";1))
,("R";1)
,("G";2)
..
```
Each batch now contains a single letter, so we can sum their counts to collapse them into a single
group. This is done by chunking `b` by 100000, otherwise it would hit the memory limit on the real
input.
```q
q)st2:{x,{x[;0;0],'sum each x[;;1]}[y]}/[();100000 cut b]
q)st2
"G" 2
"R" 1
"G" 2
"R" 2
"G" 2
"R" 1
"G" 2
..
```
Finally, we call the garbage collector explicitly, again to not run out of memory on the real input.
```q
q).Q.gc[]
0
```
The code for the iteration ends here. After the iteration, the `total` variable contains the answer.
```q
q)total
838
```
We call this function with the input string repeated 100 times:
```q
q)x:enlist"RRYGGYBBYG"
q)d16b[(100*count first x)#first x]
135154
```
