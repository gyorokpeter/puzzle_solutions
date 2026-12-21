# Breakdown
Example input:
```q
x:()
x,:enlist"id=1, energy=5, connections=2,5,7"
x,:enlist"id=2, energy=9, connections=6,7"
x,:enlist"id=3, energy=3, connections=4"
x,:enlist"id=4, energy=8, connections=3"
x,:enlist"id=5, energy=1, connections=6,7"
x,:enlist"id=6, energy=7, connections=1,7"
x,:enlist"id=7, energy=6, connections=5"
```

## Input parsing
We split on the substring `", "`, then split on equals signs and only keep the value parts:
```q
q)a:last each/:"="vs/:/:", "vs/:x
q)a
,"1" ,"5" "2,5,7"
,"2" ,"9" "6,7"
,"3" ,"3" ,"4"
,"4" ,"8" ,"3"
,"5" ,"1" "6,7"
,"6" ,"7" "1,7"
,"7" ,"6" ,"5"
```
We convert each field into its own variable. We pack the IDs together with the energy levels and the
connections. The return of the input parsing function is a pair of energies and connections.
```q
q)ens:ids!"J"$a[;1]
q)ens
1| 5
2| 9
3| 3
4| 8
5| 1
6| 7
7| 6
q)conns:ids!"J"$","vs/:a[;2]
q)conns
1| 2 5 7
2| 6 7
3| ,4
4| ,3
5| 6 7
6| 1 7
7| ,5
q)(ens;conns)
1 2 3 4 5 6 7!5 9 3 8 1 7 6
1 2 3 4 5 6 7!(2 5 7;6 7;,4;,3;6 7;1 7;,5)
```

## Common
This is a generic solution that solves all parts. It takes the following parameters:
- `lim`: the energy limit for clouds to explode
  - for parts 1 and 2, set to `0W` so it never triggers
  - for part 3, set to 100 or 1000000 depending on the example
- `ens`: the energy levels from the input parsing
- `conns`: the connections from the input parsing
- `en0`: the energy level of the first impulse
- `orig`: the cloud receiving the first impulse

```q
q)lim:0W
q)en0:5
q)orig:1
```
We initialize a queue of all the impulses. For each impulse, we store the ID of the cloud, the
energy level and the multiplicity. Originally, the queue contains only one impulse with a
multiplicity of one:
```q
q)st:([]id:enlist orig;en:en0;cnt:1)
q)st
id en cnt
---------
1  5  1
```
We perform an iteration. The condition is that there are still items in the queue.
```q
    while[count st;
        ...
    ];
```
We start by updating the energy levels. We group the impulses by cloud ID and sum their energies
multiplied as necessary.
```q
q)exec sum en*cnt by id from st
1| 5
q)ens+:exec sum en*cnt by id from st
q)ens
1| 10
2| 9
3| 3
4| 8
5| 1
6| 7
7| 6
```
We check for exploding clouds by comparing their energy levels to the limit:
```q
q)expl:where ens>=lim
q)expl
`long$()
```
We register new impulses for all the exploding clouds. The energy of the impulse is
specified as a hardcoded 10 (not dependent on `en0` or such). But to compensate for the order of
operations in the solution, we initialize it to 11 instead.
```q
q)st,:([]id:expl;en:count[expl]#11;cnt:1)
q)st
id en cnt
---------
1  5  1
```
We generate the next impulses by looking up the connections of each cloud with an impulse. We
ungroup the impulses and reduce their energy levels by 1.
```q
q)update nxt:conns id,en-1 from st
id en cnt nxt
---------------
1  4  1   2 5 7
q)st2:ungroup update nxt:conns id,en-1 from st
q)st2
id en cnt nxt
-------------
1  4  1   2
1  4  1   5
1  4  1   7
```
We re-group the impulses by the new cloud ID and energy. We drop any impulses going into an exploded
cloud, as well as those with non-positive energy:
```q
q)select from st2 where en>0,not nxt in expl
id en cnt nxt
-------------
1  4  1   2
1  4  1   5
1  4  1   7
q)st:0!select sum cnt by id:nxt,en from st2 where en>0,not nxt in expl
q)st
id en cnt
---------
2  4  1
5  4  1
7  4  1
```
We blank the connections of the exploded clouds:
```q
    conns[expl]:count[expl]#enlist`long$()
```
We also filter out the exploded clouds from the targets of every other cloud:
```q
    conns:conns except\:expl
```
We also set the energy levels of the exploded clouds to zero:
```q
    ens[expl]:0
```
The code for the iteration ends here.

After the iteration, we have the final energy levels in the `ens` variable, and their sum is the
answer.
```q
q)ens
1| 15
2| 15
3| 3
4| 8
5| 17
6| 17
7| 27
q)sum ens
102
```

## Common for parts 1 and 2
We call the common input parsing function:
```q
q)(ens;conns):d7in x
```
We figure out the initial cloud by finding which one has the maximum connections:
```q
q)count each conns
1| 3
2| 2
3| 1
4| 1
5| 2
6| 2
7| 1
q){x=max x}count each conns
1| 1
2| 0
3| 0
4| 0
5| 0
6| 0
7| 0
q)first where{x=max x}count each conns
1
```
Using this as the `orig` parameter, we call the common function, filling in the rest of the
parameters. As mentioned above, `lim` needs to be `0W`. `en0` will come from one level higher.
```q
q)d7sim[0W;ens;conns;en0;first where{x=max x}count each conns]
102
```

## Part 1
We call the common part 1-2 function with the value of 5 for `en0`:
```q
q)d7p12[5;x]
102
```

## Part 2
We call the common part 1-2 function with the value of 10 for `en0`:
```q
q)d7p12[10;x]
1316
```

## Part 3
This function takes `lim` as a parameter.
```q
q)lim:100
```
We call the common input parsing function:
```q
q)(ens;conns):d7in x
```
We call the common function, hardcoding `en0` to 10 but passing in each ID (which are the keys of
both `ens` and `conns`) as `orig`. The maximum result is the answer:
```q
q)d7sim[lim;ens;conns;10]each key conns
108 187 94 94 101 11 159
q)max d7sim[lim;ens;conns;10]each key conns
187
```
