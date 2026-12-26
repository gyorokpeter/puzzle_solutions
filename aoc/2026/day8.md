# Breakdown
Example input:
```q
x:"\n"vs"Seed: abcde\nPassword start: 60\nPassword length: 8"
```

## Part 1
We cut each line on `": "` and only keep the last element. We cast the last two elements to integers
and assign the three items to separate variables:
```q
q)(s;p;l):"*JJ"$last each": "vs/:x
q)s
"abcde"
q)p
60
q)l
8
```
For this part, we can extend the string until the required substring is fully contained in it. We
initialize an index counter:
```q
q)i:1
```
We iterate until the length of the string is at least the given position and length:
```q
    while[count[s]<p+l;
        ...
    ];
```
In the iteration, we take a sublist of the string starting at the position index (decreased by one
to make it zero-based) with the length also being the position index:
```q
q)s,:reverse(i-1;i)sublist s
q)s
"abcdea"
```
We increment the position index:
```q
q)i+:1
q)i
2
```
After the iteration, we have the expanded string:
```q
q)s
"abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"
```
We take the substring from the required position (decreased by one to make it zero-based) and with
the required length:
```q
q)(p-1;l)sublist s
"dceacbed"
```

## Part 2
It is no longer feasible to hold the entire string in memory. Instead, we can map the positions
covered by the password back through the expansion algorithm to figure out which original characters
they are copies of.

We parse the input as in part 1:
```q
q)(s;p;l):"*JJ"$last each": "vs/:x
q)s
"abcde"
q)p
60
q)l
8
```
We cache the length of the original string:
```q
q)s0:count s
q)s0
5
```
We generate the list of positions we are interested in:
```q
q)off:100000000000000
q)ps:(off+p-1)+til l
q)ps
100000000000059 100000000000060 100000000000061 100000000000062 100000000000063 100000000000064 10..
```
We iterate until we only have positions that point into the original string:
```q
    while[any ps>=s0;
        ...
    ];
```
We calculate which step each of the goal positions was expanded in. The formula can be derived from
solving a quadratic equation on the position of the last character of each step, which forms an
arithmetic sequence.
```q
q)step:floor(0.5+sqrt[(2*ps)+0.25-2*s0])
q)step
14142136 14142136 14142136 14142136 14142136 14142136 14142136 14142136
```
We find the offset from the start of the step for each position. We calculate the start position of
the step from the formula for the sum of elements of an arithmetic series, then subtract this from
the positions, inverting the result as the positions are reversed by expansion:
```q
q)stpoff:step-ps-s0+(step*step-1)div 2
q)stpoff
12392262 12392261 12392260 12392259 12392258 12392257 12392256 12392255
```
We map the positions back to the position before the given step, since the original position only
depends on the step number. However, we only make this mapping for positions not already within the
bounds of the original string, so we use a vector conditional.
```q
q)ps:?[ps<s0;ps;(step-2)+stpoff]
q)ps
26534396 26534395 26534394 26534393 26534392 26534391 26534390 26534389
```
After the iteration, all the positions are within the bounds of the original string:
```q
q)ps
4 3 4 1 2 0 0 2
```
We index into the original string with these positions to get the password:
```q
q)s ps
"edebcaac"
```
