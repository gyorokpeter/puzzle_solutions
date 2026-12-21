# Breakdown
Example input:
```q
x:"\n"vs"id=1, growth=3, limit=10\nid=2, growth=5, limit=20\nid=3, growth=7, limit=30"
```

## Common
We don't have to keep track of the entire structure of the plant, only the lengths and
multiplicities of each section. Whenever a plant grows or splits, the lengths and multiplicities
change in a predictable manner.

The common solution already includes the required optimization for part 3. The caveat of part 3 is
that the growth values are so large that in most seconds, nothing will happen as the plants will
just keep growing instead of splitting. In part 3 (also 2) we only care about splits, so we can skip
ahead however many seconds it would take to get to the next split.

We split the input lines on `", "`, drop the first elements (`id` is useless), split the fields on
equal signs, take the numbers only (the fields are always in the same order), then convert to
integers:
```q
q)", "vs/:x
"id=1" "growth=3" "limit=10"
"id=2" "growth=5" "limit=20"
"id=3" "growth=7" "limit=30"
q)"="vs/:/:1_/:", "vs/:x
"growth" ,"3" "limit"  "10"
"growth" ,"5" "limit"  "20"
"growth" ,"7" "limit"  "30"
q)a:"J"$last each/:"="vs/:/:1_/:", "vs/:x
q)a
3 10
5 20
7 30
```
The common function proceses a single line of input, which consists of two numbers. It also takes
the part number as a parameter.
```q
q)p:7 30
q)part:1
```
We extract the growth and limit values from the input line:
```q
q)gr:p 0
q)lim:p 1
q)gr
7
q)lim
30
```
We initialize the state as a dictionary. The keys are the segment lengths, and the values are the
multiplicities. We count the seed as having a length of 0.
```q
q)st:enlist[0]!enlist 1
```
We also include an entry to count the number of splits under a null key. We take advantage of the
fact that arithmetic with a null value results in null, so this value won't "grow" together with the
rest. For part 2, we start at one split. (For part 1, we omit this initialization, which is
equivalent to setting it to zero.)
```q
q)if[part=2;st[0N]:1];
```
We initialize a step counter:
```q
q)step:0
```
We perform an iteration whose termination condition depends on the current part. For part 1, `lim`
must be greater than the sum of lengths times multiplicities (counting the leaves as 1):
```q
    $[part=1;sum (1^key st)*value st;...
```
For part 2, we simply check the number of leaves under the null key:
```q
    st 0N
```
Putting it together:
```q
    while[lim>$[part=1;sum (1^key st)*value st;part=2;st 0N;'`nyi];
        ...
    ];
```
In the iteration, first we figure out how many seconds to advance. For part 1, this is always one.
For part 2, we check the difference between the `gr` parameter and the largest section length:
```q
q)gr-max key st
7
q)nxt:$[part=1;1;gr-max key st]
q)nxt
1
```
We add the number of passed seconds to the step counter:
```q
q)step+:nxt
q)step
1
```
We update the state by increasing the keys but leaving the values alone:
```q
q)st:(key[st]+nxt)!value st
q)st
1| 1
```
We check if any section needs to split. This is best demonstrated at a later step:
```q
q)st:enlist[7]!enlist 1
q)gr in key st
1b
```
If we need to split, we first add two sections per splitting section, whose lengths are the grow
value divided by 2:
```q
q)st[gr div 2]+:2*st[gr]
q)st
7| 1
3| 2
```
We also add another section of length 1, plus a leaf by incrementing the null-indexed element:
```q
q)st[0N 1]+:st[gr]
q)st
7| 1
3| 2
 | 1
1| 1
```
Finally, we drop the section that just split:
```q
q)st:enlist[gr]_st
q)st
3| 2
 | 1
1| 1
```
The code for the iteration ends here.

After the iteration, the `step` variable contains the step count:
```q
q)step
13
```
However, the input can be tricky with zero-valued parameters. Since the original seed always takes
at least one second to grow, we need to clamp the return value by 1 from below:
```q
q)1 or step
13
```

## Part 1
After parsing the input, we call the common function on each line and sum the results:
```q
q).d9.grow[1]each a
5 9 13
q)sum .d9.grow[1]each a
27
```

## Part 2
After parsing the input, we call the common function on each line and sum the results:
```q
q).d9.grow[2]each a
7 14 21
q)sum .d9.grow[2]each a
42
```

## Part 3
There is no example input for part 3. As mentioned above, the solution for part 2 can be used on the
real part 3 input.
