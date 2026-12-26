# Breakdown
Example input:
```q
x:"\n"vs"7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3"
```

## Common
The input parsing is done in a common function called `.d6.inp`.

We split the input lines on dashes:
```q
q)a:"-"vs/:x
q)a
,"7" ,"8"
,"6" "9,8"
,"1" "4,6"
,"5" "7,6,2"
,"9" "2,4"
,"3" ,"1"
,"8" ,"3"
```
We split the second elements on commas and convert everything to integers. We put the two parts into
a table and ungroup it such that we have a table with one row per edge.
```q
q)([]k:"J"$a[;0];v:"J"$","vs/:a[;1])
k v
-------
7 ,8
6 9 8
1 4 6
5 7 6 2
9 2 4
3 ,1
8 ,3
q)b:ungroup([]k:"J"$a[;0];v:"J"$","vs/:a[;1])
q)b
k v
---
7 8
6 9
6 8
1 4
1 6
5 7
5 6
5 2
9 2
9 4
3 1
8 3
```
We update the table to include the edges in both directions:
```q
q)c:distinct select k:(k,v),v:(v,k)from b
q)c
k v
---
7 8
6 9
6 8
1 4
1 6
5 7
5 6
5 2
9 2
9 4
3 1
8 3
8 7
9 6
8 6
4 1
6 1
7 5
6 5
2 5
..
```
We group the expanded edge list back into a dictionary, which is the return value of the function:
```q
q)d:exec v by k from c
q)d
1| 4 6 3
2| 5 9
3| 1 8
4| 1 9
5| 7 6 2
6| 9 8 1 5
7| 8 5
8| 3 7 6
9| 2 4 6
```

## Part 1
A shortcut to finding the central node is to start a BFS from all four corners (which have only 2
neighbors). The last element to be visited is the central one.

We initialize an empty visited array and a queue containing all nodes that only have 2 neighbors:
```q
q)visited:()
q)queue:where 2=count each d
q)queue
2 3 4 7
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the iteration, we append the current queue items to the visited array:
```q
q)visited,:queue
q)visited
2 3 4 7
```
We expand each node in the queue, making sure to deduplicate them and remove already visited nodes:
```q
q)queue:distinct raze[d queue]except visited
q)queue
5 9 1 8
```
The code for the iteration ends here. After the iteration, the `visited` list contains the nodes in
order of expansion, of which the last element is the central one.
```q
q)visited
2 3 4 7 5 9 1 8 6
q)last visited
6
```

## Part 2
For this part, we do need to reconstruct the grid, which is not possible using the shortcut from the
part 1 solution. 

The solution function takes two additional parameters: a dictionary for the known light locations
and the ID of the light whose location we are looking for.
```q
q)fpos:1 2 3!(11 20;10 22;12 20)
q)goal:7
```
We parse the input using the helper function:
```q
q)d:.d6.inp x
q)d
1| 4 6 3
2| 5 9
3| 1 8
4| 1 9
5| 7 6 2
6| 9 8 1 5
7| 8 5
8| 3 7 6
9| 2 4 6
```
We initialize an empty grid as a square matrix with the side equal to the square root of the number
of nodes in the graph:
```q
q)grid:{(x,x)#0N}w:`long$sqrt count d
q).Q.s1 each grid
"0N 0N 0N"
"0N 0N 0N"
"0N 0N 0N"
```
We generate the coordinates of all positions in the grid by taking the cross product of the list of
integers up to the grid size:
```q
q)allpos:{x cross x}til[w]
q)allpos
0 0
0 1
0 2
1 0
1 1
1 2
2 0
2 1
2 2
```
We use another BFS to fill the grid, but this time we only expand nodes that have only one possible
neighbor. We initialize the queue to contain only one of the corners chosen arbitrarily:
```q
q)queue:1#where 2=count each d
q)queue
,2
```
We put this node into the grid:
```q
q)grid[0;0]:queue[0]
q).Q.s1 each grid
"2 0N 0N"
"0N 0N 0N"
"0N 0N 0N"
```
We initialize the visited array with the initial queue content already in it:
```q
q)visited:queue
```
We perform the first expansion manually, as the two neighbors of the corner can be placed in either
orientation, so we arbitrarily pick one of the two:
```q
q)queue:d first queue
q)queue
5 9
```
We place these two new nodes into the grid:
```q
q)grid[1;0]:queue 0
q)grid[0;1]:queue 1
q).Q.s1 each grid
"2 9 0N"
"5 0N 0N"
"0N 0N 0N"
```
The queue variable is actually not used any more.

We iterate as long as there is at least one null value in the grid:
```q
    while[any any null grid;
        ...
    ];
```
In the iteration, we find the already occupied positions in the grid:
```q
q)nxtpos:allpos where not null grid ./:allpos
q)nxtpos
0 0
0 1
1 0
```
We expand the nodes by adding the coordinate deltas for all four directions, also storing the node
ID for each source node:
```q
q)nxtpos2:ungroup([]p:grid ./:nxtpos;nxt:nxtpos+/:\:(-1 0;0 1;1 0;0 -1))
q)nxtpos2
p nxt
-------
2 -1 0
2 0  1
2 1  0
2 0  -1
9 -1 1
9 0  2
9 1  1
9 0  0
5 0  0
5 1  1
5 2  0
5 1  -1
```
We filter out the coordinates outside the grid:
```q
q)nxtpos3:select from nxtpos2 where nxt[;0]within (0,w-1),nxt[;1]within(0,w-1)
q)nxtpos3
p nxt
-----
2 0 1
2 1 0
9 0 2
9 1 1
9 0 0
5 0 0
5 1 1
5 2 0
```
We filter out the "next" positions that are already filled, then group the remaining positions by
the ID of the source node:
```q
q)nxtpos4:exec nxt by p from nxtpos3 where null grid ./:nxt
q).Q.s1 each nxtpos4
5| "(1 1;2 0)"
9| "(0 2;1 1)"
```
We look up which nodes are adjacent to each source node and not already in the grid:
```q
q)nxts1:ungroup([]p:key nxtpos4;nxt:d[key nxtpos4]except\:raze grid)
q)nxts1
p nxt
-----
5 7
5 6
9 4
9 6
```
We figure out the positions for the next nodes from the position map, then take the intersection of
the possibilities:
```q
q)select nxtpos4 p by nxt from nxts1
nxt| p
---| ---------------------
4  | ,(0 2;1 1)
6  | ((1 1;2 0);(0 2;1 1))
7  | ,(1 1;2 0)
q)nxts2:select pos:inter/[nxtpos4 p] by nxt from nxts1
q)nxts2
nxt| pos
---| ---------
4  | (0 2;1 1)
6  | ,1 1
7  | (1 1;2 0)
```
We filter the table to those nodes that only have one possible position:
```q
q)nxts3:select from nxts2 where 1=count each pos
q)nxts3
nxt| pos
---| ---
6  | 1 1
```
We fill in the grid with these unambiguous nodes:
```q
q)grid:exec .[;;:;]/[grid;first each pos;nxt]from nxts3
q).Q.s1 each grid
"2 9 0N"
"5 6 0N"
"0N 0N 0N"
```
The code for the iteration ends here. After the iteration, we have the full grid:
```q
q)grid
2 9 4
5 6 1
7 8 3
```
At this point, we don't yet know whether the coordinates provided in `fpos` go row-column or
column-row, so we need to check both possibilities. (There are actually 8 different orientations for
the grid, but this solution only needs to check the order of the coordinates, as horizontal and
vertical flipping will not break the calculation.)

We find the positions of the known nodes and the goal in the grid:
```q
q)grid=/:key[fpos],goal
000b 001b 000b
100b 000b 000b
000b 000b 001b
000b 000b 100b
q)where each/:grid=/:key[fpos],goal
`long$() ,2       `long$()
,0       `long$() `long$()
`long$() `long$() ,2
`long$() `long$() ,0
q)til[w],/:'/:where each/:grid=/:key[fpos],goal
()   ,1 2 ()
,0 0 ()   ()
()   ()   ,2 2
()   ()   ,2 0
q){first raze x}each til[w],/:'/:where each/:grid=/:key[fpos],goal
1 2
0 0
2 2
2 0
```
We cache both these coordinates and their reversed versions:
```q
q)gposs:{(x;reverse each x)}{first raze x}each til[w],/:'/:where each/:grid=/:key[fpos],goal
q).Q.s1 each gposs
"(1 2;0 0;2 2;2 0)"
"(2 1;0 0;2 2;0 2)"
```
We find the ordering of both the first and the second component of the real coordinates:
```q
q)vfpos:value fpos
q)xord:iasc vfpos[;0]
q)yord:iasc vfpos[;1]
q)xord
1 0 2
q)yord
0 2 1
```
We find the coordinate deltas for both components of the real coordinates:
```q
q)dlt:{(y[1;x]-y[0;x];y[2;x]-y[1;x];y[2;x]-y[0;x])}
q)xdlt:dlt[0;vfpos xord]
q)ydlt:dlt[1;vfpos yord]
q)xdlt
1 1 2
q)ydlt
0 2 2
```
We find the coordinate deltas of the grid coordinates put into the same order as indicated by the
ordering of the real coordinates:
```q
q)g0dlt:dlt[0]each gposs@\:xord
q)g1dlt:dlt[1]each gposs@\:yord
q)g0dlt
1 1 2
2 0 2
q)g1dlt
0 -2 -2
1 -2 -1
```
We find the ratios between the real and grid coordinates (this is where horizontal and vertical
flipping is accounted for - all that happens when they apply is the ratio being negative):
```q
q)xrat:g0dlt%\:xdlt
q)yrat:g1dlt%\:ydlt
q)xrat
1 1 1
2 0 1
q)yrat
   -1 -1
0w -1 -0.5
```
If `fpos` includes points that share a coordinate value, the delta between them will be zero, so
dividing by it results in null or infinity values in the ratios. However, the non-null deltas will
all be the same value. So we check how many deltas there are for the two possible interpretations
of the coordinates:
```q
q)distinct each xrat except\:0n
,1f
2 0 1f
q)xcorr:1=count each distinct each xrat except\:0n
q)xcorr
10b
q)distinct each yrat except\:0n
,-1f
0w -1 -0.5
q)ycorr:1=count each distinct each yrat except\:0n
q)ycorr
10b
```
The correct interpretation is the one where both `xcorr` and `ycorr` are true. We assert that there
is exactly one such position.
```q
q)goods:where xcorr and ycorr
q)goods
,0
q)if[1<>count goods;{'x}"nyi"]
q)good:first goods
q)good
0
```
Now that we know which grid coordinate maps to which real coordinate, we extract the correct set of
grid coordinates and calculate the scaling factors:
```q
q)gpos:gposs good
q)gpos
1 2
0 0
2 2
2 0
q)xscale:first xrat[good]except 0n
q)xscale
1f
q)yscale:first yrat[good]except 0n
q)yscale
-1f
q)scale:(xscale;yscale)
q)scale
1 -1f
```
We can now use the known real coordinates and the scaling factor to map the grid coordinates of the
goal node to their real counterparts:
```q
q)vfpos[0]
11 20
q)gpos[0]*scale
1 -2f
q)vfpos[0]-gpos[0]*scale
10 22f
q)gpos[3]*scale
2 -0f
q)(vfpos[0]-gpos[0]*scale)+gpos[3]*scale
12 22f
```
The answer is a string containing the two coordinates joined by a comma.
```q
q)","sv string(vfpos[0]-gpos[0]*scale)+gpos[3]*scale
"12,22"
```
Note that for the real input, we need to use alternative values for `fpos` and `goal`:
```q
    d6p2[1 2 3!(47 30;29 59;56 35);2026;x]
```
