# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"........#.\n.##.......\n.##..####.\n.##..####.\n.....####.\n.###......"
```
The first step is to find the block coordinates.

We pad the input with empty space, compare it to `"#"`, then use `differ` on it. The padding is to
allow detection of ends of blocks at the normal edges of the input.
```q
q)".",/:x,\:"."
".........#.."
"..##........"
"..##..####.."
"..##..####.."
"......####.."
"..###......."
q)(".",/:x,\:".")="#"
000000000100b
001100000000b
001100111100b
001100111100b
000000111100b
001110000000b
q)differ each(".",/:x,\:".")="#"
100000000110b
101010000000b
101010100010b
101010100010b
100000100010b
101001000000b
```
The first element in the `differ` result is always true so we drop it. Then we use `where` to find
the positions where the blocks start or end. These alternate between starting and ending, so we cut
the lists into sublists of length 2, resulting in a pair for each block.
```q
q)1_/:differ each(".",/:x,\:".")="#"
00000000110b
01010000000b
01010100010b
01010100010b
00000100010b
01001000000b
q)where each 1_/:differ each(".",/:x,\:".")="#"
8 9
1 3
1 3 5 9
1 3 5 9
5 9
1 4
q)hor:2 cut/:where each 1_/:differ each(".",/:x,\:".")="#"
q)hor
,8 9
,1 3
(1 3;5 9)
(1 3;5 9)
,5 9
,1 4
```
We find all the distinct ranges among the horizontal bounds:
```q
q)hrng:distinct raze hor
q)hrng
8 9
1 3
5 9
1 4
```
We do another search for the vertical coordinates. `differ` only works horizontally, so in order to
find vertical edges, we have to flip the input. However, instead of just using the original input,
we generate a modified input that indicates which of the horizontal ranges are found in which line
of the input.
```q
q)hrng in/:hor
1000b
0100b
0110b
0110b
0010b
0001b
```
The process of finding the ranges works the same way with this modified input.
```q
q)flip[hrng in/:hor]
100000b
011100b
001110b
000001b
q)0b,/:flip[hrng in/:hor],\:0b
01000000b
00111000b
00011100b
00000010b
q)differ each 0b,/:flip[hrng in/:hor],\:0b
11100000b
10100100b
10010010b
10000011b
q)1_/:differ each 0b,/:flip[hrng in/:hor],\:0b
1100000b
0100100b
0010010b
0000011b
q)where each 1_/:differ each 0b,/:flip[hrng in/:hor],\:0b
0 1
1 4
2 5
5 6
q)vert:2 cut/:where each 1_/:differ each 0b,/:flip[hrng in/:hor],\:0b
q)vert
0 1
1 4
2 5
5 6
```
The advantage of doing it this way is that now we can directly join up the horizontal ranges with
the vertical ones to find the four corners of each rectangle.
```q
q)rect:raze hrng,/:'vert
q)rect
8 9 0 1
1 3 1 4
5 9 2 5
1 4 5 6
```
For cutting the rectangles, we have two options: use only horizontal cuts or vertical cuts. Which
one to choose depends on which of the rectangle's width and height is smaller. So we extract the two
sizes of each rectangle and use `and` to keep the lower one.
```q
q)rect[;1]-rect[;0]
1 2 4 3
q)rect[;3]-rect[;2]
1 3 3 1
q)(rect[;1]-rect[;0])and rect[;3]-rect[;2]
1 2 3 1
q)sum(rect[;1]-rect[;0])and rect[;3]-rect[;2]
7
```

## Part 2
Example input:
```q
x:"\n"vs"........#.\n.##.......\n.##..####.\n.#...#....\n.....#....\n.####....."
```
We generate the horizontal ranges like in part 1, but we also add an empty line at the bottom:
```q
q)hor:(2 cut/:where each 1_/:differ each(".",/:x,\:".")="#"),enlist();
q)hor
,8 9
,1 3
(1 3;5 9)
(1 2;5 6)
,5 6
,1 5
()
```
We use an iterated function to find the "L" shapes (as well as full blocks). The accumulator
consists of two elements. The first is a list of blocks found so far as a list of horizontal
counts (e.g. a shape containing 2 rows of 2-block wide segments and 1 row of 1-block-wide segment
would appear as `2 2 1`). The second element is a list of pending blocks. Each pending block has the
start and end of its range (which may change as we walk down through the block) plus the horizontal
counts so far, so each block will have at least 3 entries for it. The list that we iterate over is
the horizontal ranges per line (`hor`).
```q
q)arc:()
q)st:()
q)nxt:hor 0
```
In the iterated function, we look up the starts and ends in the state. Note that the usage of `and`
is actually to check whether _any_ of the two coordinates matches.
```q
q)ind:(st[;0]?nxt[;0])and st[;1]?nxt[;1]
q)ind
,0
```
We find the existing indices, which are shown by the result of `?` being less than the length of the
list:
```q
q)exi:where ind<count st
q)exi
`long$()
```
Conversely, the new ranges are those where the index is equal to the length:
```q
q)new:nxt where ind=count st
q)new
8 9
```
We index into the existing indices and the corresponding ranges:
```q
q)ex:nxt exi
q)ex
q)ind:ind exi
q)ind
`long$()
```
If there are any existing ranges, we update the first two elements to match the incoming range (such
that the changed part of the "L" shape still belongs to the same shape), and append the current
difference between the lower and upper bound as a new row:
```q
    if[count ex;st[ind]:ex,'(2_/:st[ind]),'ex[;1]-ex[;0]];
```
We find any pending blocks that don't appear in the incoming row. These are finished and need to be
removed from the pending blocks and added to the completed blocks.
```q
q)missing:til[count st]except ind
q)missing
`long$()
q)arc,:2_/:st missing
q)arc
q)st:st ind except count st
q)st
```
Finally, we add the new blocks to the pending blocks:
```q
q)st,:new,'new[;1]-new[;0]
q)st
8 9 1
```
The code for the iterated function ends here. This is how it would play out step by step (using
`\` (scan) to show the intermediate results):
```q
q)f\[(();());hor]
()                  ,8 9 1
1                   1 3 2
,,1                 (1 3 2 2;5 9 4)
,,1                 (1 2 2 2 1;5 6 4 1)
(,1;2 2 1)          ,5 6 4 1 1
(,1;2 2 1;4 1 1)    ,1 5 4
(,1;2 2 1;4 1 1;,4) ()
```
For the real solution, we only need the last state, so we use `/` (over) and we also only keep the
first element, as we don't care about the empty pending block list:
```q
q)blocks:first f/[(();());hor]
q)blocks
,1
2 2 1
4 1 1
,4
```
Now that we have some representation of the block shapes, we can figure out their dimensions. An
L-shape has four dimensions, the major width and height (the size of the bounding box) and the minor
width and height (the remainder of the width/height after removing the rectangular section). We can
calculate these from the block shape list:
```q
q)w:max each blocks
q)w
1 2 4 4
q)w2:min each blocks
q)w2
1 1 1 4
q)h:count each blocks
q)h
1 3 3 1
q)h2:sum each w='blocks
q)h2
1 2 1 1i
```
Notice that the calculation of `h2` relies on counting how many rows of the block have the major
width as their size.

With the dimensions in hand, we can get to cutting. Like in part 1, we could still cut each block
using only horizontal or only vertical cuts, and the number of cuts required would still be the
block's height or width respectively. However, we now have a third option: cut the horizontal leg
of the "L" using horizontal cuts and the vertical leg using vertical cuts. The ordering is not
relevant as the "overlap" (meeting area) of the two legs will be cut up regardless. The size of this
mixed cut is `w2+h2`. So we take the minimum of the three options:
```q
q)(w;h;w2+h2)
1 2 4 4
1 3 3 1
2 3 2 5
q)min(w;h;w2+h2)
1 2 2 1
q)sum min(w;h;w2+h2)
6
```

## Part 3
Example input:
```q
x:()
x,:enlist".............................."
x,:enlist".##########....##.....#######."
x,:enlist".##########.##.##..#..#######."
x,:enlist".####..####.##.##.....#.#####."
x,:enlist".##########.##.#####..#.#####."
x,:enlist".##########.##........#######."
x,:enlist".............................."
x,:enlist".##########..################."
x,:enlist".##########..#..............#."
x,:enlist".#######..#..#..............#."
x,:enlist".#######..#..################."
x,:enlist".##########..################."
x,:enlist".............................."
```
Using part 2's technique to keep track of the splitting and merging sides of the box shapes would be
too complex, so time to just use the big gun and find all shapes using BFS.

We initialize an empty shape list:
```q
q)shapes:()
```
We initialize the map to the full input:
```q
q)map:x
```
We use a [2D search](../../aoc/utils/patterns.md#2d-search) to find an unaccounted shape in the map.
We iterate as long as there is at least one such shape. We also save the coordinates to a variable.
```q
q)map="#"
000000000000000000000000000000b
011111111110000110000011111110b
011111111110110110010011111110b
011110011110110110000010111110b
011111111110110111110010111110b
011111111110110000000011111110b
000000000000000000000000000000b
011111111110011111111111111110b
011111111110010000000000000010b
011111110010010000000000000010b
011111110010011111111111111110b
011111111110011111111111111110b
000000000000000000000000000000b
q)til[count map],/:'where each map="#"
()
(1 1;1 2;1 3;1 4;1 5;1 6;1 7;1 8;1 9;1 10;1 15;1 16;1 22;1 23;1 24;1 25;1 26;1 27;1 28)
(2 1;2 2;2 3;2 4;2 5;2 6;2 7;2 8;2 9;2 10;2 12;2 13;2 15;2 16;2 19;2 22;2 23;2 24;2 25;2 26;2 27;2..
(3 1;3 2;3 3;3 4;3 7;3 8;3 9;3 10;3 12;3 13;3 15;3 16;3 22;3 24;3 25;3 26;3 27;3 28)
(4 1;4 2;4 3;4 4;4 5;4 6;4 7;4 8;4 9;4 10;4 12;4 13;4 15;4 16;4 17;4 18;4 19;4 22;4 24;4 25;4 26;4..
(5 1;5 2;5 3;5 4;5 5;5 6;5 7;5 8;5 9;5 10;5 12;5 13;5 22;5 23;5 24;5 25;5 26;5 27;5 28)
()
(7 1;7 2;7 3;7 4;7 5;7 6;7 7;7 8;7 9;7 10;7 13;7 14;7 15;7 16;7 17;7 18;7 19;7 20;7 21;7 22;7 23;7..
(8 1;8 2;8 3;8 4;8 5;8 6;8 7;8 8;8 9;8 10;8 13;8 28)
(9 1;9 2;9 3;9 4;9 5;9 6;9 7;9 10;9 13;9 28)
(10 1;10 2;10 3;10 4;10 5;10 6;10 7;10 10;10 13;10 14;10 15;10 16;10 17;10 18;10 19;10 20;10 21;10..
(11 1;11 2;11 3;11 4;11 5;11 6;11 7;11 8;11 9;11 10;11 13;11 14;11 15;11 16;11 17;11 18;11 19;11 2..
()
q)count c:raze til[count map],/:'where each map="#"
199
q)c
1 1
1 2
1 3
1 4
1 5
1 6
1 7
..
```
We pick the first found coordinate as a starting point:
```q
q)queue:1#c
q)queue
1 1
```
We initialize an empty coordinate list for the current shape:
```q
q)cst:()
```
We perform a sub-iteration as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the sub-iteration, we append the current queue content to the shape:
```q
q)cst,:queue
q)cst
1 1
```
We blank out the queue positions on the map, which both acts as a substitute for a visited array and
prevents the shape from being picked up again in a later iteration:
```q
q)map:.[;;:;"."]/[map;queue]
q)map
".............................."
"..#########....##.....#######."
".##########.##.##..#..#######."
".####..####.##.##.....#.#####."
".##########.##.#####..#.#####."
".##########.##........#######."
".............................."
".##########..################."
".##########..#..............#."
".#######..#..#..............#."
".#######..#..################."
".##########..################."
".............................."
```
We find the next coordinates by adding the four main directions' coordinate deltas to the queue
positions:
```q
q)nxts:distinct[raze queue+/:\:(-1 0;0 1;1 0;0 -1)]except cst
q)nxts
0 1
1 2
2 1
1 0
```
We only keep those coordinates that still have `"#"` under them on the map:
```q
q)queue:nxts where"#"=map ./:nxts
q)queue
1 2
2 1
```
The code for the sub-iteration ends here. At the end of the sub-iteration, we have the shape
coordinates in `cst`, while the shape has been scrubbed from the map:
```q
q)cst
1 1
1 2
2 1
1 3
2 2
3 1
1 4
..
q)map
".............................."
"...............##.....#######."
"............##.##..#..#######."
"............##.##.....#.#####."
"............##.#####..#.#####."
"............##........#######."
".............................."
".##########..################."
".##########..#..............#."
".#######..#..#..............#."
".#######..#..################."
".##########..################."
".............................."
```
We sort the coordinates in ascending order and add it to the overall shape collection:
```q
q)shapes,:enlist asc cst
q)shapes
1 1  1 2  1 3  1 4  1 5  1 6  1 7  1 8  1 9  1 10 2 1  2 2  2 3  2 4  2 5  2 6  2 7  2 8  2 9  2 1..
```
The code for the main iteration ends here. At the end of the iteration, we have all the shapes
collected and the map is empty:
```q
q)shapes
`s#(1 1;1 2;1 3;1 4;1 5;1 6;1 7;1 8;1 9;1 10;2 1;2 2;2 3;2 4;2 5;2 6;2 7;2 8;2 9;2 10;3 1;3 2;3 3;..
`s#(1 15;1 16;2 15;2 16;3 15;3 16;4 15;4 16;4 17;4 18;4 19)
`s#(1 22;1 23;1 24;1 25;1 26;1 27;1 28;2 22;2 23;2 24;2 25;2 26;2 27;2 28;3 22;3 24;3 25;3 26;3 27..
`s#(2 12;2 13;3 12;3 13;4 12;4 13;5 12;5 13)
`s#,2 19
`s#(7 1;7 2;7 3;7 4;7 5;7 6;7 7;7 8;7 9;7 10;8 1;8 2;8 3;8 4;8 5;8 6;8 7;8 8;8 9;8 10;9 1;9 2;9 3;..
`s#(7 13;7 14;7 15;7 16;7 17;7 18;7 19;7 20;7 21;7 22;7 23;7 24;7 25;7 26;7 27;7 28;8 13;8 28;9 13..
q)map
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
".............................."
```
We can find out the bounding boxes of each shape by taking the minimum and maximum of each
coordinate list, and subtracting the minium from the maximum, adding 1 to account for the fact that
the coordinates only indicate points inside the shapes:
```q
q)c1:min each shapes
q)c1
1 1
1 15
1 22
2 12
2 19
7 1
7 13
q)c2:max each shapes
q)c2
5  10
4  19
5  28
5  13
2  19
11 10
11 28
q)hw:1+c2-c1
q)hw
5 10
4 5
5 7
4 2
1 1
5 10
5 16
```
Note that `c1` and `c2` do not necessarily refer to points that are inside the respective shape.

We can classify shapes as rectangles where the count of coordinates in the shape is equal to its
area calculated from the width and height:
```q
q)rectind:where isrect:(hw[;0]*hw[;1])=count each shapes
q)rectind
3 4
```
To check which shapes are "L"s and boxes, we generate all four corners of each shape, then check
whether all four corners are part of the shape. A shape is a box if it's not a rectangle but
contains all four corners. Every other shape is a "L".
```q
q)corners:enlist'[c1;c1[;0],'c2[;1];c2[;0],'c1[;1];c2]
q)corners
1 1   1 10  5 1   5 10
1 15  1 19  4 15  4 19
1 22  1 28  5 22  5 28
2 12  2 13  5 12  5 13
2 19  2 19  2 19  2 19
7  1  7  10 11 1  11 10
7  13 7  28 11 13 11 28
q)boxind:where isbox:not[isrect]and all each corners in'shapes
q)boxind
0 2 5 6
q)ellind:where isell:not isrect or isbox
q)ellind
,1
```
Now we have the classification of each shape. We initialize a list to hold the cut counts:
```q
q)cuts:count[shapes]#0N
q)cuts
0N 0N 0N 0N 0N 0N 0N
```
We fill in this list going by shape category. For rectangles, we still take the minimum of the width
and height:
```q
q)cuts[rectind]:min each hw[rectind]
q)cuts
0N 0N 0N 2 1 0N 0N
```
For "L" shapes, we use the three-way choice from part 2. We first have to convert the coordinates to
the horizontal block lengths we used for part 2 to calculate the four dimensions.
```q
q)ws:value count each group shapes[ellind 0][;0]
q)ws
2 2 2 5
q)w:max ws;w2:min ws;h:count ws;h2:sum w=ws;
q)w
5
q)w2
2
q)h
4
q)h2
1i
q)(w;h;w2+h2)
5 4 3
q)min(w;h;w2+h2)
3
```
We apply this as a function to every "L" shape:
```q
    cuts[ellind]:{ws:value count each group x[;0];
        w:max ws;w2:min ws;h:count ws;h2:sum w=ws;
        min(w;h;w2+h2)}each shapes[ellind];

q)cuts
0N 3 0N 2 1 0N 0N
```
Finally, we have the boxes. Each box has four dimensions in each direction: the overall width/height
and the three sections created by the missing area in the box.

We start by grouping the horizontal coordinates by the vertical values:
```q
q)x:shapes boxind 0
q)exec c by r from ([]r:x[;0];c:x[;1])
1| 1 2 3 4 5 6 7 8 9 10
2| 1 2 3 4 5 6 7 8 9 10
3| 1 2 3 4 7 8 9 10
4| 1 2 3 4 5 6 7 8 9 10
5| 1 2 3 4 5 6 7 8 9 10
q)a:value exec c by r from ([]r:x[;0];c:x[;1])
q)a
1 2 3 4 5 6 7 8 9 10
1 2 3 4 5 6 7 8 9 10
1 2 3 4 7 8 9 10
1 2 3 4 5 6 7 8 9 10
1 2 3 4 5 6 7 8 9 10
```
We recalculate the width and height from this representation, and also find which rows are equal to
the first one (in a box, the first row is always full):
```q
q)w:count first a;h:count a;am:a~\:first a;
q)w
10
q)h
5
q)am
11011b
```
We can calculate the vertical dimensions by finding the first and last row that doesn't match the
full row:
```q
q)h1:first where not am;h3:h-1+last where not am;h2:h-h1+h3;
q)h1
2
q)h2
1
q)h3
2
```
We can use a similar strategy to find the horizontal dimensions, this time grouping by the vertical
coordinate values:
```q
q)b:value exec r by c from ([]r:x[;0];c:x[;1]);bm:b~\:first b;
q)b
1 2 3 4 5
1 2 3 4 5
1 2 3 4 5
1 2 3 4 5
1 2 4 5
1 2 4 5
1 2 3 4 5
1 2 3 4 5
1 2 3 4 5
1 2 3 4 5
q)bm
1111001111b
q)w1:first where not bm;w3:w-1+last where not bm;w2:w-w1+w3;
q)w1
4
q)w2
2
q)w3
4
```
Now that we have the dimensions, time to figure out how to cut the box. There are several different
options:
- using only horizontal cuts, which is `h1` and `h3` for the top section and `2*h2` for the middle
  secion (since the two parts count separately due to the gap in the middle)
- using only vertical cuts, analogously to the above, `w1+w3+2*w2`
- using vertical cuts on the left side and horizontal cuts for the rest: `w1` vertical cuts plus
  `h` horizontal cuts (no duplication this time as the vertical cuts take care of the other half)
- using vertical cuts on the right side and horizontal cuts for the rest: `w3+h`
- using horizontal cuts on the top side and vertical cuts for the rest: `h1+w`
- using horizontal cuts on the bottom side and vertical cuts for the rest: `h3+w`
- using horizontal cuts on the top and bottom sides and vertical cuts on the left and right sides:
  the respective "border" size so `h1+h3+w1+w3`

These were enough to solve all inputs. So we put all of the options into a big list and check the
minimum:
```q
q)(h1+h3+2*h2;w1+w3+2*w2;w1+h;w3+h;h1+w;h3+w;h1+h3+w1+w3)
6 12 9 9 12 12 12
q)min(h1+h3+2*h2;w1+w3+2*w2;w1+h;w3+h;h1+w;h3+w;h1+h3+w1+w3)
6
```
We perform this calculation on each box shape to put its cut count into the final list:
```q
    cuts[boxind]:{a:value exec c by r from ([]r:x[;0];c:x[;1]);
        w:count first a;h:count a;am:a~\:first a;
        h1:first where not am;h3:h-1+last where not am;h2:h-h1+h3;
        b:value exec r by c from ([]r:x[;0];c:x[;1]);bm:b~\:first b;
        w1:first where not bm;w3:w-1+last where not bm;w2:w-w1+w3;
        min(h1+h3+2*h2;w1+w3+2*w2;w1+h;w3+h;h1+w;h3+w;h1+h3+w1+w3)}each shapes[boxind];

q)cuts
6 3 6 2 1 6 5
q)sum cuts
29
```
(Unfortunately, the ordering of the shapes is not exactly the same as in the example, as the example
goes in an ad-hoc order, while this solution goes strictly top-to-bottom.)
