# Breakdown

## Part 1
Example input:
```q
x:"\n"vs"id=1 quest=1 part=1 time=187\nid=3 quest=1 part=1 time=413"
x,:"\n"vs"id=5 quest=1 part=3 time=744\nid=2 quest=1 part=3 time=745"
x,:"\n"vs"id=4 quest=1 part=2 time=558\nid=1 quest=1 part=2 time=299"
x,:"\n"vs"id=1 quest=1 part=3 time=362\nid=4 quest=1 part=3 time=1268"
x,:"\n"vs"id=4 quest=1 part=1 time=457\nid=5 quest=1 part=1 time=257"
x,:"\n"vs"id=2 quest=1 part=1 time=192\nid=3 quest=1 part=3 time=1168"
x,:"\n"vs"id=5 quest=1 part=2 time=346\nid=3 quest=1 part=2 time=455"
x,:enlist"id=2 quest=1 part=2 time=562"
```
For parsing the input, we can take advantage of one of q's built-in parsing tools, which breaks a
line of key-value fields into a list of fields. This is an overload of the
[`0:`](https://code.kx.com/q/ref/file-text/#key-value-pairs) operator. In this case, the key-value
separator is the equal sign and the field separator is the space. We cast the keys to symbols for
convenience. Since we have to apply the same transformation to every line, we use the `/:` (each
right) iterator.
```q
q)"S= "0:/:x
id   quest part time   ,"1" ,"1"  ,"1" "187"
id   quest part time   ,"3" ,"1"  ,"1" "413"
id   quest part time   ,"5" ,"1"  ,"3" "744"
id   quest part time   ,"2" ,"1"  ,"3" "745"
id   quest part time   ,"4" ,"1"  ,"2" "558"
id   quest part time   ,"1" ,"1"  ,"2" "299"
id   quest part time   ,"1" ,"1"  ,"3" "362"
id   quest part time   ,"4" ,"1"  ,"3" "1268"
id   quest part time   ,"4" ,"1"  ,"1" "457"
id   quest part time   ,"5" ,"1"  ,"1" "257"
id   quest part time   ,"2" ,"1"  ,"1" "192"
id   quest part time   ,"3" ,"1"  ,"3" "1168"
id   quest part time   ,"5" ,"1"  ,"2" "346"
id   quest part time   ,"3" ,"1"  ,"2" "455"
id   quest part time   ,"2" ,"1"  ,"2" "562"
```
For each line, we have a list of two elements, the first being the keys and the second being the
values. We can join the two together to form dictionaries using the `!` operator, using `.` to apply
it to a list instead of needing to pass in two parameters separately.
```q
q)(!)./:"S= "0:/:x
id   quest part time
----------------------
,"1" ,"1"  ,"1" "187"
,"3" ,"1"  ,"1" "413"
,"5" ,"1"  ,"3" "744"
,"2" ,"1"  ,"3" "745"
,"4" ,"1"  ,"2" "558"
,"1" ,"1"  ,"2" "299"
,"1" ,"1"  ,"3" "362"
,"4" ,"1"  ,"3" "1268"
,"4" ,"1"  ,"1" "457"
,"5" ,"1"  ,"1" "257"
,"2" ,"1"  ,"1" "192"
,"3" ,"1"  ,"3" "1168"
,"5" ,"1"  ,"2" "346"
,"3" ,"1"  ,"2" "455"
,"2" ,"1"  ,"2" "562"
```
Since the keys are the same for all lines, the dictionaries have collapsed into a table. We can cast
the entire table to integers, as it will apply to each cell, but not to the column names themselves:
```q
q)t:"J"$(!)./:"S= "0:/:x
q)t
id quest part time
------------------
1  1     1    187
3  1     1    413
5  1     3    744
2  1     3    745
4  1     2    558
1  1     2    299
1  1     3    362
4  1     3    1268
4  1     1    457
5  1     1    257
2  1     1    192
3  1     3    1168
5  1     2    346
3  1     2    455
2  1     2    562
```
Having a table makes it possible to use `select` and similar statements on it. So we can easily sum
the times per participant ID:
```q
q)select sum time by id from t
id| time
--| ----
1 | 848
2 | 1499
3 | 2036
4 | 2283
5 | 1347
```
In q, sorting a table is not part of the select statement but a separate operator that takes a table
as its right argument and the column(s) to sort on as the left argument. So we can sort the table on
time:
```q
q)`time xasc select sum time by id from t
id| time
--| ----
1 | 848
5 | 1347
2 | 1499
3 | 2036
4 | 2283
```
Finally, we multiply the time by the row number - the implicit row index is called `i`, but it
starts at zero so we add 1 to it. We sum the results. The `exec` keyword indicates that the result
of the query should be unwrapped so we end up with a single integer rather than a table with 1x1
cells.
```q
q)exec time*i+1 from`time xasc select sum time by id from t
848 2694 4497 8144 11415
q)exec sum time*i+1 from`time xasc select sum time by id from t
27598
```

## Part 2
Example input:
```q
x:"\n"vs"id=2 quest=1 part=1 time=100\nid=4 quest=2 part=1 time=150"
x,:"\n"vs"id=1 quest=2 part=1 time=140\nid=1 quest=1 part=2 time=180"
x,:"\n"vs"id=2 quest=2 part=1 time=130\nid=4 quest=1 part=1 time=110"
x,:"\n"vs"id=1 quest=2 part=2 time=210\nid=2 quest=2 part=2 time=240"
x,:"\n"vs"id=1 quest=2 part=3 time=330\nid=2 quest=1 part=2 time=170"
x,:"\n"vs"id=3 quest=1 part=1 time=90\nid=4 quest=1 part=2 time=175"
x,:"\n"vs"id=3 quest=2 part=1 time=120\nid=1 quest=1 part=1 time=120"
x,:"\n"vs"id=3 quest=2 part=2 time=220\nid=2 quest=2 part=3 time=350"
x,:"\n"vs"id=3 quest=1 part=2 time=160"
```
Input parsing is as in part 1:
```q
q)t:"J"$(!)./:"S= "0:/:x
q)t
id quest part time
------------------
2  1     1    100
4  2     1    150
1  2     1    140
1  1     2    180
2  2     1    130
4  1     1    110
1  2     2    210
2  2     2    240
1  2     3    330
2  1     2    170
3  1     1    90
4  1     2    175
3  2     1    120
1  1     1    120
3  2     2    220
2  2     3    350
3  1     2    160
```
We use a query to calculate the sum of times by ID as in part 1, as well as the number of parts by
counting any field (except the grouping field) - for in-memory tables, `i` is perfect for this
purpose.
```q
q)select c:count i,sum time by id from t
id| c time
--| ------
1 | 5 980
2 | 5 990
3 | 4 590
4 | 3 435
```
We sort the table ascending by time but descending by `c`. We can rely on the fact that the sort is
stable, so we sort by time first, then by the count, which of course appears in the opposite order
in the expression.
```q
q)`c xdesc`time xasc select c:count i,sum time by id from t
id| c time
--| ------
1 | 5 980
2 | 5 990
3 | 4 590
4 | 3 435
```
The rest is the same as part 1.
```q
q)exec sum time*i+1 from`c xdesc`time xasc select c:count i,sum time by id from t
6470
```

## Part 3
Example input:
```q
x:"\n"vs"id=2 quest=1 part=1 time=90\nid=4 quest=2 part=1 time=150"
x,:"\n"vs"id=1 quest=2 part=1 time=130\nid=1 quest=1 part=2 time=180"
x,:"\n"vs"id=2 quest=2 part=1 time=130\nid=4 quest=1 part=1 time=110"
x,:"\n"vs"id=1 quest=2 part=2 time=210\nid=2 quest=2 part=2 time=220"
x,:"\n"vs"id=1 quest=2 part=3 time=330\nid=2 quest=1 part=2 time=170"
x,:"\n"vs"id=3 quest=1 part=1 time=90\nid=4 quest=1 part=2 time=170"
x,:"\n"vs"id=3 quest=2 part=1 time=120\nid=1 quest=1 part=1 time=120"
x,:"\n"vs"id=3 quest=2 part=2 time=220\nid=2 quest=2 part=3 time=350"
x,:enlist"id=3 quest=1 part=2 time=170"
```
Input parsing is as in part 1:
```q
q)t:"J"$(!)./:"S= "0:/:x
q)t
id quest part time
------------------
2  1     1    90
4  2     1    150
1  2     1    130
1  1     2    180
2  2     1    130
4  1     1    110
1  2     2    210
2  2     2    220
1  2     3    330
2  1     2    170
3  1     1    90
4  1     2    170
3  2     1    120
1  1     1    120
3  2     2    220
2  2     3    350
3  1     2    170
```
First, we update the times such that the times for later parts includes the times for the earlier
parts. This can be done using a grouped query. Since row order is significant, we can use the `sums`
function and the correct numbers will be summed together. We just need to make sure that the parts
are in ascending order.
```q
q)t2:update sums time by id,quest from`part xasc t
q)t2
id quest part time
------------------
2  1     1    90
4  2     1    150
1  2     1    130
2  2     1    130
4  1     1    110
3  1     1    90
3  2     1    120
1  1     1    120
1  1     2    300
1  2     2    340
2  2     2    350
2  1     2    260
4  1     2    280
3  2     2    340
3  1     2    260
1  2     3    670
2  2     3    700
```
Next, we calculate the points. This also uses a grouped query, this time by quest and part. We need
to put the shortest times first so we sort the table by time.
```q
q)select time by quest,part from `time xasc t2
quest part| time
----------| ---------------
1     1   | 90 90 110 120
1     2   | 260 260 280 300
2     1   | 120 130 130 150
2     2   | 340 340 350
2     3   | 670 700
```
To find the scores, we generate the list of integers up to the number of times using `til`, then
subtract them from the part score, which is the `part` column multiplied by 50:
```q
q)select til count time by quest,part from `time xasc t2
quest part| time
----------| -------
1     1   | 0 1 2 3
1     2   | 0 1 2 3
2     1   | 0 1 2 3
2     2   | 0 1 2
2     3   | 0 1
q)select (50*part)-til count time by quest,part from `time xasc t2
quest part| x
----------| ------------
1     1   | 50 49 48 47
1     2   | 100 99 98 97
2     1   | 50 49 48 47
2     2   | 100 99 98
2     3   | 150 149
```
However, this does not take ties into account. We can handle ties by first looking at whether `time`
changes using the `differ` function, then using a
[vector conditional](https://code.kx.com/q/ref/vector-conditional/) to "blank out" the non-differing
elements with nulls, then using `fills` to "paint over" the blanks with the last non-null value:
```q
q)select differ time by quest,part from `time xasc t2
quest part| time
----------| -----
1     1   | 1011b
1     2   | 1011b
2     1   | 1101b
2     2   | 101b
2     3   | 11b
q)select ?[differ time;(50*part)-til count time;0N] by quest,part from `time xasc t2
quest part| x
----------| ------------
1     1   | 50 0N 48 47
1     2   | 100 0N 98 97
2     1   | 50 49 0N 47
2     2   | 100 0N 98
2     3   | 150 149
q)select fills?[differ time;(50*part)-til count time;0N] by quest,part from `time xasc t2
quest part| x
----------| -------------
1     1   | 50 50 48 47
1     2   | 100 100 98 97
2     1   | 50 49 49 47
2     2   | 100 100 98
2     3   | 150 149
```
We also need to clamp the score such that it doesn't become negative. This can be done using the
`or` operator.
```q
q)t3:select id,score:0 or fills?[differ time;(50*part)-til count time;0N] by quest,part from`time xasc t2
q)t3
quest part| id      score
----------| ---------------------
1     1   | 2 3 4 1 50 50 48 47
1     2   | 2 3 4 1 100 100 98 97
2     1   | 3 1 2 4 50 49 49 47
2     2   | 1 3 2   100 100 98
2     3   | 1 2     150 149
```
To get the final scores, we can sum them by `id`, then sort them in descending order:
```q
q)select sum score by id from ungroup t3
id| score
--| -----
1 | 443
2 | 446
3 | 300
4 | 193
q)desc select sum score by id from ungroup t3
id| score
--| -----
2 | 446
1 | 443
3 | 300
4 | 193
```
It doesn't appear in this example, but we also need to get rid of any ties in the final scores. The
technique for this is the same as for tied times, except this time we are checking for differences
in the `score` column, and the value we are returning on a difference is `i+1`.
```q
q)update mult:fills?[differ score;i+1;0N] from desc select sum score by id from ungroup t3
id| score mult
--| ----------
2 | 446   1
1 | 443   2
3 | 300   3
4 | 193   4
```
This results in a multiplier that we can apply to the scores to get the final checksum:
```q
q)exec score*fills?[differ score;i+1;0N] from desc select sum score by id from ungroup t3
446 886 900 772
q)exec sum score*fills?[differ score;i+1;0N] from desc select sum score by id from ungroup t3
3004
```
