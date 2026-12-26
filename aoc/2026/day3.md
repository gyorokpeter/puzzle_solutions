# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"#####\n#####\n#####\n#####\n#####"
```
We find all pairs of `#` characters that are on a top-left to bottom-right diagonal, then check if
the two other corners of the resulting squares are also `#` characters.

We use a [2D search](../utils/patterns.md#2d-search) to find all the `#` characters on the map:
```q
q)coord:raze til[count x],/:'where each"#"=x
q)coord
0 0
0 1
0 2
0 3
0 4
1 0
1 1
..
```
We generate the cross product of the coordinate list with itself as a table:
```q
q)t:([]a:coord)cross([]b:coord)
q)t
a   b
-------
0 0 0 0
0 0 0 1
0 0 0 2
0 0 0 3
0 0 0 4
0 0 1 0
0 0 1 1
0 0 1 2
..
```
We find the pairs that can form a main diagonal by ensuring that the first coordinate is less than
the second coordinate in both components, and the difference between the corresponding component of
the pair is the same:
```q
q)t2:select from t where all each a<b,(b[;0]-a[;0])=b[;1]-a[;1]
q)t2
a   b
-------
0 0 1 1
0 0 2 2
0 0 3 3
0 0 4 4
0 1 1 2
0 1 2 3
0 1 3 4
0 2 1 3
0 2 2 4
..
```
We generate the coordinates of the other two corners of the candidate squares, and check if the
result is in the original coordinate list:
```q
q)select (a[;0],'b[;1]), (b[;0],'a[;1]) from t2
x   x1
-------
0 1 1 0
0 2 2 0
0 3 3 0
0 4 4 0
0 2 1 1
0 3 2 1
0 4 3 1
..
q)select ((a[;0],'b[;1])in coord),(b[;0],'a[;1])in coord from t2
coord coord1
------------
1     1
1     1
1     1
1     1
1     1
..
q)exec sum ((a[;0],'b[;1])in coord)and(b[;0],'a[;1])in coord from t2
30i
```

## Part 2
Example input:
```q
x:"\n"vs"#######\n#######\n#######\n#######\n#######\n#######\n#######"
```
Instead of checking the diagonals, we check the side of the rectangle that falls into the bottom
right quadrant (allowing for horizontal sides).

We generate the coordinate pairs as in part 1:
```q
q)coord:raze til[count x],/:'where each"#"=x
q)t:([]a:coord)cross([]b:coord)
q)t
a   b
-------
0 0 0 0
0 0 0 1
0 0 0 2
0 0 0 3
0 0 0 4
0 0 0 5
..
q)count t
2401
```
We filter the pairs to only those that are in the bottom right quadrant:
```q
q)t2:select from t where a[;0]<=b[;0],a[;1]<b[;1]
q)t2
a   b
-------
0 0 0 1
0 0 0 2
0 0 0 3
0 0 0 4
0 0 0 5
..
q)count t2
588
```
We generate one of the other corners of the square and check if it is in the original coordinate
list:
```q
q)select ((a[;0]+b[;1]-a[;1]),'a[;1]-b[;0]-a[;0]) from t2
x
----
1 0
2 0
3 0
4 0
5 0
6 0
1 -1
2 -1
..
..
q)t3:select from t2 where ((a[;0]+b[;1]-a[;1]),'a[;1]-b[;0]-a[;0])in coord
q)t3
a   b
-------
0 0 0 1
0 0 0 2
0 0 0 3
0 0 0 4
0 0 0 5
0 0 0 6
0 1 0 2
0 1 0 3
..
q)count t3
242
```
We generate the fourth corner and filter to it:
```q
q)select ((b[;0]+b[;1]-a[;1]),'b[;1]-b[;0]-a[;0]) from t3
x
---
1 1
2 2
3 3
4 4
5 5
6 6
1 2
2 3
3 4
..
q)t4:select from t3 where ((b[;0]+b[;1]-a[;1]),'b[;1]-b[;0]-a[;0])in coord
q)t4
a   b
-------
0 0 0 1
0 0 0 2
0 0 0 3
0 0 0 4
0 0 0 5
0 0 0 6
0 1 0 2
0 1 0 3
..
q)count t4
196
```
