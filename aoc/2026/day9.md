# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"...#..\n......\nF...F.\nL..7..\n......\n...#.."
```
We cache the width and height of the map:
```q
q)w:count first x;h:count x
q)w
6
q)h
6
```
We create a border around the map containing blocked tiles. The border serves as padding for
`rotate` to simplify finding the neighbors of tiles.
```q
q)f:enlist(w+2)#"#"
q)f
"########"
q)a:f,("#",/:x,\:"#"),f
q)a
"########"
"#...#..#"
"#......#"
"#F...F.#"
"#L..7..#"
"#......#"
"#...#..#"
"########"
```
The `.d9.fix` function takes a map and fills in all unambiguous connections. The function is
iterated with `/` (over) until the input stops changing.
```q
.d9.fix:{[a] ... }/;
```
In the helper function, we generate various matrices that represent properties of tiles and their
neighbors.

The first is just whether the tile is still unknown:
```q
q)a0:a="."
q)a0
00000000b
01110110b
01111110b
00111010b
00110110b
01111110b
01110110b
00000000b
```
The next four matrices relate to the neighboring tile in a given direction (up, right, down, left).
We use 0 to indicate blocked connections, 1 to indicate open connections and 2 to indicate an
unknown tile:
```q
q)a1:("#.-|F7LJ"!0 2 0 1 1 1 0 0)(-1 rotate a)
q)a2:("#.-|F7LJ"!0 2 1 0 0 1 0 1)(1 rotate/:a)
q)a3:("#.-|F7LJ"!0 2 0 1 0 0 1 1)(1 rotate a)
q)a4:("#.-|F7LJ"!0 2 1 0 1 0 1 0)(-1 rotate/:a)
q)a1
0 0 0 0 0 0 0 0
0 0 0 0 0 0 0 0
0 2 2 2 0 2 2 0
0 2 2 2 2 2 2 0
0 1 2 2 2 1 2 0
0 0 2 2 1 2 2 0
0 2 2 2 2 2 2 0
0 2 2 2 0 2 2 0
q)a2
0 0 0 0 0 0 0 0
2 2 2 0 2 2 0 0
2 2 2 2 2 2 0 0
0 2 2 2 0 2 0 0
0 2 2 1 2 2 0 0
2 2 2 2 2 2 0 0
2 2 2 0 2 2 0 0
0 0 0 0 0 0 0 0
q)a3
0 2 2 2 0 2 2 0
0 2 2 2 2 2 2 0
0 0 2 2 2 0 2 0
0 1 2 2 0 2 2 0
0 2 2 2 2 2 2 0
0 2 2 2 0 2 2 0
0 0 0 0 0 0 0 0
0 0 0 0 0 0 0 0
q)a4
0 0 0 0 0 0 0 0
0 0 2 2 2 0 2 2
0 0 2 2 2 2 2 2
0 0 1 2 2 2 1 2
0 0 1 2 2 0 2 2
0 0 2 2 2 2 2 2
0 0 2 2 2 0 2 2
0 0 0 0 0 0 0 0
```
The next set of matrices attempts to find tiles that can be unambiguously filled in based on the
info about the neighbors. For each of the 6 possible tile types, we check if the tile is open in the
first place, and either the two ends of the connection lead to `1` in the respective neighbor
matrix, or the neighbors that are not connected by that tile lead to `0`:
```q
q)b1
"        "
" F   F  "
"        "
"        "
"        "
" F      "
"        "
"        "
q)b2
"        "
"   7  7 "
"        "
"        "
"        "
"        "
"        "
"        "
q)b3
"        "
"        "
" L      "
"        "
"        "
"        "
" L   L  "
"        "
q)b4
"        "
"        "
"        "
"    J   "
"        "
"        "
"   J  J "
"        "
q)b5
"        "
"        "
"        "
"        "
"        "
"        "
"        "
"        "
q)b6
"        "
"        "
"        "
"        "
"        "
"        "
"        "
"        "
```
We "paint over" the newly discovered tile types using the `^` (fill) operator, running it over the
list of matrices:
```q
q)^/[(a;b1;b2;b3;b4;b5;b6)]
"########"
"#F.7#F7#"
"#L.....#"
"#F..JF.#"
"#L..7..#"
"#F.....#"
"#L.J#LJ#"
"########"
```
The code for `.d9.fix` ends here. In the main solution, we call the iterated version on the input,
which results in all unambiguous connections being filled in:
```q
q)a:.d9.fix a
q)a
"########"
"#F-7#F7#"
"#L.....#"
"#F..JF.#"
"#L..7..#"
"#F.....#"
"#L-J#LJ#"
"########"
```
We remove the border:
```q
q)b:1_/:-1_/:1_-1_a
q)b
"F-7#F7"
"L....."
"F..JF."
"L..7.."
"F....."
"L-J#LJ"
```
We use a mapping to find the cost of each tile:
```q
q)c:(".#|-F7LJ"!0 0 2 3 5 7 11 13)b
q)c
5  3 7  0  5  7
11 0 0  0  0  0
5  0 0  13 5  0
11 0 0  7  0  0
5  0 0  0  0  0
11 3 13 0  11 13
```
We perform the required score calculation on each tile and sum the results:
```q
q)1+til[h]+\:1000*til w
1 1001 2001 3001 4001 5001
2 1002 2002 3002 4002 5002
3 1003 2003 3003 4003 5003
4 1004 2004 3004 4004 5004
5 1005 2005 3005 4005 5005
6 1006 2006 3006 4006 5006
q)c*1+til[h]+\:1000*til w
5  3003 14007 0     20005 35007
22 0    0     0     0     0
15 0    0     39039 20015 0
44 0    0     21028 0     0
25 0    0     0     0     0
66 3018 26078 0     44066 65078
q)sum sum c*1+til[h]+\:1000*til w
290521
```

## Part 2
Example input:
```q
x:"\n"vs"..........\n.|.F..|...\n..|....-..\n...L.F-..J\nL...#...-.\n.....-...|\n..7#L..|.."
x,:"\n"vs"|.........\n..||..-.-.\n.........."
```
The new condition here is that if two components of the line get connected by a segment, this cannot
cause a closed loop except for closing the entire loop at the very last step.

As mentioned on the AoC reddit, the input (and some examples but notably not the one from part 1)
has a property that each segment has tiles that can be unambiguously filled in if we exclude tiles
that could close the loop. To find these, we can assign component IDs to each tile, _including_ the
empty space that each component leads to. If adding a certain tile would cause a connection between
tiles sharing a component (again, including empty spaces), that tile type is disallowed, which may
cause the set of allowed tile types for a tile to have only one element, then we can fill in that
tile type.

We prepare the input and do an initial round of fixing as in part 1:
```q
q)w:count first x;h:count x
q)w
10
q)h
10
q)f:enlist(w+2)#"#"
q)a:f,("#",/:x,\:"#"),f
q)a
"############"
"#..........#"
"#.|.F..|...#"
"#..|....-..#"
"#...L.F-..J#"
"#L...#...-.#"
"#.....-...|#"
"#..7#L..|..#"
"#|.........#"
"#..||..-.-.#"
"#..........#"
"############"
q)a:.d9.fix a
q)a
"############"
"#F7F-.....7#"
"#|||F..|L..#"
"#..||FJL-..#"
"#...LJF-..J#"
"#L..7#L..-7#"
"#F..JF-.F7|#"
"#|F7#L..|||#"
"#|||F...JLJ#"
"#||||..---7#"
"#LJLJL----J#"
"############"
```
We perform an iteration as long as there are unknown tiles in the map:
```q
    while[any any "."=a;
        ...
    ];
```
In the iteration, we first find the component for each tile. We initialize an empty matrix for the
mapping and initialize the current component ID to 0:
```q
q)comp:0N*a<>a
q).Q.s1 each comp
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
q)cmpid:0
```
We perform a sub-iteration to find all components in the map. We generate the filled-in tiles
using a [2D search](../utils/patterns.md#2d-search) for any filled-in tile with a null component ID:
```q
q)seg:raze til[count a],/:'where each null[comp] and a in"-|F7LJ"
q)seg
1 1
1 2
1 3
1 4
1 10
2 1
2 2
..
```
We run the sub-iteration as long as any such undiscovered tiles are found:
```q
    while[count seg: ... ;
    ];
```
In the sub-iteration, we increment the component ID:
```q
q)cmpid+:1
q)cmpid
1
```
We perform a sub-sub-iteration to find a single component. We initialize the start position to the
first unmapped tile, and we initialize a queue with two nodes, one for each outgoing direction from
that tile. The queue elements will include the position, the travel direction (0=up, 1=right...) and
the tile under the current position.
```q
q)start:first seg
q)queue:([pos:start]),/:([]dir:("|-F7LJ"!(0 2;1 3;1 2;2 3;0 1;0 3))a . start;tile:a . start)
q)queue
pos dir tile
------------
1 1 1   F
1 1 2   F
```
We do the sub-stub-iteration as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the sub-sub iteration, we update the component mapping for the positions in the queue:
```q
q)comp:.[;;:;cmpid]/[comp;exec pos from queue]
q).Q.s1 each comp
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 1 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
```
We delete any queue element that points to an unknown tile:
```q
q)nxts:delete from queue where tile="."
q)nxts
pos dir tile
------------
1 1 1   F
1 1 2   F
```
We update the positions by adding the coordinate deltas corresponding to the current direction:
```q
q)nxts:update pos:pos+(-1 0;0 1;1 0;0 -1)dir from nxts
q)nxts
pos dir tile
------------
1 2 1   F
2 1 2   F
```
We delete queue nodes that lead back to the start. This only comes into play once, at the very end
when the entire map is a single loop, so simply tracing the path would never terminate.
```q
q)nxts:delete from nxts where pos~\:start
q)nxts
pos dir tile
------------
1 2 1   F
2 1 2   F
```
We update the current tile under the position:
```q
q)nxts:update tile:a ./:pos from nxts
q)nxts
pos dir tile
------------
1 2 1   7
2 1 2   |
```
We figure out the next direction from the position and tile. The mapping for this is defined
globally.
```q
.d9.nxtdir:enlist[("-";1)]!enlist 1;
.d9.nxtdir[("-";3)]:3;
.d9.nxtdir[("|";0)]:0;
.d9.nxtdir[("|";2)]:2;
.d9.nxtdir[("F";0)]:1;
.d9.nxtdir[("F";3)]:2;
.d9.nxtdir[("7";0)]:3;
.d9.nxtdir[("7";1)]:2;
.d9.nxtdir[("L";2)]:1;
.d9.nxtdir[("L";3)]:0;
.d9.nxtdir[("J";2)]:3;
.d9.nxtdir[("J";1)]:0;

q)nxts:update dir:.d9.nxtdir(tile,'dir) from nxts
q)nxts
pos dir tile
------------
1 2 2   7
2 1 2   |
```
We designate this temporary value as the new queue:
```q
q)queue:nxts
```
The code for the sub-sub-iteration ends here. At the end, we have the mapping updated for a single
component, including the empty tiles at the ends of the line:
```q
q).Q.s1 each comp
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 1 1 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 1 1 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 1 1 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
```
The code for the sub-iteration also ends here. At the end, we have the full mapping of all
components:
```q
q)comp

 1  1  2  2  2     5  6  3  3
 1  1  2  4  4  4  5  6  6  3
 1  1  2  4  4  4  5  5  5  8
 9     2  4  4  7  7  7  8  8
 9  9  10 10    7  7  11 11 11
 12 12 10 10 13 13 13 11 11 11
 12 12 12    13 13    11 11 11
 12 12 12 12 12    11 11 11 11
 12 12 12 12 14 14 14 14 14 14
 12 12 12 12 14 14 14 14 14 14

```
The next step is to find the possible tile types for the unknown tiles, taking into account the
component IDs.

We generate the neighbor connection matrices just like in the helper function:
```q
q)a0:a="."
q)a1:("#.-|F7LJ"!0 2 0 1 1 1 0 0)(-1 rotate a)
q)a2:("#.-|F7LJ"!0 2 1 0 0 1 0 1)(1 rotate/:a)
q)a3:("#.-|F7LJ"!0 2 0 1 0 0 1 1)(1 rotate a)
q)a4:("#.-|F7LJ"!0 2 1 0 1 0 1 0)(-1 rotate/:a)
q)a0
000000000000b
000001111100b
000001100110b
011000000110b
011100001100b
001100011000b
001100010000b
000000110000b
000001110000b
000001100000b
000000000000b
000000000000b
q)a1
0 0 0 0 0 0 0 0 0 0 0 0
0 0 0 0 0 0 0 0 0 0 0 0
0 1 1 1 0 2 2 2 2 2 1 0
0 1 1 1 1 2 2 1 0 2 2 0
0 2 2 1 1 1 0 0 0 2 2 0
0 2 2 2 0 0 1 0 2 2 0 0
0 0 2 2 1 0 0 2 2 0 1 0
0 1 2 2 0 1 0 2 1 1 1 0
0 1 1 1 0 0 2 2 1 1 1 0
0 1 1 1 1 2 2 2 0 0 0 0
0 1 1 1 1 2 2 0 0 0 1 0
0 0 0 0 0 0 0 0 0 0 0 0
q)a2
0 0 0 0 0 0 0 0 0 0 0 0
0 1 0 1 2 2 2 2 2 1 0 0
0 0 0 0 2 2 0 0 2 2 0 0
2 2 0 0 0 1 0 1 2 2 0 0
2 2 2 0 1 0 1 2 2 1 0 0
0 2 2 1 0 0 2 2 1 1 0 0
0 2 2 1 0 1 2 0 1 0 0 0
0 0 1 0 0 2 2 0 0 0 0 0
0 0 0 0 2 2 2 1 0 1 0 0
0 0 0 0 2 2 1 1 1 1 0 0
0 1 0 1 0 1 1 1 1 1 0 0
0 0 0 0 0 0 0 0 0 0 0 0
q)a3
0 0 0 0 0 2 2 2 2 2 0 0
0 1 1 1 0 2 2 1 1 2 2 0
0 2 2 1 1 0 1 1 0 2 2 0
0 2 2 2 1 1 0 0 2 2 1 0
0 1 2 2 0 0 1 2 2 0 0 0
0 0 2 2 1 0 0 2 0 0 1 0
0 1 0 0 0 1 2 2 1 1 1 0
0 1 1 1 0 2 2 2 1 1 1 0
0 1 1 1 1 2 2 0 0 0 0 0
0 1 1 1 1 1 0 0 0 0 1 0
0 0 0 0 0 0 0 0 0 0 0 0
0 0 0 0 0 0 0 0 0 0 0 0
q)a4
0 0 0 0 0 0 0 0 0 0 0 0
0 0 1 0 1 1 2 2 2 2 2 0
0 0 0 0 0 1 2 2 0 1 2 2
0 0 2 2 0 0 1 0 1 1 2 2
0 0 2 2 2 1 0 1 1 2 2 0
0 0 1 2 2 0 0 1 2 2 1 0
0 0 1 2 2 0 1 1 2 1 0 0
0 0 0 1 0 0 1 2 2 0 0 0
0 0 0 0 0 1 2 2 2 0 1 0
0 0 0 0 0 0 2 2 1 1 1 0
0 0 1 0 1 0 1 1 1 1 1 0
0 0 0 0 0 0 0 0 0 0 0 0
```
We generate four rotated versions of the component map so we know which components are adjacent to
each tile:
```q
q)c1:-1 rotate comp
q)c2:1 rotate/:comp
q)c3:1 rotate comp
q)c4:-1 rotate/:comp
q)c1


 1  1  2  2  2     5  6  3  3
 1  1  2  4  4  4  5  6  6  3
 1  1  2  4  4  4  5  5  5  8
 9     2  4  4  7  7  7  8  8
 9  9  10 10    7  7  11 11 11
 12 12 10 10 13 13 13 11 11 11
 12 12 12    13 13    11 11 11
 12 12 12 12 12    11 11 11 11
 12 12 12 12 14 14 14 14 14 14
 12 12 12 12 14 14 14 14 14 14
q)c2

1  1  2  2  2     5  6  3  3
1  1  2  4  4  4  5  6  6  3
1  1  2  4  4  4  5  5  5  8
9     2  4  4  7  7  7  8  8
9  9  10 10    7  7  11 11 11
12 12 10 10 13 13 13 11 11 11
12 12 12    13 13    11 11 11
12 12 12 12 12    11 11 11 11
12 12 12 12 14 14 14 14 14 14
12 12 12 12 14 14 14 14 14 14

q)c3
 1  1  2  2  2     5  6  3  3
 1  1  2  4  4  4  5  6  6  3
 1  1  2  4  4  4  5  5  5  8
 9     2  4  4  7  7  7  8  8
 9  9  10 10    7  7  11 11 11
 12 12 10 10 13 13 13 11 11 11
 12 12 12    13 13    11 11 11
 12 12 12 12 12    11 11 11 11
 12 12 12 12 14 14 14 14 14 14
 12 12 12 12 14 14 14 14 14 14


q)c4

  1  1  2  2  2     5  6  3  3
  1  1  2  4  4  4  5  6  6  3
  1  1  2  4  4  4  5  5  5  8
  9     2  4  4  7  7  7  8  8
  9  9  10 10    7  7  11 11 11
  12 12 10 10 13 13 13 11 11 11
  12 12 12    13 13    11 11 11
  12 12 12 12 12    11 11 11 11
  12 12 12 12 14 14 14 14 14 14
  12 12 12 12 14 14 14 14 14 14

```
We generate the fill-in matrices for all tile types. The conditions are different from those in the
helper function. The tile must still be unknown. The components at the connected ends of the tile
must be different. For each side, if there is a connection through that side, the neighbor on that
side must either be a connection or unknown (1 or 2), but if there is no connection, the neighbor
on that side must be blocked or unknown (0 or 2).
```q
q)b1
"            "
"      FFFF  "
"            "
"            "
" FF         "
"            "
"            "
"            "
"      F     "
"            "
"            "
"            "
q)b2
"            "
"     7777   "
"         7  "
"         77 "
"        7   "
"  7    7    "
"       7    "
"      77    "
"     77     "
"            "
"            "
"            "
q)b3
"            "
"            "
"            "
"            "
"  L      L  "
"   L    L   "
"            "
"            "
"      LL    "
"      L     "
"            "
"            "
q)b4
"            "
"            "
"     J   JJ "
"         J  "
"  JJ        "
"  J         "
"  J    J    "
"            "
"      J     "
"            "
"            "
"            "
q)b5
"            "
"     --  -  "
"         -  "
"         -  "
"  -     --  "
"  --   --   "
"  --        "
"      -     "
"     ---    "
"            "
"            "
"            "
q)b6
"            "
"            "
"      |   | "
" ||       | "
" |||        "
"            "
"            "
"       |    "
"      |     "
"     |      "
"            "
"            "
```
These matrices represent all the possibilites to fill in each tile, and we can only be sure which
one to pick if there is only one possibility. So we element-wise concatenate the matrices and remove
the space characters:
```q
q),''/[(b1;b2;b3;b4;b5;b6)]
"      " "      " "      " "      " "      " "      " "      " "      " "      " "      " "      "..
"      " "      " "      " "      " "      " " 7  - " "F7  - " "F7    " "F7    " "F   - " "      "..
"      " "      " "      " "      " "      " "   J  " "     |" "      " "      " " 7 J- " "   J |"..
"      " "     |" "     |" "      " "      " "      " "      " "      " "      " " 7 J- " " 7   |"..
"      " "F    |" "F LJ-|" "   J |" "      " "      " "      " "      " " 7  - " "  L - " "      "..
"      " "      " " 7 J- " "  L - " "      " "      " "      " " 7  - " "  L - " "      " "      "..
"      " "      " "   J- " "    - " "      " "      " "      " " 7 J  " "      " "      " "      "..
"      " "      " "      " "      " "      " "      " " 7  - " " 7   |" "      " "      " "      "..
"      " "      " "      " "      " "      " " 7  - " "F7LJ-|" "  L - " "      " "      " "      "..
"      " "      " "      " "      " "      " "     |" "  L   " "      " "      " "      " "      "..
"      " "      " "      " "      " "      " "      " "      " "      " "      " "      " "      "..
"      " "      " "      " "      " "      " "      " "      " "      " "      " "      " "      "..
q)poss:(,''/[(b1;b2;b3;b4;b5;b6)])except\:\:" "
q)poss
"" ""   ""      ""   "" ""   ""       ""   ""   ""    ""   ""
"" ""   ""      ""   "" "7-" "F7-"    "F7" "F7" "F-"  ""   ""
"" ""   ""      ""   "" ,"J" ,"|"     ""   ""   "7J-" "J|" ""
"" ,"|" ,"|"    ""   "" ""   ""       ""   ""   "7J-" "7|" ""
"" "F|" "FLJ-|" "J|" "" ""   ""       ""   "7-" "L-"  ""   ""
"" ""   "7J-"   "L-" "" ""   ""       "7-" "L-" ""    ""   ""
"" ""   "J-"    ,"-" "" ""   ""       "7J" ""   ""    ""   ""
"" ""   ""      ""   "" ""   "7-"     "7|" ""   ""    ""   ""
"" ""   ""      ""   "" "7-" "F7LJ-|" "L-" ""   ""    ""   ""
"" ""   ""      ""   "" ,"|" ,"L"     ""   ""   ""    ""   ""
"" ""   ""      ""   "" ""   ""       ""   ""   ""    ""   ""
"" ""   ""      ""   "" ""   ""       ""   ""   ""    ""   ""
```
We find which tile has exactly one possibility using a 2D search:
```q
q)1=count each/:poss
000000000000b
000000000000b
000001100000b
011000000000b
000000000000b
000000000000b
000100000000b
000000000000b
000000000000b
000001100000b
000000000000b
000000000000b
q)uniq:raze til[count poss],/:'where each 1=count each/:poss
q)uniq
2 5
2 6
3 1
3 2
6 3
9 5
9 6
```
We put the one and only possibility for these tiles on the map:
```q
q)first each poss ./:uniq
"J|||-|L"
q)a:.[;;:;]/[a;uniq;first each poss ./:uniq]
q)a
"############"
"#F7F-.....7#"
"#|||FJ||L..#"
"#||||FJL-..#"
"#...LJF-..J#"
"#L..7#L..-7#"
"#F.-JF-.F7|#"
"#|F7#L..|||#"
"#|||F...JLJ#"
"#|||||L---7#"
"#LJLJL----J#"
"############"
```
The code for the iteration ends here.

Note that the iteration repeats everything, including the component mapping. It's a bit slow but
much less fiddly than trying to manually implement component merging after adding a tile to the map.

After the iteration, we have the fully filled map:
```q
q)a
"############"
"#F7F-7F7F-7#"
"#|||FJ||L7|#"
"#||||FJL-J|#"
"#|LJLJF---J#"
"#L--7#L---7#"
"#F--JF-7F7|#"
"#|F7#L7||||#"
"#|||F7|LJLJ#"
"#|||||L---7#"
"#LJLJL----J#"
"############"
```
We remove the border and calculate the cost as in part 1:
```q
q)b:1_/:-1_/:1_-1_a
q)b
"F7F-7F7F-7"
"|||FJ||L7|"
"||||FJL-J|"
"|LJLJF---J"
"L--7#L---7"
"F--JF-7F7|"
"|F7#L7||||"
"|||F7|LJLJ"
"|||||L---7"
"LJLJL----J"
q)c:(".#|-F7LJ"!0 0 2 3 5 7 11 13)b
q)c
5  7  5  3  7  5  7  5  3  7
2  2  2  5  13 2  2  11 7  2
2  2  2  2  5  13 11 3  13 2
2  11 13 11 13 5  3  3  3  13
11 3  3  7  0  11 3  3  3  7
5  3  3  13 5  3  7  5  7  2
2  5  7  0  11 7  2  2  2  2
2  2  2  5  7  2  11 13 11 13
2  2  2  2  2  11 3  3  3  7
11 13 11 13 11 3  3  3  3  13
q)c*1+til[h]+\:1000*til w
5   7007  10005 9003  28007 25005 42007 35005 24003  63007
4   2004  4004  15010 52026 10004 12004 77022 56014  18004
6   2006  4006  6006  20015 65039 66033 21009 104039 18006
8   11044 26052 33044 52052 25020 18012 21012 24012  117052
55  3015  6015  21035 0     55055 18015 21015 24015  63035
30  3018  6018  39078 20030 15018 42042 35030 56042  18012
14  5035  14049 0     44077 35049 12014 14014 16014  18014
16  2016  4016  15040 28056 10016 66088 91104 88088  117104
18  2018  4018  6018  8018  55099 18027 21027 24027  63063
110 13130 22110 39130 44110 15030 18030 21030 24030  117130
q)sum sum c*1+til[h]+\:1000*til w
2663193
```
