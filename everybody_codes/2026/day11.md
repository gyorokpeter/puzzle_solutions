# Breakdown
Example input:
```q
x:"\n"vs"portals: 10\n\n5 10\n2 7"
```

## Part 1
We find the portal count by cutting the first line on `": "`, taking the last element and converting
it to an integer:
```q
q)p:"J"$last": "vs first x
q)p
10
```
The initial portal strain is possible to express in a closed form. We have a sequence of integers
from 1 to `(p div 2)-1`, whose sum is `{(x*x-1)div 2}p div 2`. This appears twice, so the `div 2`
inside the lambda falls out. If the number of portals is even, we also have a middle element with
the value `p div 2`. All of this is multiplied by `p` since the number is the same for each portal.
```q
q){x*x-1}p div 2
20
q)(1-p mod 2)*p div 2
5
q)({x*x-1}p div 2)+(1-p mod 2)*p div 2
25
q)a:p*({x*x-1}p div 2)+(1-p mod 2)*p div 2
q)a
250
```
For the additional portal connections, we split the last two lines on spaces and convert them to
integers, then subtract 1 to make them zero-based:
```q
q)s0:-1+"J"$" "vs/:2_x
q)s0
4 9
1 6
```
We generate a list of all the edges. We pair up each portal with the one before and the one after
it, then add the additional connections. We list each connection in both directions.
```q
q){x,'x+1}til p
0 1
1 2
2 3
3 4
4 5
5 6
6 7
7 8
8 9
9 10
q){x,'x-1}til p
0 -1
1 0
2 1
3 2
4 3
5 4
6 5
7 6
8 7
9 8
q)({(x,'x+1),x,'x-1}til p)mod p
0 1
1 2
2 3
3 4
4 5
5 6
6 7
7 8
8 9
9 0
0 9
1 0
2 1
3 2
4 3
5 4
6 5
7 6
8 7
9 8
q)s:(({(x,'x+1),x,'x-1}til p)mod p),s0,reverse each s0
q)s
0 1
1 2
2 3
3 4
4 5
5 6
6 7
7 8
..
```
The following is a common part that is used for the solutions to the other parts.

We create an adjacency matrix with size `p` times `p`. We initialize it to a huge value (not
infinity as it could overflow, but it should be a high enough value such that it doesn't get reached
by adding together the "finite" values). We add the portal connections with a length of 1 and the
self-connections with a length of 0.
```q
q)plen:(p;p)#1000000
q)plen
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000 1000000
q)plen:.[;;:;1]/[plen;s]
q)plen
1000000 1       1000000 1000000 1000000 1000000 1000000 1000000 1000000 1
1       1000000 1       1000000 1000000 1000000 1       1000000 1000000 1000000
1000000 1       1000000 1       1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1       1000000 1       1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1       1000000 1       1000000 1000000 1000000 1
1000000 1000000 1000000 1000000 1       1000000 1       1000000 1000000 1000000
1000000 1       1000000 1000000 1000000 1       1000000 1       1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1       1000000 1       1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1       1000000 1
1       1000000 1000000 1000000 1       1000000 1000000 1000000 1       1000000
q)plen:.[;;:;0]/[plen;{x,'x}til p]
q)plen
0       1       1000000 1000000 1000000 1000000 1000000 1000000 1000000 1
1       0       1       1000000 1000000 1000000 1       1000000 1000000 1000000
1000000 1       0       1       1000000 1000000 1000000 1000000 1000000 1000000
1000000 1000000 1       0       1       1000000 1000000 1000000 1000000 1000000
1000000 1000000 1000000 1       0       1       1000000 1000000 1000000 1
1000000 1000000 1000000 1000000 1       0       1       1000000 1000000 1000000
1000000 1       1000000 1000000 1000000 1       0       1       1000000 1000000
1000000 1000000 1000000 1000000 1000000 1000000 1       0       1       1000000
1000000 1000000 1000000 1000000 1000000 1000000 1000000 1       0       1
1       1000000 1000000 1000000 1       1000000 1000000 1000000 1       0
```
We find the shortest paths from every node to every other node. The canoncal algorithm for this is
[Floyd-Warshall](https://en.wikipedia.org/wiki/Floyd%E2%80%93Warshall_algorithm). Of course, in a
traditional language, this requires three nested loops. In q we can encode the iterations in the
structure of the calculation. The outer layer is the variable `k`, which we generate using `/`
(over) on a list from 0 to `p-1`:
```q
    plen:{[plen;k]...}/[plen;til p]
```
The inner iterations go through each cell of the matrix. In effect, for each `k`, we take the `k`th
row and the `k`th column of the matrix and generate the sum of the elements of the row/column in
every combination. We compare the resulting matrix to the original one and keep the lower values.
We can generate the combinations of sums using the `/:` (each right) iterator. The iteration in the
other direction is implicit.
```q
    plen[k]+/:plen[;k]
```
For keeping the lower of two values, we use the `and` operator, which extends naturally to matrices:
```q
    plen and plen[k]+/:plen[;k]
```
Putting it together:
```q
q)plen:{[plen;k]plen and plen[k]+/:plen[;k]}/[plen;til p]
q)plen
0 1 2 3 2 3 2 3 2 1
1 0 1 2 3 2 1 2 3 2
2 1 0 1 2 3 2 3 4 3
3 2 1 0 1 2 3 4 3 2
2 3 2 1 0 1 2 3 2 1
3 2 3 2 1 0 1 2 3 2
2 1 2 3 2 1 0 1 2 3
3 2 3 4 3 2 1 0 1 2
2 3 4 3 2 3 2 1 0 1
1 2 3 2 1 2 3 2 1 0
```
We are only ever looking for the sum of the shortest distances:
```q
q)sum sum plen
190
```
This helper function will be called `.d11.plen`.

Back to part 1, we use this as the portal distances after adding the new connections:
```q
q)b:.d11.plen[p;s]
q)b
190
```
The answer is this subtracted from the original value calculated above:
```q
q)a-b
60
```

## Part 2
We parse the input as in part 1:
```q
q)p:"J"$last": "vs first x
q)p
10
q)s0:-1+"J"$" "vs/:2_x
q)s0
4 9
1 6
```
We generate the portal connections by adding all the numbers from -3 to 3 to every portal ID, making
sure to wrap around:
```q
q)s:(({raze x,/:'x+\:-3 -2 -1 1 2 3}til p)mod p)
q)s
0 7
0 8
0 9
0 1
0 2
0 3
1 8
1 9
1 0
..
```
We use the helper function to calculate the shortest distances:
```q
q)a:.d11.plen[p;s]
q)a
120
```
We add the additional connections to the list:
```q
q)s1:s,s0,reverse each s0
q)s1
0 7
0 8
0 9
0 1
0 2
0 3
1 8
..
```
We generate all the possibilities for the third additional connection by taking the cross product of
the portal IDs with themselves, but ignoring any already existing connections:
```q
q)ns:(distinct asc each {(x cross x)except x,'x}til[p])except s1
q)ns
0 4
0 5
0 6
1 5
1 7
2 6
2 7
2 8
3 7
3 8
3 9
4 8
5 9
```
We concatenate each of these in turn (including its reverse) to the list of connections and use the
helper function to check the resulting distances:
```q
q).d11.plen[p]each s1,/:{(x;reverse x)}each ns
114 114 114 114 114 114 114 114 114 114 114 114 114
q)b:min .d11.plen[p]each s1,/:{(x;reverse x)}each ns
q)b
114
q)a-b
6
```

## Part 3
Example input:
```q
x:"\n"vs"portals: 32\n\n1 10\n20 30\n15 29\n13 10"
```
The initial part is similar to part 2:
```q
q)p:"J"$last": "vs first x
q)p
32
q)s0:-1+"J"$" "vs/:2_x
q)s0
0  9
19 29
14 28
12 9
q)s:(({raze x,/:'x+\:-3 -2 -1 1 2 3}til p)mod p)
q)a:.d11.plen[p;s]
q)a
3072
```
We initialize the extended connection list:
```q
q)s1:s,s0,reverse each s0
q)s1
0 29
0 30
0 31
0 1
0 2
0 3
```
The placement of extra connections is a bit more complex. We find out the spacing by dividing the
number of portals by 8:
```q
q)space:p div 8
q)space
4
```
We figure out the possible placements of the stones by adding the properly-spaced stone locations to
each possible offset:
```q
q)stone:til[space]+\:til[8]*space
q)stone
0 4 8  12 16 20 24 28
1 5 9  13 17 21 25 29
2 6 10 14 18 22 26 30
3 7 11 15 19 23 27 31
```
We generate the possible pairings of the numbers from 0 to 7 using a recursive function. The base
case is if we have no numbers to place, then we return an empty list. Otherwise, we pair the first
remaining number with each of the other remaining numbers and call the function recursively to pair
up the rest.
```q
    pairs:{if[0=count x;:enlist()];raze(enlist each first[x],/:1_x),/:'
        .z.s each(1_x)_/:til count[x]-1}til 8;

q).Q.s1 each pairs
"(0 1;2 3;4 5;6 7)"
"(0 1;2 3;4 6;5 7)"
"(0 1;2 3;4 7;5 6)"
"(0 1;2 4;3 5;6 7)"
"(0 1;2 4;3 6;5 7)"
"(0 1;2 4;3 7;5 6)"
..
```
We concatenate the reverse of each pair as well since the connections are reversible:
```q
q)pairs:pairs,'reverse each/:pairs
"(0 1;2 3;4 5;6 7;1 0;3 2;5 4;7 6)"
"(0 1;2 3;4 6;5 7;1 0;3 2;6 4;7 5)"
"(0 1;2 3;4 7;5 6;1 0;3 2;7 4;6 5)"
"(0 1;2 4;3 5;6 7;1 0;4 2;5 3;7 6)"
"(0 1;2 4;3 6;5 7;1 0;4 2;6 3;7 5)"
..
```
We generate the actual portal connections by using the pairs as indices into the stone arrays:
```q
q)ns:s1,/:raze stone@\:pairs
q)ns
0  29 0  30 0  31 0  1  0  2  0  3  1  30 1  31 1  0  1  2  1  3  1  4  2  31 2  0  2  1  2  3  2 ..
0  29 0  30 0  31 0  1  0  2  0  3  1  30 1  31 1  0  1  2  1  3  1  4  2  31 2  0  2  1  2  3  2 ..
0  29 0  30 0  31 0  1  0  2  0  3  1  30 1  31 1  0  1  2  1  3  1  4  2  31 2  0  2  1  2  3  2 ..
0  29 0  30 0  31 0  1  0  2  0  3  1  30 1  31 1  0  1  2  1  3  1  4  2  31 2  0  2  1  2  3  2 ..
0  29 0  30 0  31 0  1  0  2  0  3  1  30 1  31 1  0  1  2  1  3  1  4  2  31 2  0  2  1  2  3  2 ..
..
```
We use each of the connection lists in turn to calculate the total shortest paths, then choose the
minimum:
```q
q).d11.plen[p]each ns
2540 2518 2552 2424 2390 2452 2400 2352 2362 2382 2358 2374 2470 2394 2406 2496 2474 2506 2372 234..
q)b:min .d11.plen[p]each ns
q)b
2218
q)a-b
854
```
