# Breakdown

## Part 1
Example input:
```q
x:enlist"obbvb"
```

## Common
We hardcode the mapping that indicates how many steps moving from one color to another color takes,
given the repeating color pattern. In effect, this is a two-level dictionary that can be indexed
with two colors to get an integer. On the second level, only the keys are rotated, the values stay
the same.
```q
q).d2.map:{c:1+til count x;x!(c rotate\:x)!\:c}"roygbv"
q).d2.map
r| "oygbvr"!1 2 3 4 5 6
o| "ygbvro"!1 2 3 4 5 6
y| "gbvroy"!1 2 3 4 5 6
g| "bvroyg"!1 2 3 4 5 6
b| "vroygb"!1 2 3 4 5 6
v| "roygbv"!1 2 3 4 5 6
```

## Part 1
By convention, the input is a list of strings, but we only have one line, so we extract that line:
```q
q)a:first x
q)a
"obbvb"
```
We calculate the pairwise step counts needed to move from each color in the input to the next. There
is an iterator `':` (each prior) that applies a function between two consecutive elements, but it's
a bit quirky, as it passes the items in reverse order (this is such that `deltas` and `ratios` can
be defined with it). So we pass in a custom function that applies the map but with the arguments in
the correct order. We also provide an initial element which is `"r"`.
```q
q)"r"{.d2.map[y;x]}':a
1 3 6 1 5
```
The answer is the sum of these step counts.
```q
q)sum"r"{.d2.map[y;x]}':a
16
```

## Part 2
Example input:
```q
x:enlist"rybryb"
```
Moving to the same color that we are already standing on always takes 6 steps. So we should group
the identical colors together, then arrange the groups such that the distance of moving from one
group's color to the next is maximal.

We extract the first line again. We group the colors and count them to get the frequencies:
```q
q)a:first x
q)g:count each group a
q)g
r| 2
y| 2
b| 2
```
We can get the "move to same color" distances by subtracting one from each of the values in the
dictionary, then multiplying the remaining numbers by 6:
```q
q)-1+g
r| 1
y| 1
b| 1
q)6*-1+g
r| 6
y| 6
b| 6
q)mv:sum 6*-1+g
q)mv
18
```
We find the remaining distances in an iteration. We initialize the current position to `"r"` and the
remaining colors from the keys of the dictionary:
```q
q)pos:"r";gk:key g
q)gk
"ryb"
```
We iterate as long as there are colors left to move to:
```q
    while[count gk;
        ...
    ];
```
In the iteration, we look up how many steps it takes to get to each of the remaining colors from the
current position:
```q
q)nxt:desc gk#.d2.map pos
q)nxt
r| 6
b| 4
y| 2
```
We add the highest step count to the total:
```q
q)mv+:first value nxt
q)mv
24
```
We update the current position to the chosen color:
```q
q)pos:first key nxt
q)pos
"r"
```
We remove this color from the remaining colors:
```q
q)gk:gk except pos
q)gk
"yb"
```
The code for the iteration ends here. After the iteration, we have the answer in the `mv` variable:
```q
q)gk
""
q)mv
32
```
