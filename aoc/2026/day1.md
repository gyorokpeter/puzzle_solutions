# Breakdown
Example input:
```q
x:"\n"vs"57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76"
```

## Part 1
We [convert](../utils/patterns.md#input-parsing) each line to an integer:
```q
q)"J"$x
57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76
```
We use the [`group`](https://code.kx.com/q/ref/group/) function to create a mapping of the
occurrences of each number:
```q
q)group"J"$x
57| 0 1 3 6 14 16
55| ,2
76| 4 11 17 20
78| 5 9 13
45| 7 15
43| 8 10 12 18 19
```
We count the entries in each group to get the frequencies:
```q
q)count each group"J"$x
57| 6
55| 1
76| 4
78| 3
45| 2
43| 5
```
We put the mapping in descending order. On a dictionary, `desc` sorts the values, and the keys go
along with them:
```q
q)desc count each group"J"$x
57| 6
43| 5
76| 4
78| 3
45| 2
55| 1
```
The numbers we need are the first 3 keys:
```q
q)key desc count each group"J"$x
57 43 76 78 45 55
q)3#key desc count each group"J"$x
57 43 76
```
We can use `prd` to multiply them together:
```q
q)prd 3#key desc count each group"J"$x
186276
```

## Part 2
The only difference is that we take the last 3 numbers instead of the first 3. This is indicated by
passing in -3 to `#` (take).
```q
q)-3#key desc count each group"J"$x
78 45 55
q)prd -3#key desc count each group"J"$x
193050
```
