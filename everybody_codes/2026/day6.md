# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"BRDS:FLWR,SLTT,YSTS\nFLWR:SLTT,YSTS\nSLTT:YSTS,MLKK,BTTR\nNULL:BRDS,FLWR,SLTT"
x,:"\n"vs"YSTS:BRDS,FLWR\nMLKK:SPCS,NULL\nHNYN:BRDS,FLWR,SLTT,YSTS"
```
We split each line on colons:
```q
q)a:":"vs/:x
q)a
"BRDS" "FLWR,SLTT,YSTS"
"FLWR" "SLTT,YSTS"
"SLTT" "YSTS,MLKK,BTTR"
"NULL" "BRDS,FLWR,SLTT"
"YSTS" "BRDS,FLWR"
"MLKK" "SPCS,NULL"
"HNYN" "BRDS,FLWR,SLTT,YSTS"
```
We convert the first elements to symbol, then cut the second elements on commas and convert those to
symbols as well. We put the two together into a dictionary.
```q
q)","vs/:a[;1]
("FLWR";"SLTT";"YSTS")
("SLTT";"YSTS")
("YSTS";"MLKK";"BTTR")
("BRDS";"FLWR";"SLTT")
("BRDS";"FLWR")
("SPCS";"NULL")
("BRDS";"FLWR";"SLTT";"YSTS")
q)b:(`$a[;0])!`$","vs/:a[;1]
q)b
BRDS| `FLWR`SLTT`YSTS
FLWR| `SLTT`YSTS
SLTT| `YSTS`MLKK`BTTR
NULL| `BRDS`FLWR`SLTT
YSTS| `BRDS`FLWR
MLKK| `SPCS`NULL
HNYN| `BRDS`FLWR`SLTT`YSTS
```
We find the items reachable from `NULL` using the
[transitive closure](../../aoc/utils/patterns.md#transitive-closure) technique:
```q
q){[b;x]asc distinct x,raze b x}[b]\[`NULL]
`NULL
`s#`BRDS`FLWR`NULL`SLTT
`s#`BRDS`BTTR`FLWR`MLKK`NULL`SLTT`YSTS
`s#`BRDS`BTTR`FLWR`MLKK`NULL`SLTT`SPCS`YSTS
q)c:{[b;x]asc distinct x,raze b x}[b]/[`NULL]
q)c
`s#`BRDS`BTTR`FLWR`MLKK`NULL`SLTT`SPCS`YSTS
```
The answer is the count of this list minus 1, to discount for `NULL` being on the list.
```q
q)count[c]-1
7
```

## Part 2
Example input:
```q
x:"\n"vs"BRDS:FLWR,SLTT,YSTS\nFLWR:SLTT,YSTS\nSLTT:YSTS,MLKK,BTTR\nNULL:BRDS,FLWR,SLTT"
x,:"\n"vs"YSTS:BRDS,FLWR\nMLKK:SPCS,NULL\nHNYN:BRDS,FLWR,SLTT,YSTS"
```
We split each line on colons:
```q
q)a:":"vs/:x
q)a
"BRDS" "FLWR,SLTT,YSTS"
"FLWR" "SLTT,YSTS"
"SLTT" "YSTS,MLKK,BTTR"
"NULL" "BRDS,FLWR,SLTT"
"YSTS" "BRDS,FLWR"
"MLKK" "SPCS,NULL"
"HNYN" "BRDS,FLWR,SLTT,YSTS"
```
Unlike part 1, we need the reversed version of the mapping. We can achieve this by using `ungroup`
followed by a group-by query. Since `ungroup` requires a table, we put the keys and values into a
table first.
```q
q)([k:`$a[;0]]v:`$","vs/:a[;1])
k   | v
----| --------------------
BRDS| `FLWR`SLTT`YSTS
FLWR| `SLTT`YSTS
SLTT| `YSTS`MLKK`BTTR
NULL| `BRDS`FLWR`SLTT
YSTS| `BRDS`FLWR
MLKK| `SPCS`NULL
HNYN| `BRDS`FLWR`SLTT`YSTS
q)ungroup([k:`$a[;0]]v:`$","vs/:a[;1])
k    v
---------
BRDS FLWR
BRDS SLTT
BRDS YSTS
FLWR SLTT
FLWR YSTS
SLTT YSTS
SLTT MLKK
SLTT BTTR
NULL BRDS
NULL FLWR
NULL SLTT
YSTS BRDS
YSTS FLWR
MLKK SPCS
MLKK NULL
HNYN BRDS
HNYN FLWR
HNYN SLTT
HNYN YSTS
q)b:exec k by v from ungroup([k:`$a[;0]]v:`$","vs/:a[;1])
q)b
BRDS| `NULL`YSTS`HNYN
BTTR| ,`SLTT
FLWR| `BRDS`NULL`YSTS`HNYN
MLKK| ,`SLTT
NULL| ,`MLKK
SLTT| `BRDS`FLWR`NULL`HNYN
SPCS| ,`MLKK
YSTS| `BRDS`FLWR`SLTT`HNYN
```
The rest plays out exactly as in part 1.
```q
q){[b;x]asc distinct x,raze b x}[b]\[`NULL]
`NULL
`s#`MLKK`NULL
`s#`MLKK`NULL`SLTT
`s#`BRDS`FLWR`HNYN`MLKK`NULL`SLTT
`s#`BRDS`FLWR`HNYN`MLKK`NULL`SLTT`YSTS
q)c:{[b;x]asc distinct x,raze b x}[b]/[`NULL]
q)c
`s#`BRDS`FLWR`HNYN`MLKK`NULL`SLTT`YSTS
q)count[c]-1
6
```

## Part 3
Example input:
```q
x:"\n"vs"MEAL:BRDS,CAKE,DOUG\nBRDS:DOUG,FLWR\nCAKE:DOUG,FLWR,NULLv2,NULLv3"
x,:"\n"vs"DOUG:FLWR,YSTS,SLTT,NULLv1\nFLWR:BRDS,DOUG\nYSTS:SPCS\nSOUP:BRDS,CAKE,DOUG,FLWR"
```
We split each line on colons:
```q
q)a:":"vs/:x
q)a
"MEAL" "BRDS,CAKE,DOUG"
"BRDS" "DOUG,FLWR"
"CAKE" "DOUG,FLWR,NULLv2,NULLv3"
"DOUG" "FLWR,YSTS,SLTT,NULLv1"
"FLWR" "BRDS,DOUG"
"YSTS" "SPCS"
"SOUP" "BRDS,CAKE,DOUG,FLWR"
```
We generate the reverse mapping like in part 2. However, this time we store some important info
along the way. So first, we only generate the ungrouped relation:
```q
q)b:ungroup([k:`$a[;0]]v:`$","vs/:a[;1])
q)b
k    v
-----------
MEAL BRDS
MEAL CAKE
MEAL DOUG
BRDS DOUG
BRDS FLWR
CAKE DOUG
CAKE FLWR
CAKE NULLv2
CAKE NULLv3
..
```
We get the full list of ingredients by getting the distinct list of both keys and values:
```q
q)ing:exec distinct (k,v) from b
q)ing
`MEAL`BRDS`CAKE`DOUG`FLWR`YSTS`SOUP`NULLv2`NULLv3`SLTT`NULLv1`SPCS
```
We figure out which are the NULL ingredients:
```q
q)nll:ing where ing like"NULL*"
q)nll
`NULLv2`NULLv3`NULLv1
```
Now we generate the grouped mapping:
```q
q)b2:exec k by v from b
q)b2
BRDS  | `MEAL`FLWR`SOUP
CAKE  | `MEAL`SOUP
DOUG  | `MEAL`BRDS`CAKE`FLWR`SOUP
FLWR  | `BRDS`CAKE`DOUG`SOUP
NULLv1| ,`DOUG
NULLv2| ,`CAKE
NULLv3| ,`CAKE
SLTT  | ,`DOUG
SPCS  | ,`YSTS
YSTS  | ,`DOUG
```
We generate the ingredient lists like in part 2, but this time we don't just have one starting
ingredient but three, so we repeat the whole process 3 times. We can write this concisely by
modifying the previous `/` invocation with the `'` (each) iterator and passing it the three NULL
ingredients, which will cause the whole expression to be evaluated for each.
```q
q)c:{[b;x]asc distinct x,raze b x}[b2]/'[nll]
q)c
`s#`CAKE`MEAL`NULLv2`SOUP
`s#`CAKE`MEAL`NULLv3`SOUP
`s#`BRDS`CAKE`DOUG`FLWR`MEAL`NULLv1`SOUP
```
The ingredients that contain more than one NULL appear in more than one of the lists. So if we raze
together the three lists, we can count which ingredients appear more than once, and the count of
those will be the answer. For safety, we exclude the NULLs themselves, even though they are only
supposed to appear once each.
```q
q)raze[c]except nll
`CAKE`MEAL`SOUP`CAKE`MEAL`SOUP`BRDS`CAKE`DOUG`FLWR`MEAL`SOUP
q)group raze[c]except nll
CAKE| 0 3 7
MEAL| 1 4 10
SOUP| 2 5 11
BRDS| ,6
DOUG| ,8
FLWR| ,9
q)count each group raze[c]except nll
CAKE| 3
MEAL| 3
SOUP| 3
BRDS| 1
DOUG| 1
FLWR| 1
q)1<count each group raze[c]except nll
CAKE| 1
MEAL| 1
SOUP| 1
BRDS| 0
DOUG| 0
FLWR| 0
q)sum 1<count each group raze[c]except nll
3i
```
