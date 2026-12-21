# Breakdown
Example input:
```q
x:"\n"vs"AAAEEEFFFF\nAADDDDDGFF\nBACDDIGGFF\nBABBIIIGGH\nBBBBIIIIHH"
```

## Part 1
All we need to do is count the number of changes in the contents of the grid, including at the
beginning and end, both horizontally and vertically. The `differ` function comes in handy for this.
It counts the first element of the list as "different" all the time, but it needs padding at the end
to also count a difference for the last element.
```q
q)differ each x,\:" "
10010010001b
10100001101b
11110110101b
11101001011b
10001000101b
q)sum sum differ each x,\:" "
28i
```
Since `differ` goes horizontally, if we want to use it vertically, we need to flip the grid.
```q
q)flip[x],\:" "
"AABBB "
"AAAAB "
"ADCBB "
"EDDBB "
"EDDII "
"EDIII "
"FDGII "
"FGGGI "
"FFFGH "
"FFFHH "
q)differ each flip[x],\:" "
101001b
100011b
111101b
110101b
110101b
111001b
111101b
110011b
100111b
100101b
q)sum sum differ each flip[x],\:" "
39i
```
The answer is the sum of the counts obtained in the two directions.
```q
q)(sum sum differ each x,\:" ")+sum sum differ each flip[x],\:" "
67i
```

## Part 2
The task that is being disguised is to find the minimum-weight spanning tree of a graph. The
different pieces of the window are the nodes of a graph, and the weight of the edge between them is
the number of touching segments. The outside area also counts as a node and must be included in the
spanning tree. The canonical algorithm for finding this spanning tree is
[Kruskal's algorithm](https://en.wikipedia.org/wiki/Kruskal's_algorithm).

First, we need to convert the grid into an edge list. To account for the outside area, we pad the
grid with dots (which luckily turned out not to be used in the input for parts 2/3):
```q
q)".",/:x,\:"."
".AAAEEEFFFF."
".AADDDDDGFF."
".BACDDIGGFF."
".BABBIIIGGH."
".BBBBIIIIHH."
q)a:{f:enlist count[first x]#".";f,x,f}".",/:x,\:"."
q)a
"............"
".AAAEEEFFFF."
".AADDDDDGFF."
".BACDDIGGFF."
".BABBIIIGGH."
".BBBBIIIIHH."
"............"
```
This time, we are interested in not just where the list differs, but what exactly those different
characters are. So we pair up each character with the one to its right, then do the same to the
reversed version of each line:
```q
q)rl:{(-1_/:x),''1_/:x}a,reverse each a
q)rl
".." ".." ".." ".." ".." ".." ".." ".." ".." ".." ".."
".A" "AA" "AA" "AE" "EE" "EE" "EF" "FF" "FF" "FF" "F."
".A" "AA" "AD" "DD" "DD" "DD" "DD" "DG" "GF" "FF" "F."
".B" "BA" "AC" "CD" "DD" "DI" "IG" "GG" "GF" "FF" "F."
".B" "BA" "AB" "BB" "BI" "II" "II" "IG" "GG" "GH" "H."
".B" "BB" "BB" "BB" "BI" "II" "II" "II" "IH" "HH" "H."
".." ".." ".." ".." ".." ".." ".." ".." ".." ".." ".."
".." ".." ".." ".." ".." ".." ".." ".." ".." ".." ".."
".F" "FF" "FF" "FF" "FE" "EE" "EE" "EA" "AA" "AA" "A."
".F" "FF" "FG" "GD" "DD" "DD" "DD" "DD" "DA" "AA" "A."
".F" "FF" "FG" "GG" "GI" "ID" "DD" "DC" "CA" "AB" "B."
".H" "HG" "GG" "GI" "II" "II" "IB" "BB" "BA" "AB" "B."
".H" "HH" "HI" "II" "II" "II" "IB" "BB" "BB" "BB" "B."
".." ".." ".." ".." ".." ".." ".." ".." ".." ".." ".."
```
We filter the pairs to only those where the two characters are different:
```q
q)rlc:raze rl@'where each(<>)./:/:rl
q)rlc
".A"
"AE"
"EF"
"F."
".A"
"AD"
"DG"
```
We generate the vertical pairs in a similar way, but flipping the grid first:
```q
q)tb:{(-1_/:x),''1_/:x}{x,reverse each x}flip a
q)tb
".." ".." ".." ".." ".." ".."
".A" "AA" "AB" "BB" "BB" "B."
".A" "AA" "AA" "AA" "AB" "B."
".A" "AD" "DC" "CB" "BB" "B."
".E" "ED" "DD" "DB" "BB" "B."
".E" "ED" "DD" "DI" "II" "I."
".E" "ED" "DI" "II" "II" "I."
".F" "FD" "DG" "GI" "II" "I."
".F" "FG" "GG" "GG" "GI" "I."
".F" "FF" "FF" "FG" "GH" "H."
".F" "FF" "FF" "FH" "HH" "H."
".." ".." ".." ".." ".." ".."
".." ".." ".." ".." ".." ".."
".B" "BB" "BB" "BA" "AA" "A."
".B" "BA" "AA" "AA" "AA" "A."
".B" "BB" "BC" "CD" "DA" "A."
".B" "BB" "BD" "DD" "DE" "E."
".I" "II" "ID" "DD" "DE" "E."
".I" "II" "II" "ID" "DE" "E."
".I" "II" "IG" "GD" "DF" "F."
".I" "IG" "GG" "GG" "GF" "F."
".H" "HG" "GF" "FF" "FF" "F."
..
q)tbc:raze tb@'where each(<>)./:/:tb
q)tbc
".A"
"AB"
"B."
".A"
"AB"
..
```
We generate the edge weights by counting how many times each pair appears:
```q
q)count each group rlc,tbc
".A"| 5
"AE"| 1
"EF"| 1
"F."| 7
"AD"| 2
..
```
We convert this dictionary into a table, turning the key into two separate columns for the start and
end of each edge, sorting by weight:
```q
q)edge:0!asc{2!(flip`s`t!flip key x),'([]w:value x)}count each group rlc,tbc
q)edge
s t w
-----
A E 1
E F 1
A C 1
I H 1
F E 1
E A 1
..
```
This logic will be reused for part 3, so it is in a function called `.d14.mkedge`.

To keep track of which component each node belongs to, we initialize a dictionary with unique IDs so
each node is its own component:
```q
q)forest:{x!til count x}exec distinct (s,t) from edge
q)forest
A| 0
E| 1
I| 2
F| 3
C| 4
H| 5
D| 6
B| 7
G| 8
.| 9
```
We generate the spanning tree in an iteration. We initialize a variable to hold the edges of the
spanning tree:
```q
q)span:0#edge
q)span
s t w
-----
```
We iterate as long as there are edges left:
```q
    while[count edge;
        ...
    ];
```
In the iteration, we pick the first edge (since the edge table is already sorted):
```q
q)nxt:first edge
q)nxt
s| "A"
t| "E"
w| 1
```
We find all the nodes that belong to the component of the start node, and the same for the end node:
```q
q)t1:where forest=forest nxt`s
q)t1
,"A"
q)t2:where forest=forest nxt`t
q)t2
,"E"
```
We delete every edge that have both start and end points in these components:
```q
q)edge:delete from edge where all each(s,'t)in\:(t1,t2)
q)edge
s t w
-----
E F 1
A C 1
I H 1
F E 1
C A 1
H I 1
..
```
If the two nodes were not already in the same component, we add the edge to the spanning tree (this
condition is always true for part 2, but will not be for part 3).
```q
q)if[not t1~t2;span,:enlist nxt]
q)span
s t w
-----
A E 1
```
Finally, we update the component of the node(s) on the end side of the edge to match those on the
start side:
```q
q)forest[t2]:forest nxt`s
q)forest
A| 0
E| 0
I| 2
F| 3
C| 4
H| 5
D| 6
B| 7
G| 8
.| 9
```
The code for the iteration ends here. After the iteration, we have the spanning tree:
```q
q)span
s t w
-----
A E 1
E F 1
A C 1
I H 1
C B 1
D B 1
F H 1
D G 2
. E 3
```
The total weight will be the sum of the `w` column from this table:
```q
q)exec sum w from span
12
```
This logic will be reused for part 3, so it is in a function called `.d14.spancnt`.

## Part 3
The effect of the binding spell is to combine a node with its neighbors into a single node. In the
part 2 solution above, this can be implemented by manipulating the `forest` variable to not start
with unique IDs for each node.

We use the common logic to get the edges:
```q
q)edge:.d14.mkedge x
```
We find the neighbors of each node. Since the outside area does not count as a valid target for the
spell, it is dropped.
```q
q)neighbor:value"."_exec ((1#s),t) by s from edge
q)neighbor
"AECDB."
"BCDIA."
"CABD"
"DBFGACIE"
"EFAD."
"FEDHG."
"GHDFI"
"HIFG."
"IHBDG."
```
We generate all possible combinations of the two targets for the spell. We apply a nested function
to each combination to figure out if the two sets of neighbors overlap or not. If they do, we return
the merged set of both as a single list. If they don't, we return a two-element list with the two
sets.
```q
q)init:distinct{$[count x[0]inter x[1];enlist distinct raze x;x]}each raze{x(;)/:\:x}neighbor
q)init
"AECDB."
"AECDB.I"
"AECDB.FGI"
"AECDB.F"
"AECDB.FHG"
"AECDB.GHFI"
..
```
We generate the baseline forest with unique IDs:
```q
q)forest:{x!til count x}exec distinct (s,t) from edge
q)forest
A| 0
E| 1
I| 2
F| 3
C| 4
H| 5
D| 6
B| 7
G| 8
.| 9
```
We generate alternate versions of the forest after merging the nodes according to each combination
from the previous step, designating the new components as -1 and -2:
```q
q)forests:{@[;;:;]/[x;y;-1-til count y]}[forest]each init
q)forests
"AEIFCHDBG."!-1 -1 2 3 -1 5 -1 -1 8 -1
"AEIFCHDBG."!-1 -1 -1 3 -1 5 -1 -1 8 -1
"AEIFCHDBG."!-1 -1 -1 -1 -1 5 -1 -1 -1 -1
"AEIFCHDBG."!-1 -1 2 -1 -1 5 -1 -1 8 -1
"AEIFCHDBG."!-1 -1 2 -1 -1 -1 -1 -1 -1 -1
"AEIFCHDBG."!-1 -1 -1 -1 -1 -1 -1 -1 -1 -1
..
```
We call the core of the solution for part 2 on each of these forests and find the minimum weight of
the spanning trees:
```q
q).d14.spancnt[edge]each forests
5 4 1 4 1 0 0 1 4 5 1 3 0 1 1 2 5 5 9 4 4 1 4 2 2 1 4 0 3 4 3 1 6 3 2 2 1 1 0 1 0 3 4 3 2 0 1 4 3 ..
q)min .d14.spancnt[edge]each forests
0
```
