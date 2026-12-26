# Breakdown
Example input:
```q
x:"\n"vs"Room \"T\":\n\n92tt9\n2929t\nTTt2T\nttt29\n99t9t\n\n##.##\n##..#\n..#..\n#...#\n##.##\n\n"
x,:"\n"vs"Room \"t\":\n\nt9tt9\n9t2tt\nt9t9t\ntt22t\n9tt29\n\n##.##\n##..#\n..#..\n#..##\n##.##\n\n"
x,:"\n"vs"Room \"9\":\n\n92229\nttt9t\nt2ttt\nt9t29\n9tt9t\n\n##.##\n###.#\n..#..\n#.###\n##.##\n\n"
x,:"\n"vs"Room \"2\":\n\n92299\n222t2\n222t2\n9t222\n29229\n\n##.##\n#..##\n..#..\n##..#\n##.##"
```
The input (both example and real) has the useful property that each room can only be entered at the
middle of each edge. The recursive maps also have this property, although it is not immediately
obvious. This means we can reduce each room to a set of connections between edges with their path
length, then use the resulting map to find the shortest paths on the next level.

We cut the input on the empty lines (adding an artificial empty line at the beginning to make sure
the first section is not dropped), then we further cut the list into sublists of length 4, such that
each element represents a single room:
```q
q)a:4 cut{1_/:(where 0=count each x)cut x}enlist[""],x
q)a
(,"Room \"T\":";("92tt9";"2929t";"TTt2T";"ttt29";"99t9t");("##.##";"##..#";"..#..";"#...#";"##.##"..
(,"Room \"t\":";("t9tt9";"9t2tt";"t9t9t";"tt22t";"9tt29");("##.##";"##..#";"..#..";"#..##";"##.##"..
(,"Room \"9\":";("92229";"ttt9t";"t2ttt";"t9t29";"9tt9t");("##.##";"###.#";"..#..";"#.###";"##.##"..
(,"Room \"2\":";("92299";"222t2";"222t2";"9t222";"29229");("##.##";"#..##";"..#..";"##..#";"##.##"))
```
We extract the room IDs from the first element for each room:
```q
q)id:a[;0;0;6]
q)id
"Tt92"
```
We extract the recursive and mundane maps:
```q
q)rm:a[;1]
q)rm
"92tt9" "2929t" "TTt2T" "ttt29" "99t9t"
"t9tt9" "9t2tt" "t9t9t" "tt22t" "9tt29"
"92229" "ttt9t" "t2ttt" "t9t29" "9tt9t"
"92299" "222t2" "222t2" "9t222" "29229"
q)mm:a[;2]
q)mm
"##.##" "##..#" "..#.." "#...#" "##.##"
"##.##" "##..#" "..#.." "#..##" "##.##"
"##.##" "###.#" "..#.." "#.###" "##.##"
"##.##" "#..##" "..#.." "##..#" "##.##"
```
We generate the links from the mundane maps in a nested function.
```q
    mlink:{[map] ... };

q)map:mm 0
q)map
"##.##"
"##..#"
"..#.."
"#...#"
"##.##"
```
In the nested function, we use BFS to find paths between the four edges.

We find the start points by looking for dots and checking whether they fall on the border:
```q
q)start:raze til[count map],/:'where each map="."
q)start
0 2
1 2
1 3
2 0
2 1
2 3
2 4
3 1
3 2
3 3
4 2
q)start:(start where start[;0]=0),(start where start[;1]=0),(start where start[;0]=count[map]-1),start where start[;1]=count[first map]-1
q)start
0 2
2 0
4 2
2 4
```
We initialize a queue with the start positions. We include a character indicating which edge of the
room it is, as well as the previous position to avoid backtracking.
```q
q)queue:([]orig:"ULDR";pos:start;ppos:count[start]#enlist 0N 0N)
q)queue
orig pos ppos
-------------
U    0 2
L    2 0
D    4 2
R    2 4
```
We initialize a list to store the links and a step counter:
```q
q)links:()
q)step:0
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
If we aren't yet at the first step, we check if there are any items in the queue that are in one of
the start positions. If so, we look up which start position it is and add the relevant mappings to
the `links` list.
```q
    if[step;if[count done:select from queue where pos in\:start;
        links,:exec(;;)'[orig;"ULDR"start?pos;step] from done]];
```
We increment the step counter:
```q
q)step+:1
q)step
1
```
We expand the nodes by adding the coordinate deltas to all positions:
```q
q)nxts:update npos+pos from raze queue,/:\:([]npos:(-1 0;0 1;1 0;0 -1))
q)nxts
orig pos ppos npos
-------------------
U    0 2      -1 2
U    0 2      0  3
U    0 2      1  2
U    0 2      0  1
L    2 0      1  0
L    2 0      2  1
L    2 0      3  0
L    2 0      2  -1
..
```
We drop any expanded nodes that would backtrack or end up on a blocked tile:
```q
q)nxts:select from nxts where not npos~'ppos
q)nxts:select from nxts where "."=map ./:npos
q)nxts
orig pos ppos npos
------------------
U    0 2      1 2
L    2 0      2 1
D    4 2      3 2
R    2 4      2 3
```
We commit the new nodes by shifting the position columns:
```q
q)queue:select distinct orig,pos:npos,ppos:pos from nxts
q)queue
orig pos ppos
-------------
U    1 2 0 2
L    2 1 2 0
D    3 2 4 2
R    2 3 2 4
```
After the iteration, we have all the links, which is the return value of this function.
```q
q)links
"U" "R" 4
"L" "D" 4
"D" "R" 4
"D" "L" 4
"R" "U" 4
"R" "D" 4
"U" "D" 6
"L" "R" 6
"D" "U" 6
"R" "L" 6
"U" "L" 8
"L" "U" 8
```
We call the nested function on all of the mundane maps and put the results into a dictionary:
```q
q)mlinks:id!mlink each mm
q)mlinks
T| (("U";"R";4);("L";"D";4);("D";"R";4);("D";"L";4);("R";"U";4);("R";"D";4);("U";"D";6);("L";"R";6..
t| (("U";"R";4);("L";"D";4);("D";"L";4);("R";"U";4))
9| ()
2| (("U";"L";4);("L";"U";4);("D";"R";4);("R";"D";4))
q)
```
For the second phase, we use another nested function to generate the edge-to-edge mappings from a
recursive map and the links dictionary in the same form as the one we generated above:
```q
    rlink:{[olinks;map] ... };

q)olinks:mlinks
q)map:rm 0
q)map
"92tt9"
"2929t"
"TTt2T"
"ttt29"
"99t9t"
```
In the nested function, we use Dijkstra's algorithm to find the mappings (since the edge lengths are
no longer constant). The graph nodes will include not just the position but also which edge of that
tile we are at.

We initialize the start positions. We don't rely on the assumption that only the middle tile can be
entered, but the iteration will filter these out anyway.
```q
    start:(til[count map],\:0,"L"),(0,/:til[count map 0],\:"U"),
        (til[count map],\:(count[map 0]-1),"R"),(count[map]-1),/:til[count map],\:"D";

q)start
q)start
0 0 "L"
1 0 "L"
2 0 "L"
3 0 "L"
4 0 "L"
0 0 "U"
0 1 "U"
0 2 "U"
0 3 "U"
0 4 "U"
..
```
We initialize a links list and the visited "array", and a queue containing the start positions (we
have to use a visited array this time, unlike the first phase, as now there can be loops, so a
simple backtrack check won't suffice):
```q
q)links:([]s:();t:();d:0)
q)visited:([]orig:();pos:())
q)queue:([]orig:start;pos:start;d:0)
q)queue
orig    pos     d
-----------------
0 0 "L" 0 0 "L" 0
1 0 "L" 1 0 "L" 0
2 0 "L" 2 0 "L" 0
3 0 "L" 3 0 "L" 0
4 0 "L" 4 0 "L" 0
0 0 "U" 0 0 "U" 0
0 1 "U" 0 1 "U" 0
0 2 "U" 0 2 "U" 0
0 3 "U" 0 3 "U" 0
0 4 "U" 0 4 "U" 0
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the iteration, we pick the items with the shortest path length for expansion:
```q
q)nxts:select from queue where d=min d
q)nxts
orig    pos     d
-----------------
0 0 "L" 0 0 "L" 0
1 0 "L" 1 0 "L" 0
2 0 "L" 2 0 "L" 0
3 0 "L" 3 0 "L" 0
4 0 "L" 4 0 "L" 0
..
```
We add the respective positions to the visited array:
```q
q)visited,:select orig,pos from nxts
q)visited
orig    pos
---------------
0 0 "L" 0 0 "L"
1 0 "L" 1 0 "L"
2 0 "L" 2 0 "L"
3 0 "L" 3 0 "L"
4 0 "L" 4 0 "L"
..
```
We delete the selected nodes from the queue:
```q
q)queue:delete from queue where d=min d
q)queue
orig pos d
----------
```
We check if the selected nodes include any that are in one of the start positions, but only if the
path length is greater than zero. If we find any, we add the respective links to the list.
```q
    if[count done:select from nxts where pos in start,d>0;
        links,:select s:orig,t:pos,d from done];
```
There are two kinds of expansion in this function. The first is for traversing through a tile using
one of its links between edges. We expand the nodes by looking up all the links for the positions of
the nodes in the queue:
```q
q)nxts1
orig    pos     d npos
---------------------------
1 0 "L" 1 0 "L" 0 "U" "L" 4
1 0 "L" 1 0 "L" 0 "L" "U" 4
1 0 "L" 1 0 "L" 0 "D" "R" 4
1 0 "L" 1 0 "L" 0 "R" "D" 4
2 0 "L" 2 0 "L" 0 "U" "R" 4
..
```
We still have all the edge mappings combined with every position in the selected nodees, even if
they mismatch. So we delete the mismatching entries:
```q
q)nxts1:delete from nxts1 where pos[;2]<>npos[;0]
q)nxts1
orig    pos     d npos
---------------------------
1 0 "L" 1 0 "L" 0 "L" "U" 4
2 0 "L" 2 0 "L" 0 "L" "D" 4
2 0 "L" 2 0 "L" 0 "L" "R" 6
2 0 "L" 2 0 "L" 0 "L" "U" 8
3 0 "L" 3 0 "L" 0 "L" "D" 4
0 1 "U" 0 1 "U" 0 "U" "L" 4
..
```
We update the path lengths:
```q
q)nxts1:update npos:(pos[;0 1],'npos[;1]),d+npos[;2] from nxts1
q)nxts1
orig    pos     d npos
-------------------------
1 0 "L" 1 0 "L" 4 1 0 "U"
2 0 "L" 2 0 "L" 4 2 0 "D"
2 0 "L" 2 0 "L" 6 2 0 "R"
2 0 "L" 2 0 "L" 8 2 0 "U"
3 0 "L" 3 0 "L" 4 3 0 "D"
0 1 "U" 0 1 "U" 4 0 1 "L"
..
```
We drop any nodes that end up in already visited positions:
```q
q)nxts1:delete from nxts1 where ([]orig;pos:npos) in visited
q)nxts1
orig    pos     d npos
-------------------------
1 0 "L" 1 0 "L" 4 1 0 "U"
2 0 "L" 2 0 "L" 4 2 0 "D"
2 0 "L" 2 0 "L" 6 2 0 "R"
2 0 "L" 2 0 "L" 8 2 0 "U"
3 0 "L" 3 0 "L" 4 3 0 "D"
0 1 "U" 0 1 "U" 4 0 1 "L"
..
```
We commit the next positions:
```q
q)nxts1:select orig,pos:npos,d from nxts1
q)nxts1
orig    pos     d
-----------------
1 0 "L" 1 0 "U" 4
2 0 "L" 2 0 "D" 4
2 0 "L" 2 0 "R" 6
2 0 "L" 2 0 "U" 8
3 0 "L" 3 0 "D" 4
0 1 "U" 0 1 "L" 4
..
```
The other kind of expansion happens when we move from one tile to an adjacent tile. This always has
a cost of 1 and ends up on the opposite side of the neighboring tile.
```q
q)nxts2:update npos:(pos[;0 1]+("URDL"!(-1 0;0 1;1 0;0 -1))pos[;2]) from nxts
q)nxts2
orig    pos     d npos
-----------------------
0 0 "L" 0 0 "L" 0 0  -1
1 0 "L" 1 0 "L" 0 1  -1
2 0 "L" 2 0 "L" 0 2  -1
3 0 "L" 3 0 "L" 0 3  -1
4 0 "L" 4 0 "L" 0 4  -1
0 0 "U" 0 0 "U" 0 -1 0
0 1 "U" 0 1 "U" 0 -1 1
0 2 "U" 0 2 "U" 0 -1 2
0 3 "U" 0 3 "U" 0 -1 3
0 4 "U" 0 4 "U" 0 -1 4
..
q)nxts2:update npos:(npos,'("URDL"!"DLUR")pos[;2]),d+1 from nxts2
q)nxts2:update npos:(npos,'("URDL"!"DLUR")pos[;2]),d+1 from nxts2
q)nxts2
orig    pos     d npos
---------------------------
0 0 "L" 0 0 "L" 1 0  -1 "R"
1 0 "L" 1 0 "L" 1 1  -1 "R"
2 0 "L" 2 0 "L" 1 2  -1 "R"
3 0 "L" 3 0 "L" 1 3  -1 "R"
4 0 "L" 4 0 "L" 1 4  -1 "R"
0 0 "U" 0 0 "U" 1 -1 0  "D"
0 1 "U" 0 1 "U" 1 -1 1  "D"
0 2 "U" 0 2 "U" 1 -1 2  "D"
0 3 "U" 0 3 "U" 1 -1 3  "D"
0 4 "U" 0 4 "U" 1 -1 4  "D"
..
```
We delete any entries that would lead off the map:
```q
q)nxts2:delete from nxts2 where null map ./:npos[;0 1]
q)nxts2
orig pos d npos
---------------
```
We delete any entries that would lead to already visited nodes:
```q
q)nxts2:delete from nxts2 where ([]orig;pos:npos) in visited
```
We commit the next positions:
```q
q)nxts2:select orig,pos:npos,d from nxts2
q)nxts2
orig pos d
----------
```
We put the combined list of expanded nodes into the queue after filtering to the minimum path length
by origin and position:
```q
q)queue:select from distinct queue,nxts1,nxts2 where d=(min;d)fby([]orig;pos)
q)queue
orig    pos     d
-----------------
1 0 "L" 1 0 "U" 4
2 0 "L" 2 0 "D" 4
2 0 "L" 2 0 "R" 6
2 0 "L" 2 0 "U" 8
3 0 "L" 3 0 "D" 4
0 1 "U" 0 1 "L" 4
..
```
The code for the iteration ends here. After the iteration, we have all the links:
```q
q)links
s       t       d
------------------
2 4 "R" 2 0 "L" 40
2 0 "L" 2 4 "R" 40
```
We still need to format this into the same format as `mlinks` did. To do this, we find the
coordinates for the midpoints of the room edges:
```q
q)hmid:count[map 0]div 2
q)vmid:count[map]div 2
q)hend:count[map 0]-1
q)vend:count[map]-1
q)hmid
2
q)vmid
2
q)hend
4
q)vend
4
```
We create a mapping from the edge letter to the corresponding node position:
```q
q)edges:"URDL"!((0;hmid;"U");(vmid;hend;"R");(vend;hmid;"D");(vmid;0;"L"))
q)edges
U| 0 2 "U"
R| 2 4 "R"
D| 4 2 "D"
L| 2 0 "L"
```
We resolve the node positions to the edge letters:
```q
q)links2:exec (;;)'[edges?s;edges?t;d] from links
q)links2
"R" "L" 40
"L" "R" 40
```
At this point there is an assertion that the assumption about only midpoints can be passed through
is true. If any other tile was passable, we would have a space character (which is considered
"null") in place of one of the edge letters, so we signal an error on this condition:
```q
    if[any null links2[;0],links2[;1];{'x}`nyi];
```
The `links2` list is the return value of this function.

We can use the second nested function to generate the mappings for all tiles:
```q
q)id!rlink[mlinks]each rm
T| (("R";"L";40);("L";"R";40))
t| (("L";"D";24);("U";"R";24);("R";"U";24);("D";"L";24))
9| ()
2| (("L";"U";24);("U";"L";24);("R";"D";24);("D";"R";24))
```
However, we actually have to repeat this operation 9 times. So we wrap this logic up into a lambda:
```q
q){[f;id;rm;x]id!f[x]each rm}[rlink;id;rm;mlinks]
T| (("R";"L";40);("L";"R";40))
t| (("L";"D";24);("U";"R";24);("R";"U";24);("D";"L";24))
9| ()
2| (("L";"U";24);("U";"L";24);("R";"D";24);("D";"R";24))
```
We iterate the function using `/` (over) with a fixed repetition count. The `f`, `id` and `rm`
parameters remain bound to the function, and `mlinks` is the initial value of the accumulator.
```q
q)rlinks9:{[f;id;rm;x]id!f[x]each rm}[rlink;id;rm]/[9;mlinks]
q)rlinks9
T| (("R";"L";19472200);("L";"R";19472200))
t| (("L";"D";9765624);("U";"R";9765624);("R";"U";9765624);("D";"L";9765624))
9| ()
2| (("L";"U";9765624);("U";"L";9765624);("R";"D";9765624);("D";"R";9765624))
```
The answer is the entry for `"T"` that links the `"L"` side to the `"R"` side. (This is always the
first entry but we search for it nevertheless.)
```q
q)rlinks9["T"]
"R" "L" 19472200
"L" "R" 19472200
q){x where(x[;0]="L")and x[;1]="R"}rlinks9["T"]
"L" "R" 19472200
q){last first x where(x[;0]="L")and x[;1]="R"}rlinks9["T"]
19472200
```
