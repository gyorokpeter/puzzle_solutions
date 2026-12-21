# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 2:4:8\nmove 9:7:4"
```
Right from the start, it looks like a better idea to not simulate every tick but to calculate the
number of intersections between the hands over the entire time window. Since calculating the passing
of two moving hands over each other is complex if we also factor in the wrap-around at zero, we can
instead fix one of the hands in place and use the relative speed of the other hands. Since the hands
stop at different times, this creates multiple divisions of time where the relative speeds of the
hands are different.

We need to convert the positions and speeds of the hands into a common base. To do this, we need the
greatest common divisor and least common multiple functions:
```q
    gcd:{if[null x;'"domain"];$[x<0;.z.s[neg x;y];x=y;x;x>y;.z.s[y;x];x=0;y;.z.s[x;y mod x]]};
    lcm:{(x*y)div gcd[x;y]};
```
We extract the number of stops for the hands by splitting the first line on spaces, taking the last
element, splitting it on colons and converting the result to integers:
```q
q)stops:"J"$":"vs last" "vs x 0
q)stops
6 8 12
```
We calculate the size of the circle as the least common multiple of the three stop counts:
```q
q)circsize:lcm/[stops]
q)circsize
24
```
We also calculate how many steps each hand takes per tick by dividing the circle size by the number
of stops for the hands:
```q
q)stepsize:circsize div stops
q)stepsize
4 3 2
```
We figure out the directions of the hands by splitting the last element of the second line on colons
and looking up the two possible values in a dictionary:
```q
q)":"vs last" "vs x 1
"CW"
"CCW"
"CW"
q)dir:((("CW";"CCW")!1 -1)":"vs last" "vs x 1)
q)dir
1 -1 1
```
The actual speed of each hand is its step size multiplied by its direction:
```q
q)speed:stepsize*dir
q)speed
4 -3 2
```
We parse the starting positions of each hand just like the stop counts:
```q
q)"J"$":"vs last" "vs x 2
2 4 8
```
However, we need to multiply these by the step size:
```q
q)start:stepsize*"J"$":"vs last" "vs x 2
q)start
8 12 16
```
Finally, we parse the number of moves:
```q
q)moves:"J"$":"vs last" "vs x 3
q)moves
9 7 4
```
The move counts split the timeline into eras, with the first era starting at tick 0:
```q
q)([]t:0,asc moves)
t
-
0
4
7
9
```
We calculate the speeds of the hands for each era. This is done by using an interated function to
assign the respective value to zero when its step count expires.
```q
q)select spd:{y[where x=z]:0;y}[moves]\[speed;-1_t] from([]t:0,asc moves)
spd
------
4 -3 2
4 -3 0
4 0  0
```
We also add the first and last tick of each era:
```q
q)timeline:select t0:-1_t,t1:1_t,spd:{y[where x=z]:0;y}[moves]\[speed;-1_t] from([]t:0,asc moves)
q)timeline
t0 t1 spd
------------
0  4  4 -3 2
4  7  4 -3 0
7  9  4 0  0
```
We add the positions of each hand by multiplying its speed by the number of ticks. We don't use
`mod` to wrap around at this point.
```q
q)timeline:update pos:-1_sums (enlist[start],spd*t1-t0) from timeline
q)timeline
t0 t1 spd    pos
---------------------
0  4  4 -3 2 8  12 16
4  7  4 -3 0 24 0  24
7  9  4 0  0 36 -9 24
```
We calculate the number of intersections in each era using a nested function. The function takes one
row of the timeline. It also takes the circle size as a bound parameter (since q doesn't have nested
scopes, anything a nested function needs from outside needs to be explicitly passed in).
```q
q)c:circsize
q)x:timeline 0
q)c
24
q)x
t0 | 0
t1 | 4
spd| 4 -3 2
pos| 8 12 16
```
In the nested function, we calculate the relative positions and speeds of the hands in pairs:
```q
q)relpos:x[`pos;1 2 0]-x[`pos;0 1 2]
q)relpos
4 4 -8
q)relspeed:x[`spd;1 2 0]-x[`spd;0 1 2]
q)relspeed
-7 5 2
```
We calculate the number of passes in an inner nested function. This takes the circle size, the two
ends of the time interval, one relative position and the corresponding relative speed.
```q
q)t0:0
q)t1:x[`t1]-x[`t0]
q)st:relpos 0
q)sp:relspeed 0
q)t1
4
q)st
4
q)sp
-7
```
If the speed is zero, there are no passes:
```q
    if[sp=0;:0];
```
We calculate the starting and ending positions in terms of the circle size:
```q
q)b:(st+(t0,t1)*sp)%c
q)b
0.1666667 -1
```
The answer is the number of integers in this interval. However, an integer at the start of the
interval does not count, while one at the end does. To calculate the number of integers, the
interval needs to be in ascending order, although we store this in a different variable in order to
be able to still check which was the starting position:
```q
q)b2:asc b
q)b2
`s#-1 0.1666667
```
To find the number of integers, we round the start of the interval up and round the end of the
interval down:
```q
q)b3:(ceiling,floor)@'b2
q)b3
-1 0
```
The number of integers is the difference between these two numbers plus one, but we have to subtract
the one if the starting position was an integer:
```q
q)(1+b3[1]-b3[0])-b[0]=ceiling b[0]
2
```
We call this nested function with the necessary bound parameters and use `'` (each) to pair up the
relative positions and speeds:
```q
    hits:{[c;t0;t1;st;sp]if[sp=0;:0];b:(st+(t0,t1)*sp)%c;b2:asc b;b3:(ceiling,floor)@'b2;
    (1+b3[1]-b3[0])-b[0]=ceiling b[0]};

q)hits[c;0;x[`t1]-x[`t0]]'[relpos;relspeed]
2 1 1
```
The code for the iterated function ends here.

We call the function for each row of the timeline:
```q
    erahits:{[c;x]
        ...
    }[circsize];

q)erahits each timeline
2 1 1
0 0 0
1 0 0
```
The answer is the sum of this matrix:
```q
q)sum sum erahits each timeline
5
```

## Part 2
Example input:
```q
x:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 2:4:8\nmove 9:7:4\n"
x,:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 1:2:2\nmove 10:12:15\n"
x,:"\n"vs"hands 6:8:12\ndirection CW:CCW:CW\ncurrent 1:2:2\nmove 10:12:20"
```
The bulk of the solution is already done in the code for part 1. We just need to split up the input,
pass it to the part 1 solution, then sum the results. To split it up, we find the empty lines and
use the `cut` operator with those row indices, but because `cut` will leave out the first section if
we don't have an explicit `0` index, we prepend an empty line to the input. We apply the split to
the original input, but with the indices obtained by searching for empty lines in the modified
input. This avoids the empty lines appearing at the wrong end of the sections.
```q
q)where 0=count each enlist[""],x
0 5 10
q)(where 0=count each enlist[""],x)cut x
("hands 6:8:12";"direction CW:CCW:CW";"current 2:4:8";"move 9:7:4";"")
("hands 6:8:12";"direction CW:CCW:CW";"current 1:2:2";"move 10:12:15";"")
("hands 6:8:12";"direction CW:CCW:CW";"current 1:2:2";"move 10:12:20")
```
These sections can be directly passed into the part 1 solution:
```q
q)d13p1 each(where 0=count each enlist[""],x)cut x
5 7 9
q)sum d13p1 each(where 0=count each enlist[""],x)cut x
21
```

## Part 3
No change needed, the part 2 solution can handle this fine.
