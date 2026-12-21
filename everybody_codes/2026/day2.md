# Breakdown

## Part 1
Example input:
```q
x:()
x,:enlist"4<3 2<5 3>1 1>2 1<5 4<1 3>2 4<2 3>5 4<5"
x,:enlist"4>1 2>1 3>2 1<5 4>5 2<5 3>1 4>3 2<4 5<3"
x,:enlist"5>1 5>2 4>1 2<4 3>2 3<4 1>2 3>5 1<3 4>5"
```
We process each line in a nested function.
```q
q)a:first x
q)a
"4<3 2<5 3>1 1>2 1<5 4<1 3>2 4<2 3>5 4<5"
```
We split the line on spaces:
```q
q)b:" "vs a
q)b
"4<3"
"2<5"
"3>1"
"1>2"
"1<5"
"4<1"
"3>2"
"4<2"
"3>5"
"4<5"
```
Since the list of comparisons is complete, the higher an item's rank is in the final order, the more
times that item will appear on the "greater" side of a comparison. So we extract the numbers on the
greater sides and sort them by frequency.

We find whether an inequality is a "greater than" or "less than" comparison by looking up the
character at index 1 in the two-element list `"><"`:
```q
q)b[;1]
"<<>><<><><"
q)"><"?b[;1]
1 1 0 0 1 1 0 1 0 1
```
We index into the inequalities depending on which operator is being used. Since the numbers are at
either index 0 or 2, not 0 or 1 as in the list above, we multiply the list by 2 to get the correct
indices:
```q
q)2*"><"?b[;1]
2 2 0 0 2 2 0 2 0 2
```
We need to apply the indices to the respective inequality. We can express this by iterating the `@`
(index) operator with `'` (each), which has a "zipping" behavior:
```q
q)b@'2*"><"?b[;1]
"3531513235"
```
We group the resulting numbers and count the groups to get the frequencies:
```q
q)group b@'2*"><"?b[;1]
3| 0 2 6 8
5| 1 4 9
1| 3 5
2| ,7
q)count each group b@'2*"><"?b[;1]
3| 4
5| 3
1| 2
2| 1
```
We sort the frequency dictionary in descending order, which will reorder the keys to go along with
the values, then we get the keys to have the numbers in the final order:
```q
q)desc count each group b@'2*"><"?b[;1]
3| 4
5| 3
1| 2
2| 1
q)c:key desc count each group b@'2*"><"?b[;1]
q)c
"3512"
```
At this point, the smallest element is missing from the list. As the numbers all range from 1 to 5,
we can remedy this by taking the `union` of the final order and the list of all the possible
numbers. q doesn't have a "set" data type, and here we rely on the semantics of `union` which is to
append the elements of the second list that don't appear in the first, so the order is
deterministic.
```q
q)c union"12345"
"35124"
```
Finally, we convert the string into an integer, which is te result of the inner function.
```q
q)"J"$c union"12345"
35124
```
We apply this function to each line of the input:
```q
    n:{[a]...}each x;

q)n
35124 43521 43512
```
The answer is the sum of these:
```q
q)sum n
122157
```

## Part 2
Example input:
```q
x:()
x,:enlist"2<5 3>1 1>2 1<5 4<1 3>2 4<2 3>5 4<5"
x,:enlist"2>1 3>2 1<5 4>5 2<5 3>1 4>3 2<4 5<3"
x,:enlist"5>1 5>2 4>1 3>2 3<4 1>2 3>5 1<3 4>5"
```
Once again, we process each line in a nested function.
```q
q)a:first x
q)a
"2<5 3>1 1>2 1<5 4<1 3>2 4<2 3>5 4<5"
```
We split the line on spaces:
```q
q)b:" "vs a
q)b
"2<5"
"3>1"
"1>2"
"1<5"
"4<1"
"3>2"
"4<2"
"3>5"
"4<5"
```
This time, the digits vary from being between 1 and 5 and being between 1 and 9, so we extract all
the distinct digits:
```q
q)b[;0 2]
"25"
"31"
"12"
"15"
"41"
"32"
"42"
"35"
"45"
q)raze b[;0 2]
"253112154132423545"
q)distinct raze b[;0 2]
"25314"
q)ids:asc distinct raze b[;0 2]
q)ids
`s#"12345"
```
We figure out which pair is the missing one. First, we generate all possible pairs by concatenating
the first element of the pair to all possible second elements such that the pair is in ascending
order. The potential second elements are those that are later in the original list, so we
consecutively drop more and more elements:
```q
q)1+til count ids
1 2 3 4 5
q)(1+til count ids)_\:ids
"2345"
"345"
"45"
,"5"
""
```
We concatenate the first element of the pair with the second element. The order of applying the
iterators is important here: on the inner level, we want to concatenate one item to each element
of a list, which requires the `/:` iterator, but on the outer level, we want to apply the inner
operation pairwise between the elements of two lists, which requires the `'` iterator. The inner
iteration comes first in the syntax.
```q
q)ids,/:'(1+til count ids)_\:ids
("12";"13";"14";"15")
("23";"24";"25")
("34";"35")
,"45"
()
q)pairs:raze ids,/:'(1+til count ids)_\:ids
q)pairs
"12"
"13"
"14"
"15"
"23"
"24"
"25"
"34"
"35"
"45"
```
We extract the pairs that do appear in the input, sort them in ascending order, and find which one
is missing:
```q
q)b[;0 2]
"25"
"31"
"12"
"15"
"41"
"32"
"42"
"35"
"45"
q)asc each b[;0 2]
`s#"25"
`s#"13"
`s#"12"
`s#"15"
`s#"14"
`s#"23"
`s#"24"
`s#"35"
`s#"45"
q)pairs except asc each b[;0 2]
"34"
```
The result of `except` is a list. In a well-formed input, there will only be one element, so we can
assign the list using a pattern match to a singleton list to extract that element (the old way is to
just call `first` on the list, but the pattern match adds a guardrail in case of a bug or malformed
input that we get an error instead of continuing with a bad intermediate result):
```q
q)enlist[missing]:pairs except asc each b[;0 2]
q)missing
"34"
```
Next, we need to figure out the relationship between the elements of the missing pair. We rely on
the fact that the item that is later in the final rank still appears more often on the "greater"
side of comparisons than the earlier one. (This is where the guarantee that the input is solvable
kicks in. It would be unsolvable if the missing pair was next to each other in the final order,
because in that case, the exact missing comparison would determine the ordering between the two.)

We extract the "greater" sides of the inequalities, once again using the trick from part 1 to
effectively swap them depending on which way the comparison operator faces:
```q
q)g:b@'2*"><"?b[;1]
q)g
"531513235"
```
We count the grouping of the "greater" sides and index it with the missing pair to get the counts
of their appearances, and apply the `<` operator to find out whether the missing pair should have a
`<` or `>` inserted:
```q
q)group[g]
5| 0 3 8
3| 1 5 7
1| 2 4
2| ,6
q)group[g]missing
1 5 7
`long$()
q)count each group[g]missing
3 0
q)(<). count each group[g]missing
0b
q)"><"(<). count each group[g]missing
">"
```
We join together the elements of the pair and the operator to find the missing inequality, and
append it to the list of inequalities:
```q
q)missing[0],("><"(<). count each group[g]missing),missing 1
"3>4"
q)b
"2<5"
"3>1"
"1>2"
"1<5"
"4<1"
"3>2"
"4<2"
"3>5"
"4<5"
q)b,:enlist missing[0],("><"(<). count each group[g]missing),missing 1
q)b
"2<5"
"3>1"
"1>2"
"1<5"
"4<1"
"3>2"
"4<2"
"3>5"
"4<5"
"3>4"
```
At this point, the input looks like that for part 1, so we finish off using the same technique:
```q
q)c:key desc count each group b@'2*"><"?b[;1]
q)c
"3512"
q)c union ids
"35124"
q)"J"$c union ids
35124
```
The rest goes on the same way as the previous part, as the example input gives the exact same
result as the one for part 1.

## Part 3
Example input:
```q
x:()
x,:enlist"3>1 1>2 1<5 4<2 3>5"
x,:enlist"2>1 2<5 3>1 4>3 2<4 5<3"
x,:enlist"5>1 3<4 1>2 3>5"
```
Once again, we process each line in a nested function.
```q
q)a:first x
q)a
"3>1 1>2 1<5 4<2 3>5"
```
We split the line on spaces:
```q
q)b:" "vs a
q)b
"3>1"
"1>2"
"1<5"
"4<2"
"3>5"
```
We get the different item IDs as in part 2:
```q
q)ids:asc distinct raze b[;0 2]
q)ids
`s#"12345"
```
We extract both elements of each pair, swapping as necessary depending on the direction of the
inequality:
```q
q)b2:(b@'2*"<>"?b[;1]),'b@'2*"><"?b[;1]
q)b2
"13"
"21"
"15"
"42"
"53"
```
We fill in the inequalities using an iterated function. This is a similar technique to
[transitive closure](../../aoc/utils/patterns.md#transitive-closure), except we group and ungroup at
each step to have a list of inequalities.
```q
q)x:b2
q)group x[;0]
1| 0 2
2| ,1
4| ,3
5| ,4
q)m:x[;1]group x[;0]
q)m
1| "35"
2| ,"1"
4| ,"2"
5| ,"3"
q)m x[;1]
""
"35"
,"3"
,"1"
""
q)x[;0],/:'m x[;1]
()
("23";"25")
,"13"
,"41"
()
q)raze x[;0],/:'m x[;1]
"23"
"25"
"13"
"41"
q)distinct x,raze x[;0],/:'m x[;1]
"13"
"21"
"15"
"42"
"53"
"23"
"25"
"41"
q)b3:{m:x[;1]group x[;0];distinct x,raze x[;0],/:'m x[;1]}/[b2]
q)b3
"13"
"21"
"15"
"42"
"53"
"23"
"25"
"41"
"43"
"45"
```
Now that we have the full list, we can use the same technique as in the previous parts to figure out
the order:
```q
q)c:key desc count each group b3[;1];
q)c
"3512"
q)"J"$c union ids
35124
```
The rest goes on the same way as the previous parts, as the example input gives the exact same
result as the one for part 1.
