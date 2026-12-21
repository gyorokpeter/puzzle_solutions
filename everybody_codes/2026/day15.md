# Breakdown
Example input:
```q
x:()
x,:enlist"#####################################################"
x,:enlist"#.@.........#................#.....................##"
x,:enlist"#.#########@#.##############.#.###################.##"
x,:enlist"#.#.......#.#.##..........##.#.###..@..@......@###.##"
x,:enlist"#.#.#####.#.#.##.########.##.#.###@###########.###.##"
x,:enlist"#.#.#@@@#.#.#.##.##....##.##@#.###.###.....###.###.##"
x,:enlist"#.#.#.#.#.#.#.##.##.##.##.##.#.###.###.###.###.###.##"
x,:enlist"S...................................................E"
x,:enlist"#.#.#.#.#.#.#.##.##.##.##.##.#.###.###.###.###.###@##"
x,:enlist"#.#.#...#.#.#.##@##.@..##.##.#.###.###@....###.###.##"
x,:enlist"#.#.#####.#.#.##.########.##.#.###.###########.###.##"
x,:enlist"#.#.......#.#.##..@.......##.#.###.............###.##"
x,:enlist"#.#########.#.##############.#.###################.##"
x,:enlist"#...........#................#................@....##"
x,:enlist"#####################################################"
```

## Input parsing
We take advantage of the fact that the `S` and `E` appear at fixed locations on the map and this
also happens to be the same height as the "section" separators (the vertical lines that don't have
any path going through them except in the center). So we use a 2D search to find these two
characters and replace them with empty space.
```q
q)a0:flip x
q)raze til[count a0],/:'where each a0 in"SE"
0  7
52 7
q)a:.[;;:;"."]/[a0;raze til[count a0],/:'where each a0 in"SE"]
q)a
"#######.#######"
"#.............#"
"#@#####.#####.#"
"#.#.........#.#"
"#.#.###.###.#.#"
"#.#.#@....#.#.#"
"#.#.#@#.#.#.#.#"
"#.#.#@....#.#.#"
"#.#.###.###.#.#"
"#.#.........#.#"
"#.#####.#####.#"
"#.@...........#"
"#######.#######"
..
```
This logic is in the function `.d15.inp`.

## Common
A common function is used to solve all parts.

The idea is to first convert the non-branching sections of the map into edges with weights and
resource counts, then use Dijkstra's algorithm to find the shortest path from start to finish that
satisfies the resource gathering requirements. For part 1, we don't care about the individual
resources, so we give each resource edge an identifier that we can add to a list of visited edges,
and only consider a path valid if it has visited all of the resource edges. For parts 2 and 3, we
keep the number of resources, and in effect the resources collected so far become a coordinate of
the graph nodes.

For part 3, we would expect that there is a loop in the graph that can be visited over and over to
provide the most efficient resource gain. However, finding the loop directly would be rather complex
as each resource count might require a different lead-in and lead-out, the loop might not be trivial
(may require travelling between non-adjacent edges) etc. However, since we already know we can
calculate the step count for every resource count up to 2026, we can try to find a cycle in the
deltas of the turn counts in that series, since those should reflect taking the loop more and more
times, no matter what the exact route is.

The common function takes two parameters: the part (1, 2 or 3) and the map section.
```q
q)part:1
q)sect:.d15.inp x
```
We generate the start coordinates by fixing the first coordinate to 0 and finding the only dot in
the first line of the section:
```q
q)sc:0,first where"."=first sect
q)sc
0 7
```
We do the same for the end coordinates:
```q
q)ec:(count[sect]-1),first where"."=last sect
q)ec
52 7
```
We generate neighbor arrays by rotating the map in every direction by one:
```q
q)nbr:(1 rotate/:sect;-1 rotate/:sect;1 rotate sect;-1 rotate sect)
q)nbr
"######.########" ".............##" "@#####.#####.##" ".#.........#.##" ".#.###.###.#.##" ".#.#@....
"########.######" "##............." "##@#####.#####." "##.#.........#." "##.#.###.###.#." "##.#.#@..
"#.............#" "#@#####.#####.#" "#.#.........#.#" "#.#.###.###.#.#" "#.#.#@....#.#.#" "#.#.#@#..
"#######.#######" "#######.#######" "#.............#" "#@#####.#####.#" "#.#.........#.#" "#.#.###..
```
We find the junctions by looking for tiles with a dot and more than two neighbors being either dots
or resources:
```q
q)isjnc:(sect=".")and 2<sum nbr in".@"
q)isjnc
000000000000000b
000000010000000b
000000000000000b
000000010000000b
000000000000000b
000000010000000b
..
```
We generate the list of "interesting" coordinates from the start, end and junction coordinates
(using a 2D search to find the junctions):
```q
q)jnc:enlist[sc],({raze til[count x],/:'where each x}isjnc),enlist[ec]
q)jnc
0  7
1  7
3  7
5  7
7  7
9  7
11 7
13 7
16 7
19 7
22 7
25 7
28 7
30 7
34 7
38 7
42 7
46 7
50 7
52 7
```
We use a BFS to find the edges with the junctions as endpoints. We initialize a queue with all the
junctions, also storing the previous position (which is null for the starting positions), a start
node ID, and the resource count and length:
```q
q)queue:([]pos:jnc;prv:count[jnc]#enlist 0N 0N;s:til count jnc;rs:0;len:0)
q)queue
pos  prv s  rs len
------------------
0  7     0  0  0
1  7     1  0  0
3  7     2  0  0
5  7     3  0  0
7  7     4  0  0
..
```
We also initialize a list to hold the edges:
```q
q)edge:()
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the iteration, we expand each node by adding the coordinate deltas for all four directions, also
increasing the lengths by 1:
```q
q)queue:update len+1, nxts:pos+/:\:(-1 0;0 1;1 0;0 -1) from queue
q)queue
pos  prv s  rs len nxts
--------------------------------------
0  7     0  0  1   -1 7 0  8 1  7 0  6
1  7     1  0  1   0 7  1 8  2 7  1 6
3  7     2  0  1   2 7  3 8  4 7  3 6
5  7     3  0  1   4 7  5 8  6 7  5 6
7  7     4  0  1   6 7  7 8  8 7  7 6
..
```
We flatten the table such that each new node gets its own row. We can't use `ungroup` here because
`pos` is a list.
```q
q)queue:raze{(enlist[`nxts]_x),/:([]nxt:x`nxts)}each queue
q)queue
pos prv s rs len nxt
---------------------
0 7     0 0  1   -1 7
0 7     0 0  1   0  8
0 7     0 0  1   1  7
0 7     0 0  1   0  6
1 7     1 0  1   0  7
1 7     1 0  1   1  8
1 7     1 0  1   2  7
1 7     1 0  1   1  6
..
```
We delete every new node that would be the same as the previous node, as we can't turn back:
```q
q)queue:delete from queue where nxt~'prv
q)queue
pos prv s rs len nxt
---------------------
0 7     0 0  1   -1 7
0 7     0 0  1   0  8
0 7     0 0  1   1  7
0 7     0 0  1   0  6
1 7     1 0  1   0  7
1 7     1 0  1   1  8
1 7     1 0  1   2  7
1 7     1 0  1   1  6
..
```
We check if there are any goal nodes that we would expand into:
```q
q)goal:select from queue where nxt in jnc
q)goal
pos prv s rs len nxt
--------------------
0 7     0 0  1   1 7
1 7     1 0  1   0 7
```
If there are, we figure out the ID of the end node for the edge and add the edge to the edges list,
but only in one direction, where the ID of the start node is less than that of the end:
```q
q)edge,:select from (select s,t:jnc?nxt,rs,len from goal) where s<t
q)edge
s t rs len
----------
0 1 0  1
```
We delete any next node that would end up in a junction:
```q
q)queue:delete from queue where nxt in jnc
q)queue
pos prv s rs len nxt
---------------------
0 7     0 0  1   -1 7
0 7     0 0  1   0  8
0 7     0 0  1   0  6
1 7     1 0  1   1  8
1 7     1 0  1   2  7
1 7     1 0  1   1  6
3 7     2 0  1   2  7
3 7     2 0  1   3  8
..
```
We delete any next node that would lead into a wall or off the map (since out-of-bounds indexing
results in a space character):
```q
q)queue:delete from queue where (sect ./:nxt)in" #"
q)queue
pos  prv s rs len nxt
----------------------
1  7     1 0  1   1  8
1  7     1 0  1   2  7
1  7     1 0  1   1  6
3  7     2 0  1   2  7
3  7     2 0  1   3  8
3  7     2 0  1   4  7
3  7     2 0  1   3  6
..
```
We increase the resource count for any next node that is on a `@` character:
```q
q)queue:update rs:rs+1 from queue where "@"=sect ./:nxt
q)queue
pos  prv s rs len nxt
----------------------
1  7     1 0  1   1  8
1  7     1 0  1   2  7
1  7     1 0  1   1  6
3  7     2 0  1   2  7
3  7     2 0  1   3  8
3  7     2 0  1   4  7
3  7     2 0  1   3  6
..
```
We update the queue to replace the current position by the next position and the previous position
by the current position:
```q
q)queue:delete nxt from update prv:pos,pos:nxt from queue
q)queue
pos  prv  s rs len
------------------
1  8 1  7 1 0  1
2  7 1  7 1 0  1
1  6 1  7 1 0  1
2  7 3  7 2 0  1
3  8 3  7 2 0  1
4  7 3  7 2 0  1
3  6 3  7 2 0  1
..
```
The code for the iteration ends here. At the end of the iteration, we have the full list of edges:
```q
q)edge
s  t  rs len
------------
0  1  0  1
1  2  0  2
2  3  0  2
3  4  0  2
4  5  0  2
5  6  0  2
6  7  0  2
..
```
If we are in part 1, we do a transformation to the `rs` column such that it contains an increasing
ID for the resource rather than the count:
```q
q)if[part=1;edge:update rs:1+til count rs from edge where 0<rs]
q)select from edge where 0<rs
s  t  rs len
------------
3  4  1  6
9  10 2  7
15 16 3  8
8  11 4  17
14 17 5  20
1  6  6  22
7  12 7  27
13 18 8  32
```
We update the edge list by adding an edge ID:
```q
q)edge:update e:i from edge
q)edge
s  t  rs len e
---------------
0  1  0  1   0
1  2  0  2   1
2  3  0  2   2
3  4  0  2   3
4  5  0  2   4
..
```
We find the highest resource ID. This is only used for part 1.
```q
q)rsc:exec max rs from edge
q)rsc
8
```
We create an alternative version of the edge list with the `rs` and `len` columns renamed (since we
want to reuse these names in the queue):
```q
q)edge2:([rs:`rs1;len:`len1])xcol edge,update s:t,t:s from edge
q)edge2
s  t  rs1 len1 e
-----------------
0  1  0   1    0
1  2  0   2    1
2  3  0   2    2
3  4  0   2    3
4  5  0   2    4
..
```
We find the ID of the end node from the number of junctions:
```q
q)end:count[jnc]-1
q)end
19
```
We initialize a queue with a single element in the start node. Each queue element records the
previous node, previous edge, length, resources and previous resources. For part 1, the "resources"
fields are boolean lists indicating which resource has been collected. For parts 2 and 3, it's just
a counter.
```q
q)queue:enlist([pos:0;prve:0N;prv:0N;len:0;rs:$[part=1;rsc#0b;0];prvrs:$[part=1;`boolean$();0N]])
q)queue
pos prve prv len rs        prvrs
--------------------------------------
0            0   00000000b `boolean$()
```
We initialize the "visited array" that is keyed by the node ID and resources, and contains the
shortest path length and the previous position and resources (which would allow reconstructing the
path for debugging purposes):
```q
q)plen:2!enlist([pos:0;rs:$[part=1;rsc#0b;0];len:0;prv:0N;prvrs:$[part=1;`boolean$();0N]])
q)plen
pos rs       | len prv prvrs
-------------| -------------------
0   00000000b| 0       `boolean$()
```
We also initialize a table of the best path lengths for each number of resources collected. This is
only used for part 3.
```q
q)best:([rs:`long$()]len:`long$())
q)best
rs| len
--| ---
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the iteration, we select the node(s) with the shortest length to expand:
```q
q)nxts:select from queue where len=min len
q)nxts
pos prve prv len rs        prvrs
--------------------------------------
0            0   00000000b `boolean$()
```
We check if any of the nodes to expand is a goal node. The condition is different between the parts,
so there is a conditional inside the condition of the `if`. For part 1, we check if all elements of
`rs` are true, for parts 2 and 3, we check if `rs` is at least 2026.
```q
    goal:$[part=1;
        select from nxts where pos=end,all each rs;
        select from nxts where pos=end,rs>=2026];

q)goal
pos prve prv len rs prvrs
-------------------------
```
We reach the goal if there is at least one node that passes the check.
```q
    if[count goal:...;
        ...
    ];
```
For parts 1 and 2, we return the minimum length from the list of nodes that reached the goal:
```q
    :exec min len from goal
```
For part 3, see the details in the part 3 section.

If we are in part 3, we additionally perform a check for expanded nodes that reach the goal with any
resource count. We add them to the `best` table mentioned above.
```q
    if[part=3;if[count goal:select from nxts where pos=end;
        best,:select min len by rs from goal;
    ]];
```
The next part is actually expanding the nodes. We delete the nodes from the queue that were picked
for expansion:
```q
q)queue:delete from queue where len=min len
q)queue
pos prve prv len rs prvrs
-------------------------
```
We find all the edges for each of the nodes being expanded:
```q
q)nxts:update nxt:{[e;pos]select from e where s=pos}[edge2]each pos from nxts
q)nxts
pos prve prv len rs        prvrs       nxt
------------------------------------------------------------------------
0            0   00000000b `boolean$() +`s`t`rs1`len1`e!(,0;,1;,0;,1;,0)
```
We flatten the table such that each edge gets its own row:
```q
q)nxts:raze(enlist[`nxt]_nxts),/:'nxts`nxt
q)nxts
pos prve prv len rs        prvrs       s t rs1 len1 e
-----------------------------------------------------
0            0   00000000b `boolean$() 0 1 0   1    0
```
We filter the edges that would go back to the previous edge, then update the previous node and edge
fields:
```q
q)nxts:delete e from update prvrs:rs,prve:e from delete from nxts where e=prve
q)nxts
pos prve prv len rs        prvrs     s t rs1 len1
-------------------------------------------------
0   0        0   00000000b 00000000b 0 1 0   1
```
We update the resource field: for part 1, we set the elements of `rs` corresponding to non-zero `rs`
values in the edges; for the other parts, we add the resource count of the edge to `rs`.
```q
q)nxts:$[part=1;update rs:@[;;:;1b]'[rs;rs1-1] from nxts where 0<rs1;update rs:rs+rs1 from nxts]
q)nxts
pos prve prv len rs        prvrs     s t rs1 len1
-------------------------------------------------
0   0        0   00000000b 00000000b 0 1 0   1
```
We generate a second view of the expanded nodes by replacing the current position with `t` and
adding the edge's length to `len`:
```q
q)nxts2:select pos:t,prve,prv:pos,len+len1,rs,prvrs from nxts
q)nxts2
pos prve prv len rs        prvrs
------------------------------------
1   0    0   1   00000000b 00000000b
```
We update the best paths seen for the nodes where the length is the shortest in the expanded nodes.
Note that we also need to filter to up to one row per node to avoid exploding the number of elements
in `plen`.
```q
q)plen:2!select from(0!plen),(delete prve from nxts2) where len=(min;len)fby([]pos;rs),i=(min;i)fby([]pos;rs)
q)plen
pos rs       | len prv prvrs
-------------| -------------------
0   00000000b| 0       `boolean$()
1   00000000b| 1   0   00000000b
```
We delete the expanded nodes where the length is longer than the best seen so far, and put the
remaining nodes back into the queue:
```q
q)queue,:distinct delete from nxts2 where len>plen[([]pos;rs);`len]
q)queue
pos prve prv len rs        prvrs
------------------------------------
1   0    0   1   00000000b 00000000b
```
For parts 2 and 3, we can improve the run time by cleaning up the `plen` variable a bit, by dropping
the entries for a lower `rs` value than the minimal one in the queue, since `rs` can only ever
increase:
```q
    if[part>=2;plen:delete from plen where rs<exec min rs from queue]
```
The code for the iteration ends here. Normally, we shouldn't end up after the iteration, since that
would mean the goal is unreachable.

This logic is in the function `.d15.sect` (the name comes from the ill-fated optimization idea that
ended up only applying to part 1).

## Part 1
We can break up the map to pieces at the choke points. Since we only visit each edge at most once,
there should be no instances of having to go backwards through a choke point, as that part should be
possible to cut out of the solution to get a shorter total length.

We pre-process the input using the common function:
```q
q)a:.d15.inp x
q)a
"#######.#######"
"#.............#"
"#@#####.#####.#"
"#.#.........#.#"
"#.#.###.###.#.#"
"#.#.#@....#.#.#"
"#.#.#@#.#.#.#.#"
"#.#.#@....#.#.#"
..
```
We find the choke points by looking for lines with only one dot character:
```q
q)cs:distinct (0,where 1=sum each"."=a),count[a]-1
q)cs
0 12 29 51 52
```
We cut the input into sections, using the locations of the choke points as the beginning and the
same list with its first element cut off as the end:
```q
q)b:(-1_cs)_'(1+1_cs)#\:a
q)b
("#######.#######";"#.............#";"#@#####.#####.#";"#.#.........#.#";"#.#.###.###.#.#";"#.#.#@..
("#######.#######";"#.............#";"#.#####.#####.#";"#.#####.#####.#";"#.#......@..#.#";"#.#.##..
("#######.#######";"#.............#";"#.#####.#####.#";"#.#####.#####.#";"#.#####.#####.#";"#.#.@...
("#######.#######";"#######.#######")
```
Note that we make sure to add the choke point at the end, such that there is an overlap if we were
to put the sections back together. This way, we can pass the sections to the common `.d15.sect`
function and sum the results.
```q
q).d15.sect[1]each b
40 65 78 1
q)sum .d15.sect[1]each b
184
```

## Part 2
We pre-process the input using the `.d15.inp` common function, then pass it to the common
`.d15.sect` function.
```q
q).d15.sect[2;.d15.inp x]
5448
```

## Part 3
The form of invoking the common functions is the same as part 2, but passing in 3 as `part` triggers
special logic in the `.d15.sect` function.
```q
q)part:3
q)sect:.d15.inp x
```
We follow the logic of `.d15.sect` until there are elements in the `goal` list.
```q
q)goal
pos prve prv len  rs   prvrs
----------------------------
19  8    18  5448 2026 2026
```
At this point, the `best` variable is also filled with the shortest path lengths for each resource
count:
```q
q)best
rs| len
--| ---
0 | 52
1 | 56
3 | 56
2 | 60
4 | 60
5 | 64
6 | 64
7 | 64
..
```
The goal now is to find a cycle in the deltas between the shortest lengths and then extend it to
find the value for `rs=202620262026`.

The elements in `best` may be out of order. We record them when expanding nodes that arrive at the
goal position, which goes in the order of increasing length, even though it may be possible to get
more resources with a shorter path. So we put the table in ascending order, and get the lengths for
the rows where `rs` is equal to the row index (`i`). The practical effect of this filtering is that
if there is a gap in the table (which may happen near the end or for malicious inputs where it's not
possible to get exactly the given number of resources), we cut off the part after the gap. (For
malicious inputs this will likely cause an error or an incorrect answer, but the real input is
well-formed.)
```q
q)seq:exec len from `rs xasc best where i=rs
q)seq
52 56 60 56 60 64 64 64 68 72 72 76 80 80 84 88 88 92 96 96 100 104 104 108 112 112 116 120 120 12..
```
We cache the deltas of the length sequence:
```q
q)dseq:deltas seq
q)dseq
52 4 4 -4 4 4 0 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 ..
```
We try each possible period. As a precaution, the period should be at least 10. It cannot be longer
than half of the sequence length.
```q
q)pper:10+til[-10+count[dseq]div 2]
q)pper
10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42..
q)count pper
1002
```
We try each period by taking that many elements from the end of the sequence, then taking that many
elements once again from the remaining part. A sequence is valid if these two parts match. As
another precaution, we take the longest of the valid periods, even if this is actually a multiple
of the shortest cycle, just to avoid detecting a short repetition of a subsequence of the cycle as
the full cycle.
```q
q)pper where(pper#'neg[2*pper]#\:dseq)~'neg[pper]#\:dseq
12 15 18 21 24 27 30 33 36 39 42 45 48 51 54 57 60 63 66 69 72 75 78 81 84 87 90 93 96 99 102 105 ..
q)period:max pper where(pper#'neg[2*pper]#\:dseq)~'neg[pper]#\:dseq
q)period
1008
```
We set the starting point of the period to one position before the one we get by subtracting the
period from the sequence length. The -1 is because the sequence contains the deltas, but we need to
add those on top of the actual lengths to get the length we need. The first element that we find
according to the period is the delta that we need to add on top of the length before that position.
```q
q)pstart:-1+count[dseq]-period
q)pstart
1016
```
We also get the cycle content itself by taking the number of elements from the delta sequence
according to the period:
```q
q)pcont:neg[period]#dseq
q)pcont
4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 ..
```
We get the length at the start of the cycle by indexing into the original length list:
```q
q)len1:seq pstart
q)len1
2756
```
We get the delta from a single cycle by summing the deltas in the cycle:
```q
q)len2:sum pcont
q)len2
2688
```
We figure out how many cycles we need by dividing the difference between the goal resource count and
`pstart` by the period:
```q
q)ps:(202620262026-pstart)div period
q)ps
201012163
```
We find the length after this many cycles plus the lead-in:
```q
q)len3:len1+ps*len2
q)len3
540320696900
```
We also find the length of the last section (an incomplete cycle) by taking the `mod` of the above
division and taking that many elements from the cycle:
```q
q)((202620262026-pstart)mod period)#pcont
4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 0 4 4 ..
q)len4:sum ((202620262026-pstart)mod period)#pcont
q)len4
1884
```
The answer is the sum of the last two lengths calculated:
```q
q)len3+len4
540320698784
```
