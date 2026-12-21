# Breakdown
Example input:
```q
x:()
x,:enlist"####.######"
x,:enlist"#.#.##..#.."
x,:enlist"##.##.##..#"
x,:enlist"#.#.###.###"
x,:enlist"#.###.###.#"
x,:enlist"###.##.#.##"
```

## Part 1
Standard BFS pathfinding.

We set the goal to the bottom right position:
```q
q)goal:-1+count[x],count[first x]
q)goal
5 10
```
We initialize the queue to contain the top left position, and the step counter to zero:
```q
q)queue:enlist 0 0
q)step:0
```
We iterate as long as there are items in the queue:
```q
    while[count queue;
        ...
    ];
```
We check if the goal is in the queue, and if it is, we return the step counter:
```q
    if[goal in queue;:step];
```
Otherwise, we increase the step counter:
```q
q)step+:1
q)step
1
```
We overwrite the map at the positions in the queue with obstacles to prevent moving backwards:
```q
q)x:.[;;:;"."]/[x;queue]
q)x
".###.######"
"#.#.##..#.."
"##.##.##..#"
"#.#.###.###"
"#.###.###.#"
"###.##.#.##"
```
We generate the next coordinates by adding the coordinate deltas for all four directions to all of
the coordinates in the queue:
```q
q)nxts:raze queue+/:\:(-1 0;0 1;1 0;0 -1)
q)nxts
-1 0
0  1
1  0
0  -1
```
We filter the coordinates to those that have a `#` character on the map:
```q
q)queue:nxts where"#"=x ./:nxts
q)queue
0 1
1 0
```
The code for the iteration ends here. Eventually, the check for the goal will return the length of
the path:
```q
q)x
"..........."
"..........."
"..........."
"..........."
"..........."
".........##"
q)step
21
```

## Part 2
_Note that the variable `x` needs to be reset to the example input._

There is no need for any pathfinding here. All we need is the number of times the tiles change
between blocked and free, both horizontally and vertically. We pad the map to find changes at the
borders of the original map.
```q
q)".",/:x,\:"."
".####.######."
".#.#.##..#..."
".##.##.##..#."
".#.#.###.###."
".#.###.###.#."
".###.##.#.##."
q)differ each".",/:x,\:"."
1100011000001b
1111110101100b
1101101101011b
1111110011001b
1111001100111b
1100110111101b
q)a:sum sum 1_/:differ each".",/:x,\:"."
q)a
44i
q)".",/:flip[x],\:"."
".######."
".#.#..#."
".##.###."
".#.#.#.."
"..#####."
".##.#.#."
".#.###.."
".#.#.##."
".##.##.."
".#..#.#."
".#.####."
q)differ each ".",/:flip[x],\:"."
11000001b
11111011b
11011001b
11111110b
10100001b
11011111b
11110010b
11111101b
11011010b
11101111b
11110001b
q)b:sum sum 1_/:differ each ".",/:flip[x],\:"."
q)b
50i
q)a+b
94i
```

## Part 3
For this part, the coordinates will represent the top left corner of the respective tile. So the
start position is still `0 0`, but the goal position is the height and width without subtracting 1
as in part 1. In addition to the position, the nodes now also include the movement direction, with
0 meaning up, 1 meaning right etc. We start with two positions in the queue, one facing right and
one facing down:
```q
q)queue:(0 0 1;0 0 2)
q)step:0
q)goal:count[x],count first x
q)goal
6 11
```
At each step, we need to determine the new direction based on the contents of the four surrounding
tiles. We hardcode these choices in a global dictionary, which maps the four tiles (top left, top
right, bottom left, bottom right) plus direction to the resulting direction.
```q
.d17.nextdir:enlist[("...#";0)]!enlist 1;
.d17.nextdir[("...#";1)]:1;
.d17.nextdir[("...#";2)]:2;
.d17.nextdir[("...#";3)]:2;
.d17.nextdir[("..#.";1)]:2;
.d17.nextdir[("..#.";0)]:3;
.d17.nextdir[("..##";1)]:1;
.d17.nextdir[("..##";3)]:3;
.d17.nextdir[(".#.#";0)]:0;
.d17.nextdir[(".#.#";2)]:2;
.d17.nextdir[(".#..";2)]:1;
.d17.nextdir[(".#..";3)]:0;
.d17.nextdir[(".##.";0)]:3;
.d17.nextdir[(".##.";1)]:2;
.d17.nextdir[(".##.";2)]:1;
.d17.nextdir[(".##.";3)]:0;
.d17.nextdir[(".###";1)]:0;
.d17.nextdir[(".###";2)]:3;
.d17.nextdir[("#...";1)]:0;
.d17.nextdir[("#...";2)]:3;
.d17.nextdir[("#..#";0)]:1;
.d17.nextdir[("#..#";1)]:0;
.d17.nextdir[("#..#";2)]:3;
.d17.nextdir[("#..#";3)]:2;
.d17.nextdir[("#.#.";0)]:0;
.d17.nextdir[("#.#.";2)]:2;
.d17.nextdir[("#.##";2)]:1;
.d17.nextdir[("#.##";3)]:0;
.d17.nextdir[("##..";1)]:1;
.d17.nextdir[("##..";3)]:3;
.d17.nextdir[("##.#";0)]:3;
.d17.nextdir[("##.#";1)]:2;
.d17.nextdir[("###.";3)]:2;
.d17.nextdir[("###.";0)]:1;
```
We iterate with no explicit end condition:
```q
    while[1b;
        ...
    ];
```
In the iteration, we check for reaching the goal as in part 1 (but we need to disregard the
direction):
```q
    if[goal in 2#/:queue;:step];
```
We increment the step counter:
```q
q)step+:1
```
We find the tiles in the four corners of every coordinate in the queue and pair them up with the
respective current direction:
```q
q)sq:("."^x ./:/:(-1 -1;-1 0;0 -1;0 0)+\:/:2#/:queue)(;)'last each queue
q)sq
"...#" 1
"...#" 2
```
We look these up in the mapping to find the next direction for each node:
```q
q)nextdir:.d17.nextdir sq
q)nextdir
1 2
```
We update the queue nodes with the next directions:
```q
q)queue[;2]:nextdir
q)queue
0 0 1
0 0 2
```
We add the coordinate deltas corresponding to the current directions to the node positions:
```q
q)queue[;0 1]+:(-1 0;0 1;1 0;0 -1)nextdir
q)queue
0 1 1
1 0 2
```
The code for the iteration ends here. Eventually, the check for the goal will return the length of
the path:
```q
q)queue
0 7  1
6 11 1
q)step
31
```
