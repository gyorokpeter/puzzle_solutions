# Breakdown
Example input:
```q
x:()
x,:enlist"....1.9.6.1.7...."
x,:enlist"...9.2.3.3.8.1..."
x,:enlist"..7.8.3.5.1.4.3.."
x,:enlist".4.6.7.4.1.1.8.9."
x,:enlist"4.5.3.6.5.8.9.4.9"
x,:enlist".9.5.1.5.6.2.8.9."
x,:enlist"..7.7.6.4.6.2.4.."
x,:enlist"...9.3.8.3.8.4..."
x,:enlist"....1.6.6.2.8...."
```

## Part 1
We have to rearrange the input such that the lines that we need to check the shadows in appear as
horizontal rows. For part 1, we first need to align the corresponding values vertically. We can add
fillers of decreasing length to the start of each row to push the elements to the right. Since we
intend to use `flip`, which requires all rows to be the same length, we also have to pad the rows on
the right using fillers of increasing length.
```q
q)f:til[count x]#\:"."
q)f
""
,"."
".."
"..."
"...."
"....."
"......"
"......."
"........"
q)reverse[f],'x,'f
"............1.9.6.1.7...."
"..........9.2.3.3.8.1...."
"........7.8.3.5.1.4.3...."
"......4.6.7.4.1.1.8.9...."
"....4.5.3.6.5.8.9.4.9...."
"....9.5.1.5.6.2.8.9......"
"....7.7.6.4.6.2.4........"
"....9.3.8.3.8.4.........."
"....1.6.6.2.8............"
```
We now flip the matrix, resulting in the lines in the energy's direction becoming rows:
```q
q)a:flip reverse[f],'x,'f
q)a
"........."
"........."
"........."
"........."
"....49791"
"........."
"...455736"
"........."
"..7631686"
"........."
".98765432"
"........."
"123456688"
"........."
"93518224."
"........."
"6311984.."
"........."
"184849..."
"........."
"71399...."
"........."
..
```
**The following is shared with part 2**:

We convert every cell to integers. The dots (including the fillers) will become nulls. We filter out
the nulls, and also filter out the empty lines that remain because they contained nothing but nulls.
```q
q)"J"$/:/:a




        4 9 7 9 1

      4 5 5 7 3 6

    7 6 3 1 6 8 6

  9 8 7 6 5 4 3 2

1 2 3 4 5 6 6 8 8

9 3 5 1 8 2 2 4

6 3 1 1 9 8 4

1 8 4 8 4 9

7 1 3 9 9

..
q)("J"$/:/:a)except\:0N
`long$()
`long$()
`long$()
`long$()
4 9 7 9 1
`long$()
4 5 5 7 3 6
`long$()
7 6 3 1 6 8 6
`long$()
9 8 7 6 5 4 3 2
`long$()
1 2 3 4 5 6 6 8 8
`long$()
9 3 5 1 8 2 2 4
`long$()
6 3 1 1 9 8 4
`long$()
1 8 4 8 4 9
`long$()
7 1 3 9 9
`long$()
..
q)b:(("J"$/:/:a)except\:0N)except enlist`long$()
q)b
4 9 7 9 1
4 5 5 7 3 6
7 6 3 1 6 8 6
9 8 7 6 5 4 3 2
1 2 3 4 5 6 6 8 8
9 3 5 1 8 2 2 4
6 3 1 1 9 8 4
1 8 4 8 4 9
7 1 3 9 9
```
Unfortunately, there is no built-in function in q to do the precise check that we need to do
(`deltas` would come to mind but that's not capable of "resetting" whenever we find a high element).
So we provide our own iterated function, which returns the next height by decreasing the previous
one by 1 but resetting when the next tree would be higher. We also include the rolling sum of how
many trees were not shaded in the accumulator.
```q
    {(x[0]+x[1]<y;-1+y or x 1)}
```
We iterate this using `/` (over), providing a starting value and a list to iterate over. The
starting value is `0 0` and we leave the list unbound, creating a projection. We call this with each
element of `b` from above.
```q
q){(x[0]+x[1]<y;-1+y or x 1)}/[0 0;]each b
3 7
5 5
3 6
1 1
9 7
2 4
2 6
4 8
3 8
```
For the purpose of the answer, we only care about the first number in the accumulator:
```q
q)first each{(x[0]+x[1]<y;-1+y or x 1)}/[0 0;]each b
3 5 3 1 9 2 2 4 3
q)sum first each{(x[0]+x[1]<y;-1+y or x 1)}/[0 0;]each b
32
```

## Part 2
This is an extension of part 1, twisting and flipping the map in various ways to make sure that the
energy always travels horizontally from left to right. The main calculation is wrapped in the
function `d8`.

The first direction is the exact same as part 1 (up-left to down-right):
```q
q)d8 flip reverse[f],'x,'f
32
```
The second direction is up-right to down-left. We apply the fillers in the opposite order
(increasing on the left and decreasing on the right) to align the columns correctly.
```q
q)flip f,'x,'reverse f
"........."
"........."
"........."
"........."
"19744...."
"........."
"928659..."
"........."
"6337357.."
"........."
"13546179."
"........."
"781155631"
"........."
".14186486"
"........."
"..3892636"
"........."
"...948282"
"........."
"....99448"
"........."
..
q)d8 flip f,'x,'reverse f
32
```
The third direction is right to left. We simply reverse the lines, no need to flip as the lines are
already horizontal.
```q
q)reverse each x
"....7.1.6.9.1...."
"...1.8.3.3.2.9..."
"..3.4.1.5.3.8.7.."
".9.8.1.1.4.7.6.4."
"9.4.9.8.5.6.3.5.4"
".9.8.2.6.5.1.5.9."
"..4.2.6.4.6.7.7.."
"...4.8.3.8.3.9..."
"....8.2.6.6.1...."
q)d8 reverse each x
29
```
The fourth direction is down-right to up-left. We apply the same transformation as for the first
direction, then reverse the whole list before flipping.
```q
q)flip reverse reverse[f],'x,'f
"........."
"........."
"........."
"........."
"19794...."
"........."
"637554..."
"........."
"6861367.."
"........."
"23456789."
"........."
"886654321"
"........."
".42281539"
"........."
"..4891136"
"........."
"...948481"
"........."
"....99317"
"........."
..
q)d8 flip reverse reverse[f],'x,'f
32
```
The fifth direction is down-left to up-right. We apply the same transformation as for the second
direction, then reverse the whole list before flipping.
```q
q)flip reverse f,'x,'reverse f
"........."
"........."
"........."
"........."
"....44791"
"........."
"...956829"
"........."
"..7537336"
"........."
".97164531"
"........."
"136551187"
"........."
"68468141."
"........."
"6362983.."
"........."
"282849..."
"........."
"84499...."
"........."
..
q)d8 flip reverse f,'x,'reverse f
30
```
The sixth direction is left to right. This is the simplest one as this requires no transformation at
all. (If I were the creator, I might have put this as the direction for part 1 instead of a slanted
direction.)
```q
q)d8 x
32
```
The answer is the sum of applying the part 1 solution to all 6 directions:
```q
    sum d8 each(
    flip reverse[f],'x,'f;
    flip f,'x,'reverse f;
    reverse each x;
    flip reverse reverse[f],'x,'f;
    flip reverse f,'x,'reverse f;
    x)

187
```

## Part 3
This time, we have to apply the growth rules repeatedly, with a changing map. To avoid the constant
padding, flipping, reversing and filtering of nulls etc., we instead generate the list of
coordinates for each line in each direction, performing all the shared processing only once.

This time, we start by converting the map to integers upfront:
```q
q)en:"J"$/:/:x
q)en
        1   9   6   1   7
      9   2   3   3   8   1
    7   8   3   5   1   4   3
  4   6   7   4   1   1   8   9
4   5   3   6   5   8   9   4   9
  9   5   1   5   6   2   8   9
    7   7   6   4   6   2   4
      9   3   8   3   8   4
        1   6   6   2   8
```
It is the list of _coordinates_ that we will shift around, so the filler will consists of a pair of
null coordinates repeated over and over:
```q
q)f0:enlist 0N 0N
q)f:til[count x]#\:f0
q)f
()
,0N 0N
(0N 0N;0N 0N)
(0N 0N;0N 0N;0N 0N)
(0N 0N;0N 0N;0N 0N;0N 0N)
(0N 0N;0N 0N;0N 0N;0N 0N;0N 0N)
(0N 0N;0N 0N;0N 0N;0N 0N;0N 0N;0N 0N)
(0N 0N;0N 0N;0N 0N;0N 0N;0N 0N;0N 0N;0N 0N)
(0N 0N;0N 0N;0N 0N;0N 0N;0N 0N;0N 0N;0N 0N;0N 0N)
```
We generate the coordinates of each cell:
```q
q)til[count x],/:\:til count first x
0 0  0 1  0 2  0 3  0 4  0 5  0 6  0 7  0 8  0 9  0 10 0 11 0 12 0 13 0 14 0 15 0 16
1 0  1 1  1 2  1 3  1 4  1 5  1 6  1 7  1 8  1 9  1 10 1 11 1 12 1 13 1 14 1 15 1 16
2 0  2 1  2 2  2 3  2 4  2 5  2 6  2 7  2 8  2 9  2 10 2 11 2 12 2 13 2 14 2 15 2 16
3 0  3 1  3 2  3 3  3 4  3 5  3 6  3 7  3 8  3 9  3 10 3 11 3 12 3 13 3 14 3 15 3 16
4 0  4 1  4 2  4 3  4 4  4 5  4 6  4 7  4 8  4 9  4 10 4 11 4 12 4 13 4 14 4 15 4 16
5 0  5 1  5 2  5 3  5 4  5 5  5 6  5 7  5 8  5 9  5 10 5 11 5 12 5 13 5 14 5 15 5 16
6 0  6 1  6 2  6 3  6 4  6 5  6 6  6 7  6 8  6 9  6 10 6 11 6 12 6 13 6 14 6 15 6 16
7 0  7 1  7 2  7 3  7 4  7 5  7 6  7 7  7 8  7 9  7 10 7 11 7 12 7 13 7 14 7 15 7 16
8 0  8 1  8 2  8 3  8 4  8 5  8 6  8 7  8 8  8 9  8 10 8 11 8 12 8 13 8 14 8 15 8 16
```
We use a vector conditional (iterated with each) to blank out the coordinates where there are no
trees:
```q
q)a:?[;;count[first x]#f0]'[x<>".";til[count x],/:\:til count first x]
q)a
                    0 4       0 6       0 8       0 10      0 12
               1 3       1 5       1 7       1 9       1 11      1 13
          2 2       2 4       2 6       2 8       2 10      2 12      2 14
     3 1       3 3       3 5       3 7       3 9       3 11      3 13      3 15
4 0       4 2       4 4       4 6       4 8       4 10      4 12      4 14      4 16
     5 1       5 3       5 5       5 7       5 9       5 11      5 13      5 15
          6 2       6 4       6 6       6 8       6 10      6 12      6 14
               7 3       7 5       7 7       7 9       7 11      7 13
                    8 4       8 6       8 8       8 10      8 12
```
We generate the skewed and flipped maps for the six energy directions using similar patterns to
part 2, removing the null coordinates:
```q
    cs0:(flip reverse[f],'a,'f;
        flip f,'a,'reverse f;
        reverse each a;
        flip reverse reverse[f],'a,'f;
        flip reverse f,'a,'reverse f;
        a)except\:\:f0;

q)cs0
(();();();();(4 0;5 1;6 2;7 3;8 4);();(3 1;4 2;5 3;6 4;7 5;8 6);();(2 2;3 3;4 4;5 5;6 6;7 7;8 8);(..
(();();();();(0 4;1 3;2 2;3 1;4 0);();(0 6;1 5;2 4;3 3;4 2;5 1);();(0 8;1 7;2 6;3 5;4 4;5 3;6 2);(..
((0 12;0 10;0 8;0 6;0 4);(1 13;1 11;1 9;1 7;1 5;1 3);(2 14;2 12;2 10;2 8;2 6;2 4;2 2);(3 15;3 13;3..
(();();();();(8 4;7 3;6 2;5 1;4 0);();(8 6;7 5;6 4;5 3;4 2;3 1);();(8 8;7 7;6 6;5 5;4 4;3 3;2 2);(..
(();();();();(4 0;3 1;2 2;1 3;0 4);();(5 1;4 2;3 3;2 4;1 5;0 6);();(6 2;5 3;4 4;3 5;2 6;1 7;0 8);(..
((0 4;0 6;0 8;0 10;0 12);(1 3;1 5;1 7;1 9;1 11;1 13);(2 2;2 4;2 6;2 8;2 10;2 12;2 14);(3 1;3 3;3 5..
```
We also filter out the empty rows (where all coordinates were nulls):
```q
q)cs:@[cs0;0 1 3 4;except[;enlist()]]
q)cs
(4 0;5 1;6 2;7 3;8 4)   (3 1;4 2;5 3;6 4;7 5;8 6)   (2 2;3 3;4 4;5 5;6 6;7 7;8 8)    (1 3;2 4;3 5;..
(0 4;1 3;2 2;3 1;4 0)   (0 6;1 5;2 4;3 3;4 2;5 1)   (0 8;1 7;2 6;3 5;4 4;5 3;6 2)    (0 10;1 9;2 8..
(0 12;0 10;0 8;0 6;0 4) (1 13;1 11;1 9;1 7;1 5;1 3) (2 14;2 12;2 10;2 8;2 6;2 4;2 2) (3 15;3 13;3 ..
(8 4;7 3;6 2;5 1;4 0)   (8 6;7 5;6 4;5 3;4 2;3 1)   (8 8;7 7;6 6;5 5;4 4;3 3;2 2)    (8 10;7 9;6 8..
(4 0;3 1;2 2;1 3;0 4)   (5 1;4 2;3 3;2 4;1 5;0 6)   (6 2;5 3;4 4;3 5;2 6;1 7;0 8)    (7 3;6 4;5 5;..
(0 4;0 6;0 8;0 10;0 12) (1 3;1 5;1 7;1 9;1 11;1 13) (2 2;2 4;2 6;2 8;2 10;2 12;2 14) (3 1;3 3;3 5;..
```
The main logic will use an iteration. We initialize a counter for the current direction, as well as
variables to hold the total energy and the number of grown warriors:
```q
q)i:0;
q)te:0;wr:0;
```
We iterate as long as the number of warriors is less than 100000:
```q
    while[wr<100000;
        ...
    ];
```
In the iteration, we find out the growth pattern. Unlike the previous parts, where we only needed
the number of trees that grow in that stage, we now need the actual list of them, so the nested
iterated function needs to be updated accordingly. We must check for the height of the tree being
positive, as we will be using negative heights to indicate not-yet-grown trees, which don't cast a
shadow. Also, the lines that we run the function on are obtained by indexing the map with the
coordinate list corresponding to the current energy direction.
```q
q)en ./:/:cs i
4 9 7 9 1
4 5 5 7 3 6
7 6 3 1 6 8 6
9 8 7 6 5 4 3 2
1 2 3 4 5 6 6 8 8
9 3 5 1 8 2 2 4
6 3 1 1 9 8 4
1 8 4 8 4 9
7 1 3 9 9
q){$[y>0;(x[0],x[1]<y;-1+y or x 1);(x[0],0b;-1+x 1)]}/[(();0);]each en ./:/:cs i
11010b     7
111101b    5
1000110b   6
10000000b  1
111111111b 7
10001000b  4
1000100b   6
110101b    8
10011b     8
```
Like in part 1, we only need the first element, as the second is used only inside the iteration:
```q
q)gr:({$[y>0;(x[0],x[1]<y;-1+y or x 1);(x[0],0b;-1+x 1)]}/[(();0);]each en ./:/:cs i)[;0]
q)gr
11010b
111101b
1000110b
10000000b
111111111b
10001000b
1000100b
110101b
10011b
```
We reconstruct the list of coordinates where the trees grow:
```q
q)cgr:raze cs[i]@'where each gr
q)cgr
4 0
5 1
7 3
3 1
4 2
5 3
6 4
8 6
..
```
We update the total energy based on the count of this list:
```q
q)te+:count cgr
q)te
32
```
We add 1 to the growth level of each tree under these coordinates:
```q
q)en:.[;;+;1]/[en;cgr]
q)en
          2   10   7   2   8
       10   3    3   3   9    1
     8    8   4    5   1   4    3
  5    6    7    5   1   1    9   10
5    6    3   6    6   9   10   4    10
  10   6    1    5   7   2    8   10
     7    8   7    4   7   2    4
       10   3    9   3   9    4
          1   7    6   2   9
```
We update the number of warriors by finding how many elements in the map are equal to 10:
```q
q)10=en
00000010000000000b
00010000000000000b
00000000000000000b
00000000000000010b
00000000000010001b
01000000000000010b
00000000000000000b
00010000000000000b
00000000000000000b
q)wr+:sum sum 10=en
q)wr
8
```
We indicate the planting of seeds by deducting 13 from the energy levels of the grown trees:
```q
q)en:en-13*en=10
q)en
          2   -3   7   2   8
       -3   3    3   3   9    1
     8    8   4    5   1   4    3
  5    6    7    5   1   1    9   -3
5    6    3   6    6   9   -3   4    -3
  -3   6    1    5   7   2    8   -3
     7    8   7    4   7   2    4
       -3   3    9   3   9    4
          1   7    6   2   9
```
We add 1 to the energy level of each tree that is not yet grown (including the freshly seeded ones).
As mentioned above, the nested iterated function ignores these.
```q
q)en+:en within -3 0
q)en
          2   -2   7   2   8
       -2   3    3   3   9    1
     8    8   4    5   1   4    3
  5    6    7    5   1   1    9   -2
5    6    3   6    6   9   -2   4    -2
  -2   6    1    5   7   2    8   -2
     7    8   7    4   7   2    4
       -2   3    9   3   9    4
          1   7    6   2   9
```
We roll the energy direction forward, making sure to wrap around.
```q
q)i:(i+1)mod count cs
q)i
1
```
The code for the iteration ends here.

At the end of the iteration, the `te` variable contains the answer:
```q
q)te
899889
```
