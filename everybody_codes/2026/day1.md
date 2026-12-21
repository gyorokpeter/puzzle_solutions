# Breakdown
Example input:
```q
x:enlist"3,11,12,16,24,25"
```

## Part 1
By convention, the input is a string list, but it has only one element, so we take it out using
`first`. We [parse the input](../../aoc/utils/patterns.md#input-parsing) by cutting on commas and
casting to integers:
```q
q)","vs first x
,"3"
"11"
"12"
"16"
"24"
"25"
q)a:"J"$","vs first x
q)a
3 11 12 16 24 25
```
To find the maximum length of the side of the square that can fill the given area, we take the
square root of the number of tiles:
```q
q)sqrt a
1.732051 3.316625 3.464102 4 4.898979 5
```
If the length happens to be a fractional number, we have to round it up. In q this operation is done
by the `ceiling` function:
```q
q)ceiling sqrt a
2 4 4 4 5 5
```
We would like to convert the length back to the area. There is no "square" or "multiply by self"
built-in function, but it is simple to use a small lambda to do it, which is most useful for
integers (since the built-in `xexp` returns a float result):
```q
q){x*x}ceiling sqrt a
4 16 16 16 25 25
```
To get the number of missing pinecones, we subtract the original number from the rounded-up result:
```q
q)({x*x}ceiling sqrt a)-a
1 5 4 0 1 0
```
The answer is the sum of this list:
```q
q)sum({x*x}ceiling sqrt a)-a
11
```

## Part 2
We parse the input as in part 1:
```q
q)a:"J"$","vs first x
q)a
3 11 12 16 24 25
```
Since the square is now hollow, we need to subtract 4 for the four corners and then divide the
result by 4 to get the (inner) side length:
```q
q)a-4
-1 7 8 12 20 21
q)(a-4)%4
-0.25 1.75 2 3 5 5.25
```
We once again round up using `ceiling`:
```q
q)ceiling(a-4)%4
0 2 2 3 5 6
```
We also need to make sure that the side length is at least 1. In q we can use the `or` operator (its
punctuation character form is `|`) between integers to pick the greater of the two. Using this
between a lower bound and a list will clamp the list with the lower bound.
```q
q)1 or ceiling(a-4)%4
1 2 2 3 5 6
```
We undo the previous operations to arrive at the tiles taken up by the square:
```q
q)4*1 or ceiling(a-4)%4
4 8 8 12 20 24
q)4+4*1 or ceiling(a-4)%4
8 12 12 16 24 28
```
As in part 1, we subtract the original number of pinecones to find the number of missing ones, then
sum the list:
```q
q)(4+4*1 or ceiling(a-4)%4)-a
5 1 0 0 0 3
q)sum(4+4*1 or ceiling(a-4)%4)-a
9
```

## Part 3
We parse the input as in part 1:
```q
q)a:"J"$","vs first x
q)a
3 11 12 16 24 25
```
To compensate for the missing center piece, we add one to the numbers before taking the square root:
```q
q)a+1
4 12 13 17 25 26
q)sqrt a+1
2 3.464102 3.605551 4.123106 5 5.09902
```
We also need to make the side length an odd number. One way to do this is to subtract one, divide by
two (using float division) and take the ceiling, then undo the division and subtraction:
```q
q)sqrt[a+1]-1
1 2.464102 2.605551 3.123106 4 4.09902
q)(sqrt[a+1]-1)%2
0.5 1.232051 1.302776 1.561553 2 2.04951
q)ceiling(sqrt[a+1]-1)%2
1 2 2 2 2 3
q)1+2*ceiling(sqrt[a+1]-1)%2
3 5 5 5 5 7
```
We square the numbers and take back the one to restore the hole:
```q
q){x*x}1+2*ceiling(sqrt[a+1]-1)%2
9 25 25 25 25 49
q)-1+{x*x}1+2*ceiling(sqrt[a+1]-1)%2
8 24 24 24 24 48
```
The rest is similar to the previous parts:
```q
q)(-1+{x*x}1+2*ceiling(sqrt[a+1]-1)%2)-a
5 13 12 8 0 23
q)sum(-1+{x*x}1+2*ceiling(sqrt[a+1]-1)%2)-a
61
```
