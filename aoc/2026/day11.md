# Breakdown
Example input:
```q
x:()
x,:enlist"acc = acc + 48 if acc < 460"
x,:enlist"acc = 1538 - acc"
x,:enlist"acc = 2109 - acc if acc > 1055"
x,:enlist"acc = acc + 513"
x,:enlist"acc = acc + -8 if acc > 1554"
x,:enlist"acc = 3937 - acc"
x,:enlist"acc = 4773 - acc if acc > 2385"
x,:enlist"acc = acc + 1 if acc > 2380"
x,:enlist"acc = 4765 - acc if acc < 2382"
x,:enlist"acc = acc + -1 if acc < 2384"
x,:enlist"acc = 4769 - acc if acc < 2385"
x,:enlist"acc = acc + -359"
```

## Part 1
We break the input on spaces:
```q
q)a:" "vs/:x
q)a
("acc";,"=";"acc";,"+";"48";"if";"acc";,"<";"460")
("acc";,"=";"1538";,"-";"acc")
("acc";,"=";"2109";,"-";"acc";"if";"acc";,">";"1055")
("acc";,"=";"acc";,"+";"513")
("acc";,"=";"acc";,"+";"-8";"if";"acc";,">";"1554")
("acc";,"=";"3937";,"-";"acc")
("acc";,"=";"4773";,"-";"acc";"if";"acc";,">";"2385")
("acc";,"=";"acc";,"+";,"1";"if";"acc";,">";"2380")
("acc";,"=";"4765";,"-";"acc";"if";"acc";,"<";"2382")
("acc";,"=";"acc";,"+";"-1";"if";"acc";,"<";"2384")
("acc";,"=";"4769";,"-";"acc";"if";"acc";,"<";"2385")
("acc";,"=";"acc";,"+";"-359")
```
We process each instruction in a nested function.
```q
    f:{[acc;ins] ... }

q)acc:2026
q)ins:a 0
q)ins
"acc"
,"="
"acc"
,"+"
"48"
"if"
"acc"
,"<"
"460"
```
In the nested function, we check if the instruction includes a condition:
```q
        if[ins[5]~"if";
            ... ];

q)ins[5]~"if"
1b
```
If so, we extract the comparison operator and its argument, and perform the operator between the
argument and the accumulator. If the result is false, we return the accumulator unchanged.
```q
q)("<>"!(<;>))ins[7;0]
<
q)"J"$ins 8
460
q)(("<>"!(<;>))ins[7;0])[acc;"J"$ins 8]
0b

    if[not(("<>"!(<;>))ins[7;0])[acc;"J"$ins 8];:acc]];
```
Otherwise, we check if the instruction is a subtraction, and either subtract the accumulator from
the numeric argument or add it:
```q
    $[ins[3]~enlist"-";("J"$ins 2)-acc;acc+"J"$ins 4]
```
We call this nested function with `/` (over), using the overload that takes an accumulator and a
list to iterate on:
```q
q)f/[2026;a]
3545
```

## Part 2
Two major changes are needed to make this feasible. First, we have to simulate the instructions
backwards. Whenever we find a conditional instruction, we have to both simulate the condition being
true and false, causing a split. Second, we need to store not individual numbers but intervals, and
merge intervals that touch or overlap. Obviously, this makes the calculation more difficult as a
condition may be true for a whole interval, false for the whole interval or true only for part of
it, requiring the interval to be split.

We split the input on spaces and reverse the order of the lines:
```q
q)a:reverse" "vs/:x
q)a
("acc";,"=";"acc";,"+";"-359")
("acc";,"=";"4769";,"-";"acc";"if";"acc";,"<";"2385")
("acc";,"=";"acc";,"+";"-1";"if";"acc";,"<";"2384")
("acc";,"=";"4765";,"-";"acc";"if";"acc";,"<";"2382")
("acc";,"=";"acc";,"+";,"1";"if";"acc";,">";"2380")
("acc";,"=";"4773";,"-";"acc";"if";"acc";,">";"2385")
("acc";,"=";"3937";,"-";"acc")
("acc";,"=";"acc";,"+";"-8";"if";"acc";,">";"1554")
("acc";,"=";"acc";,"+";"513")
("acc";,"=";"2109";,"-";"acc";"if";"acc";,">";"1055")
("acc";,"=";"1538";,"-";"acc")
("acc";,"=";"acc";,"+";"48";"if";"acc";,"<";"460")
```
We process each instruction in a nested function.
```q
    f:{[accs;ins] ... }

q)accs:enlist 2026 2026
q)ins:a 0
q)ins
"acc"
,"="
"acc"
,"+"
"-359"
```
In the nested function, we apply the operation in reverse to the accumulators. Since a subtraction
reverses the two endpoints of the intervals, we put them in ascending order.
```q
q)pre:asc each$[ins[3]~enlist"-";("J"$ins 2)-accs;accs-"J"$ins 4]
q)pre
2385 2385
```
If there is no condition, we return this as the new accumulator:
```q
    if[not ins[5]~"if";:pre];
```
Otherwise, we extract the condition operator and argument:
```q
q)ins:("acc";enlist"=";"4769";enlist"-";"acc";"if";"acc";enlist"<";"2385")
q)cndop:ins[7;0]
q)cndop
"<"
q)cndv:"J"$ins 8
q)cndv
2385
```
We perform filtering using a nested function. This takes the condition operator, condition argument,
truth value to check and a single interval, and returns the list of intervals after applying the
condition. This will be a 1-element list containing the original interval if all numbers in the
interval fit the condition, an empty list if no numbers fit the condition, or a 1-element list
containing a truncated interval if only part of the interval fits the condition.
```q
    filt:{[cndop;cndv;true;intv]
        $[(cndop="<")and true;
            $[intv[1]<cndv;enlist intv;intv[0]>=cndv;();enlist intv[0],cndv-1];
        (cndop="<")and not true;
            $[intv[0]>=cndv;enlist intv;intv[1]<cndv;();enlist cndv,intv 1];
        (cndop=">")and true;
            $[intv[0]>cndv;enlist intv;intv[1]<=cndv;();enlist (cndv+1),intv 1];
        (cndop=">")and not true;
            $[intv[1]<=cndv;enlist intv;intv[0]>cndv;();enlist intv[0],cndv];
        '`nyi]};
```
The reason to enlist the intervals is such that we can `raze` the results and then the non-matching
intervals will drop out. We call the nested function twice: we check the intervals after applying
the calculation as they are only valid if the condition is true, and we check the intervals before
the calculation as those are only valid if the condition is false.
```q
    pre:raze filt[cndop;cndv;1b]each pre;
    accs:raze filt[cndop;cndv;0b]each accs;
```
We merge the two lists together. We also convert them to be exclusive on the right as the next task
of merging them together is easier to express that way. The merge requires the intervals to be
sorted.
```q
    intvs:asc 0 1+/:pre,accs;
```
We perform the merge by iterating a nested function until the accumulator no longer changes. In the
function, we check if there is any interval whose end point is greater than or equal to the start
point of the next interval, and if there is any such interval, we replace the two with a merged
interval whose start is the minimum of the two start points and the end is the maximum of the two
end points.
```q
    intvs:0 -1+/:{[intvs]merges:where(-1_intvs[;1])>=1_intvs[;0];
        if[0=count merges;:intvs];
        merge:first merges;
        (merge#intvs),enlist[intvs[merge;0],max intvs[merge+0 1;1]],(merge+2)_intvs
    }/[intvs];
```
After the iteration, `intvs` contains the final intervals from applying the instruction.

We call the nested function with an accumulator containing a singleton interval of `2026..2026` and
the reversed list of instructions:
```q
q)f/[enlist 2026 2026;a]
412 412
415 416
421 424
429 430
433 433
438 438
441 442
447 450
455 456
459 460
463 464
469 472
477 478
481 481
486 486
489 490
495 498
503 504
507 507
```
The answer is obtained by subtracting the start points from the end points and adding one for each
interval:
```q
q){1+x[;1]-x[;0]}f/[enlist 2026 2026;a]
1 2 4 2 1 1 2 4 2 2 2 4 2 1 1 2 4 2 1
q)sum{1+x[;1]-x[;0]}f/[enlist 2026 2026;a]
40
```
