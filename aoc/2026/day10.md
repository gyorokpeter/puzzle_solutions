# Breakdown
Example input:
```q
x:()
x,:enlist"###################"
x,:enlist"#@#...#@....#@....#"
x,:enlist"#.#.#.#.###.#.#####"
x,:enlist"#...#.#.#.#.#.#...#"
x,:enlist"#.#####.#.#.#.#.#.#"
x,:enlist"#....S#...#S#...#S#"
x,:enlist"###################"
x,:enlist""
x,:enlist"#########################"
x,:enlist"#@..#.#@....#@..#.#@....#"
x,:enlist"#.###.#.#####.#.#.#####.#"
x,:enlist"#.....#.#...#.#.#.#.#...#"
x,:enlist"#####.#.#.###.###.#.#.###"
x,:enlist"#....S#....S#....S#....S#"
x,:enlist"#########################"
x,:enlist""
x,:enlist"#########################"
x,:enlist"#@..#...#@....#.#@......#"
x,:enlist"#.#.#.#.#.#####.#.#.#####"
x,:enlist"#.#...#.#.#.....#.#.....#"
x,:enlist"#.#######.#.###.#.#####.#"
x,:enlist"#...#...#.#...#.#.#...#.#"
x,:enlist"#.#.#.###.###.#.#.###.#.#"
x,:enlist"#.#....S#.....#S#...#..S#"
x,:enlist"#########################"
```

## Part 1
Simultaneous BFS-based pathfinding.

We split the input into sections based on the locations of the empty lines:
```q
q)as:-1_/:(where 0=count each enlist[""],x)cut x
q)as
("###################";"#@#...#@....#@....#";"#.#.#.#.###.#.#####";"#...#.#.#.#.#.#...#";"#.#####...
("#########################";"#@..#.#@....#@..#.#@....#";"#.###.#.#####.#.#.#####.#";"#.....#.#.....
("#########################";"#@..#...#@....#.#@......#";"#.#.#.#.#.#####.#.#.#####";"#.#...#.#.#...
```
We process each section in a nested function:
```q
    s1:{[a] ... };

q)a:as 0
q)a
"###################"
"#@#...#@....#@....#"
"#.#.#.#.###.#.#####"
"#...#.#.#.#.#.#...#"
"#.#####.#.#.#.#.#.#"
"#....S#...#S#...#S#"
"###################"
```
In the nested function, we find the start and goal positions using a
[2D search](../utils/patterns.md#2d-search):
```q
q)start:raze til[count a],/:'where each a="@"
q)start
1 1
1 7
1 13
q)goal:raze til[count a],/:'where each a="S"
q)goal
5 5
5 11
5 17
```
We blank out the start and goal positions on the map:
```q
q)a:.[;;:;"."]/[a;start,goal]
q)a
"###################"
"#.#...#.....#.....#"
"#.#.#.#.###.#.#####"
"#...#.#.#.#.#.#...#"
"#.#####.#.#.#.#.#.#"
"#.....#...#.#...#.#"
"###################"
```
We initialize a queue with the start positions, an ID for each, and a previous position that is null
for the initial positions:
```q
q)queue:([]pos:start;id:til count start;ppos:count[start]#enlist 0N 0N)
q)queue
pos  id ppos
------------
1 1  0
1 7  1
1 13 2
```
We initialize a step counter and a total counter:
```q
q)step:0
q)total:0
```
We perform an iteration as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the iteration, we increase the step counter:
```q
q)step+:1
q)step
1
```
We expand the nodes by adding the coordinate deltas for all four directions:
```q
q)nxts:update npos+pos from raze queue,/:\:([]npos:(-1 0;0 1;1 0;0 -1))
q)nxts
pos  id ppos npos
-----------------
1 1  0       0 1
1 1  0       1 2
1 1  0       2 1
1 1  0       1 0
1 7  1       0 7
1 7  1       1 8
1 7  1       2 7
1 7  1       1 6
1 13 2       0 13
1 13 2       1 14
1 13 2       2 13
1 13 2       1 12
```
We delete any expanded nodes that don't lead to open spaces:
```q
q)nxts:delete from nxts where "."<>a ./:npos
q)nxts
pos  id ppos npos
-----------------
1 1  0       2 1
1 7  1       1 8
1 7  1       2 7
1 13 2       1 14
1 13 2       2 13
```
We also delete any node that would return to the previous position:
```q
q)nxts:delete from nxts where npos~'ppos
q)nxts
pos  id ppos npos
-----------------
1 1  0       2 1
1 7  1       1 8
1 7  1       2 7
1 13 2       1 14
1 13 2       2 13
```
We update the queue by shifting the current position to the old position and the next position to
the current position:
```q
q)queue:select pos:npos,id,ppos:pos from nxts
q)queue
pos  id ppos
------------
2 1  0  1 1
1 8  1  1 7
2 7  1  1 7
1 14 2  1 13
2 13 2  1 13
```
We check if there are any nodes that reach the goal:
```q
q)done:select from queue where pos in goal
q)done
pos id ppos
-----------
```
If so, we extract the distinct IDs of the nodes that reached the goal, multiply their count by the
step counter, and add the result to the total:
```q
    if[count done;
        ids:exec distinct id from done;
        total+:count[ids]*step;
        queue:delete from queue where id in ids;
    ];
```
After the iteration, we have the total step count in the `total` variable:
```q
q)total
28
```
We call the nested function for each of the sections and take the product of the results:
```q
q)s1 each as
28 36 48
q)prd s1 each as
48384
```

## Part 2
This one would require too many steps for a BFS, so the solution uses the
[A* algorithm](https://en.wikipedia.org/wiki/A*_search_algorithm) with a heuristic based on the path
lengths from doing a BFS as in part 1. The idea of this heuristic comes from the AoC reddit. Even
so, this solution takes a long time to run (about 10 minutes on the large pair of grids in the real
input) only because q has no built-in priority queue or similar facility and the next best thing
falls short in terms of performance.

Like in paprt 1, we split the input into sections and process each section in a nested function.
```q
q)as:-1_/:(where 0=count each enlist[""],x)cut x
q)as
("###################";"#@#...#@....#@....#";"#.#.#.#.###.#.#####";"#...#.#.#.#.#.#...#";"#.#####...
("#########################";"#@..#.#@....#@..#.#@....#";"#.###.#.#####.#.#.#####.#";"#.....#.#.....
("#########################";"#@..#...#@....#.#@......#";"#.#.#.#.#.#####.#.#.#####";"#.#...#.#.#...

    s1:{[a] ... };

q)a:as 0
q)a
"###################"
"#@#...#@....#@....#"
"#.#.#.#.###.#.#####"
"#...#.#.#.#.#.#...#"
"#.#####.#.#.#.#.#.#"
"#....S#...#S#...#S#"
"###################"
```
In the nested function, we extract the start and goal nodes and blank them out on the map:
```q
q)start:raze til[count a],/:'where each a="@"
q)goal:raze til[count a],/:'where each a="S"
q)a:.[;;:;"."]/[a;start,goal]
q)start
1 1
1 7
1 13
q)goal
5 5
5 11
5 17
q)a
"###################"
"#.#...#.....#.....#"
"#.#.#.#.###.#.#####"
"#...#.#.#.#.#.#...#"
"#.#####.#.#.#.#.#.#"
"#.....#...#.#...#.#"
"###################"
```
Unlike part 1, we cache the neighbors of each node for the BFS. We first find all the open tiles
using a 2D search:
```q
q)pos:raze til[count a],/:'where each a="."
q)pos
1 1
1 3
1 4
1 5
1 7
..
```
We add all four coordinate deltas to each:
```q
q)nxt:pos+/:\:(-1 0;0 1;1 0;0 -1)
q)nxt
0 1  1 2  2 1  1 0
0 3  1 4  2 3  1 2
0 4  1 5  2 4  1 3
0 5  1 6  2 5  1 4
0 7  1 8  2 7  1 6
..
```
We create a mapping from the positions to the adjacent open tiles:
```q
q)nb:pos!nxt@'where each"."=a ./:/:nxt
q)nb
1 1 | ,2 1
1 3 | (1 4;2 3)
1 4 | (1 5;1 3)
1 5 | (2 5;1 4)
1 7 | (1 8;2 7)
..
```
We initialize a matrix to hold the distances for each tile:
```q
q)h:0N*a<>a
q).Q.s1 each h
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
"0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N 0N"
```
We initialize a queue to contain the *goal* positions and a step counter to 0:
```q
q)queue:goal
q)queue
5 5
5 11
5 17
q)step:0
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
In the iteration, we fill in the distances for the nodes in the queue:
```q
q)h:.[;;:;step]/[h;queue]
q)h





     0      0      0

```
We increase the step counter:
```q
q)step+:1
q)step
1
```
We update the queue using the cached neighbors:
```q
q)queue:distinct raze nb queue
q)queue
5 4
4 11
4 17
```
We filter out positions that were already discovered:
```q
q)queue:queue where null h ./:queue
q)queue
5 4
4 11
4 17
```
After the iteration, we have the distance of each node from the respective goal. This variable is
called `h` corresponding to its use in the A* algorithm.
```q
q)h

 8   10 11 12  8  7  6  5 4  12 13 14 15 16
 7   9     13  9          3  11
 6 7 8     14  10    16   2  10    4  3  2
 5             11    15   1  9     5     1
 4 3 2  1  0   12 13 14   0  8  7  6     0

```
For the actual search, there is no queue, instead we maintain a single node list that contains all
the fields used by the A* algorithm. Each node is an element of the cross product of as many
positions as there are bots in the grid.
```q
q)nodes:([pos:enlist start]open:enlist 1b;g:0;f:max h ./:start)
q)nodes
pos           | open g f
--------------| ---------
1 1  1 7  1 13| 1    0 12
```
We iterate as long as there are open nodes:
```q
    while[exec sum open from nodes;
        ...
    ];
```
In the iteration, we pick the next node(s) to expand by looking for nodes that are open and have the
lowest `f` value:
```q
q)nxts:select from nodes where open,f=min f
q)nxts
pos           | open g f
--------------| ---------
1 1  1 7  1 13| 1    0 12
```
We check if we are trying to expand a goal node, which has all of its coordinates match the `goal`
variable. If so, we return the smallest `g` value, which is the number of steps from the start.
```q
    if[count done:select from nxts where goal~/:pos;:exec min g from done];
```
We mark the nodes to expand as not open (the equivalent of removing them from the queue):
```q
q)nodes[key nxts;`open]:0b
q)nodes
pos           | open g f
--------------| ---------
1 1  1 7  1 13| 0    0 12
```
We expand the nodes by adding the coordinate deltas for the four directions, also taking care of
increasing the path length:
```q
q)nxts:update g+1, npos:pos+\:'npos from raze(0!nxts),/:\:([]npos:(-1 0;0 1;1 0;0 -1))
q)nxts
pos            open g f  npos
---------------------------------------
1 1  1 7  1 13 1    1 12 0 1  0 7  0 13
1 1  1 7  1 13 1    1 12 1 2  1 8  1 14
1 1  1 7  1 13 1    1 12 2 1  2 7  2 13
1 1  1 7  1 13 1    1 12 1 0  1 6  1 12
```
We check for any robots that can't perform the move. This is done using a vector conditional
iterated using a `'` (each). The condition is that the map contains an empty tile at the given
coordinates. For each true element, we keep the expanded next position. For each false element, we
revert to the current position. Since this may result in duplicates, we use `distinct`.
```q
q)nxts:distinct update npos:?'["."=a ./:/:npos;npos;pos] from nxts
q)nxts
pos            open g f  npos
---------------------------------------
1 1  1 7  1 13 1    1 12 1 1  1 7  1 13
1 1  1 7  1 13 1    1 12 1 1  1 8  1 14
1 1  1 7  1 13 1    1 12 2 1  2 7  2 13
```
We filter the nodes to only keep those with the smallest `f` value for each position:
```q
q)nxts:select from nxts where g=(min;g)fby npos
q)nxts
pos            open g f  npos
---------------------------------------
1 1  1 7  1 13 1    1 12 1 1  1 7  1 13
1 1  1 7  1 13 1    1 12 1 1  1 8  1 14
1 1  1 7  1 13 1    1 12 2 1  2 7  2 13
```
We also drop any nodes that already have a shorter path recorded. Since non-existing keys would
return a null, we have to fill these with `0W` (infinity) such that they don't count as being
"shorter":
```q
q)nxts:select from nxts where g<0W^nodes[([]pos:npos);`g]
q)nxts
pos            open g f  npos
---------------------------------------
1 1  1 7  1 13 1    1 12 1 1  1 8  1 14
1 1  1 7  1 13 1    1 12 2 1  2 7  2 13
```
We generate the next states of the nodes by shifting the current position to the old position,
shifting the new position to the current position and updating the heuristic function values:
```q
q)nxts:select pos:npos,open:1b,g,f:g+max each h ./:/:npos from nxts
q)nxts
pos            open g f
------------------------
1 1  1 8  1 14 1    1 14
2 1  2 7  2 13 1    1 12
```
We append the updated node states to the nodes table. Since this table is keyed, any existing nodes
will be updated with the new values.
```q
q)nodes,:nxts
q)nodes
pos           | open g f
--------------| ---------
1 1  1 7  1 13| 0    0 12
1 1  1 8  1 14| 1    1 14
2 1  2 7  2 13| 1    1 12
```
The code for the iteration ends here. Eventually, the check for the goal will return the length of
the shortest path.

We call the nested function for each of the sections and take the product of the results:
```q
q)s1 each as
21 16 34
q)prd s1 each as
11424
```
