# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"x=0 y=5\nx=5 y=7\nx=6 y=8\nx=7 y=1\nx=8 y=3\nx=10 y=6\nx=15 y=3\nx=18 y=4"
```
Even at this point, it seems to be better to find the answer through calculation rather than by
filling in a grid with boxes. It's just the area of some rectangles after all.

For part 1, the area is made up of three parts: a rising part on the left, a falling part on the
right and the highest stack in the middle. For the rising part, the height is the partial maximum of
the stack heights. For the falling part, it's the same but counting from the right instead of the
left.

We parse the input by splitting on spaces, then equals signs and only keeping the numbers:
```q
q)c:"J"$last each/:"="vs/:/:" "vs/:x
q)c
0  5
5  7
6  8
7  1
8  3
10 6
15 3
18 4
```
We cache the two coordinates in separate variables, the deltas of the horizontal coordinates, the
maximum height and the point at which it is found:
```q
q)p:c[;0]
q)p
0 5 6 7 8 10 15 18
q)dp:deltas p
q)dp
0 5 1 1 1 2 5 3
q)h:c[;1]
q)h
5 7 8 1 3 6 3 4
q)top:max h
q)top
8
q)mid:first where h=top
q)mid
2
```
We calculate the area of the rising part. Each rectangle has the height of the partial maximum (the
`maxs` function), and its width is the delta between its horizontal position and the next one (so
`dp` is offset by one).
```q
q)mid#1_dp
5 1
q)maxs mid#h
5 7
q)(maxs mid#h)*mid#1_dp
25 7
q)t1:sum(maxs mid#h)*mid#1_dp
q)t1
32
```
We do the same for the falling part, but since `maxs` only works in one direction, we reverse the
list:
```q
q)reverse(1+mid)_dp
3 5 2 1 1
q)maxs reverse(1+mid)_h
4 4 6 6 6
q)(maxs reverse(1+mid)_h)*reverse(1+mid)_dp
12 20 12 6 6
q)t2:sum(maxs reverse(1+mid)_h)*reverse(1+mid)_dp
q)t2
56
```
The answer is the area of the two sections plus the single column with the height of `top` in the
middle:
```q
q)t1+top+t2
96
```

## Part 2
Example input:
```q
x:"\n"vs"x=0 y=5 width=1\nx=1 y=4 width=3\nx=5 y=3 width=2\nx=7 y=9 width=1\nx=8 y=8 width=1"
x,:"\n"vs"x=9 y=9 width=3\nx=12 y=3 width=1\nx=16 y=7 width=1\nx=19 y=3 width=5"
x,:"\n"vs"x=25 y=5 width=1\nx=29 y=1 width=2\nx=31 y=6 width=1"
```

There are still 3 sections, but the widths complicate the calculation a bit by not being able to use
a single list of position deltas in both directions. Instead, we store the start and end positions
of each block separately:
```q
q)c:"J"$last each/:"="vs/:/:" "vs/:x
q)st:c[;0]
q)st
0 1 5 7 8 9 12 16 19 25 29 31
q)end:c[;0]+c[;2]-1
q)end
0 3 6 7 8 11 12 16 23 25 30 31
q)h:c[;1]
q)h
5 4 3 9 8 9 3 7 3 5 1 6
q)top:max h
q)top
9
```
The top value can now also appear multiple times, so the middle section may cover multiple blocks.
So we find the first and last occurrence:
```q
q)m1:first where h=top
q)m1
3
q)m2:last where h=top
q)m2
5
```
We calculate the area of the rising section. After setting up the variables, it is quite similar to
part 1.
```q
q)m1#1_deltas st
1 4 2
q)maxs m1#h
5 5 5
q)(maxs m1#h)*m1#1_deltas st
5 20 10
q)t1:sum(maxs m1#h)*m1#1_deltas st
q)t1
35
```
The falling section also works similarly, just using `end` instead of `st` and `m2` instead of `m1`.
```q
q)reverse(1+m2)_deltas end
1 5 2 7 4 1
q)maxs reverse (1+m2)_h
6 6 6 6 7 7
q)(maxs reverse (1+m2)_h)*reverse(1+m2)_deltas end
6 30 12 42 28 7
q)t2:sum(maxs reverse (1+m2)_h)*reverse(1+m2)_deltas end
q)t2
125
```
The middle section now has a width, which is derived from the range not covered by the other two
sections:
```q
q)1+end[m2]-st[m1]
5
q)t3:top*1+end[m2]-st[m1]
q)t3
45
```
The answer is the sum of the areas of the three sections:
```q
q)t1+t2+t3
205
```

## Part 3
The solution for part 2 works for this part without changes.
