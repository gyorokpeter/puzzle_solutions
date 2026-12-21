# Input parsing
Some common patterns used for input parsing:
* [`vs`](https://code.kx.com/q/ref/vs/) splits a string on a delimiter, similarly to Python's
  `split`. The delimiter can be a character or string.
```q
q)","vs"1,2,3"
,"1"
,"2"
,"3"
q)"->"vs"1->2->3"
,"1"
,"2"
,"3"
```
* Since we often have to do this with a list of strings, we usually have to combine `vs` with 
  [`/:` (each right)](https://code.kx.com/q/wp/iterators/#each-left-each-right), which shifts it
  down a level of nesting:
```q
q)","vs/:("1,2,3";"4,5,6")
,"1" ,"2" ,"3"
,"4" ,"5" ,"6"
```
* [`$` (cast)](https://code.kx.com/q/ref/tok/) converts between data types. The most common
  variation that appears in puzzles is converting from strings to integers, which takes the form
  `"J"$`. Note that `$` is an atomic operator, so it doesn't need modifiers like `/:` to expand on
  a list - it keeps expanding until it finds a string, at which point it performs the conversion.
  `J` indicates `long` as the target type, which is the default integer type in q. Other types may
  be used in special scenarios, such as `X` to parse hexadecimal values, or `H` or `I` when memory
  usage is important.
```q
q)"J"$","vs/:("1,2,3";"4,5,6")
1 2 3
4 5 6
```

# Range of integers
`til` only generates integers from `0` to `n-1`. What if we need integers between the bounds `a` and
`b`? We can still use `til` but we need to carefully choose the number of integers to generate and
then use an addition to shift the numbers into the correct range.

For example to generate the integers from 10 to 15:
```q
q)a:10
q)b:15
```
The number of integers to generate is the difference between the two bounds plus one (the interval
is closed on both sides).
```q
q)b-a
5
q)1+b-a
6
q)til 1+b-a
0 1 2 3 4 5
```
To shift the numbers to the correct range, we add the lower bound:
```q
q)a+til 1+b-a
10 11 12 13 14 15
```

# 2D search
This technique allows searching for the coordinates of all elements matching a value in a matrix.

Suppose we would like to find all the occurrences of the letter `X` in the following matrix:
```q
x:();
x,:enlist"MMMSXXMASM";
x,:enlist"MSAMXMSMSA";
x,:enlist"AMXSXMAAMM";
x,:enlist"MSAMASMSMX";
x,:enlist"XMASAMXAMM";
x,:enlist"XXAMMXXAMA";
x,:enlist"SMSMSASXSS";
x,:enlist"SAXAMASAAA";
x,:enlist"MAMMMXMMMM";
x,:enlist"MXMXAXMASX";
```
We take advantage of the fact that
the `=` operator is atomic, so we just compare the matrix to a single character and get a boolean
matrix where each element indicates whether that character matches or not.
```q
q)x="X"
0000110000b
0000100000b
0010100000b
0000000001b
1000001000b
1100011000b
0000000100b
0010000000b
0000010000b
0101010001b
```
We can get the second coordinate (column) of the occurrences using the function `where`. When used
on a boolean list, it returns the indices of the true elements. Since we have a list, we have to use
it with `each`.
```q
q)where each x="X"
4 5
,4
2 4
,9
0 6
0 1 5 6
,7
,2
,5
1 3 5 9
```
The first coordinate is the index in the outer list, which we can generate using `til`:
```q
q)til[count x]
0 1 2 3 4 5 6 7 8 9
```
To join the two coordinates together, we use the `,` (concatenation) operator, however we have to
apply some iterators. First, each index must be matched to the corresponding row of the matrix,
so we use `'` (the "omnivalent each" operation):
```q
q)til[count x],'where each x="X"
0 4 5
1 4
2 2 4
3 9
4 0 6
5 0 1 5 6
6 7
7 2
8 5
9 1 3 5 9
```
However this only concatenates the index to the beginning of the list. We need to concatenate it to
every elemnt instead, so we add an _each right_:
```q
q)til[count x],/:'where each x="X"
(0 4;0 5)
,1 4
(2 2;2 4)
,3 9
(4 0;4 6)
(5 0;5 1;5 5;5 6)
,6 7
,7 2
,8 5
(9 1;9 3;9 5;9 9)
```
We raze this list so we get a list of the coordinate pairs:
```q
q)a:raze til[count x],/:'where each x="X"
q)a
0 4
0 5
1 4
2 2
2 4
3 9
..
```

# Transitive closure
The transitive closure of a mapping refers to a derived mapping where each node is mapped to the
nodes that can be reached from it by following the original mapping one or more times. The most
common usage is expanding the adjacency map of a graph to include all indirect connections between
nodes.

Example mapping:
```q
q)m:``fwft`padx`tknk`ugml!(enlist`tknk;`xhth`ktlj`cntj;`pbga`havc`qoyq;`fwft`padx`ugml;`ebii`jptl`gyxo)
q)m
    | ,`tknk
fwft| `xhth`ktlj`cntj
padx| `pbga`havc`qoyq
tknk| `fwft`padx`ugml
ugml| `ebii`jptl`gyxo
```
The core of the trick is to apply the map to itself:
```q
q)m m
    | ,`fwft`padx`ugml
fwft| (`symbol$();`symbol$();`symbol$())
padx| (`symbol$();`symbol$();`symbol$())
tknk| (`xhth`ktlj`cntj;`pbga`havc`qoyq;`ebii`jptl`gyxo)
ugml| (`symbol$();`symbol$();`symbol$())
```
The result is the nested list of nodes reachable in two steps. To find which nodes can be reached in
one or two steps, we prepend the original map:
```q
q)m,'m m
    | (`tknk;`fwft`padx`ugml)
fwft| (`xhth;`ktlj;`cntj;`symbol$();`symbol$();`symbol$())
padx| (`pbga;`havc;`qoyq;`symbol$();`symbol$();`symbol$())
tknk| (`fwft;`padx;`ugml;`xhth`ktlj`cntj;`pbga`havc`qoyq;`ebii`jptl`gyxo)
ugml| (`ebii;`jptl;`gyxo;`symbol$();`symbol$();`symbol$())
```
We eliminate the nesting by razing each element:
```q
q)raze each m,'m m
    | `tknk`fwft`padx`ugml
fwft| `xhth`ktlj`cntj
padx| `pbga`havc`qoyq
tknk| `fwft`padx`ugml`xhth`ktlj`cntj`pbga`havc`qoyq`ebii`jptl`gyxo
ugml| `ebii`jptl`gyxo
```
We would like to repeat this steps until there are no new nodes added. To make this possible, we
deduplicate using `distinct` and put the elements in ascending order. Since we do three different
operations on each sublist, either we can repeat the `each` function name three times, or just wrap
the three operations in a function and apply that with a single `each`.
```q
q)asc each distinct each raze each m,'m m
    | `s#`fwft`padx`tknk`ugml
fwft| `s#`cntj`ktlj`xhth
padx| `s#`havc`pbga`qoyq
tknk| `s#`cntj`ebii`fwft`gyxo`havc`jptl`ktlj`padx`pbga`qoyq`ugml`xhth
ugml| `s#`ebii`gyxo`jptl
q){asc distinct raze x} each m,'m m
    | `s#`fwft`padx`tknk`ugml
fwft| `s#`cntj`ktlj`xhth
padx| `s#`havc`pbga`qoyq
tknk| `s#`cntj`ebii`fwft`gyxo`havc`jptl`ktlj`padx`pbga`qoyq`ugml`xhth
ugml| `s#`ebii`gyxo`jptl
```
To find the transitive closure, we iterate the extension until the result matches the input. The
`/` (over) iterator has an overload that [repeats](https://code.kx.com/q/ref/accumulators/#converge)
until the input no longer changes (or we get the initial input back).
```q
q){{asc distinct raze x} each x,'x x}/[m]
    | `s#`cntj`ebii`fwft`gyxo`havc`jptl`ktlj`padx`pbga`qoyq`tknk`ugml`xhth
fwft| `s#`cntj`ktlj`xhth
padx| `s#`havc`pbga`qoyq
tknk| `s#`cntj`ebii`fwft`gyxo`havc`jptl`ktlj`padx`pbga`qoyq`ugml`xhth
ugml| `s#`ebii`gyxo`jptl
```

# Greatest common divisor and least common multiple

```q
gcd:{if[null x;'"domain"];$[x<0;.z.s[neg x;y];x=y;x;x>y;.z.s[y;x];x=0;y;.z.s[x;y mod x]]};
lcm:{(x*y)div gcd[x;y]};
```
