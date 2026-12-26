# Breakdown
Example input:
```q
x:enlist"[9] [*9] [/2] [1->9] [oct] [bksp]"
```

## Common
We use a common function (`.d15.getfn`) to convert a button's label to a function that performs its
operation. The parameter is the button text without the brackets. The entire body of the function is
a conditional.

If the entire text can be parsed as a number, we have a "literal number" button. The operation is to
multiply the current number by 10 and add the number on the button. This also handles the 0 case.
We [compose](https://code.kx.com/q/ref/compose/) the "multiply by 10" and "add X" functions (which
are themselves projections of the respective operator).
```q
    $[not null d:"J"$x;'[d+;10*];
```
If the string starts with a star, we return a projection of the multiply operator with the number
(parsing the string after dropping the first character):
```q
    "*"=first x;("J"$1_x)*;
```
If the string starts with a slash, we return a projection of the `div` operator with the second
argument bound to the number:
```q
    "/"=first x;div[;("J"$1_x)];
```
If the string contains an arrow in the middle, we return a composition of three functions: the first
is `string` to convert the number to a string of digits, the second is `ssr` to replace the first
digit on the button to the second one, and the third is `"J"$` to convert the result back to an
integer.
```q
    x like"*->*";[(a;b):first each"->"vs x;'["J"$;'[ssr[;a;b];string]]];
```
If the string is `"oct"`, we return a composition of two functions: the first one is `8 vs` to turn
the number into a list of octal digits, the second is `10 sv` to reinterpret those digits as a
decimal number.
```q
    x~"oct";'[10 sv;8 vs];
```
If the string is `"bksp"`, the operation is just dividing the number by 10 using integer division,
which also handles the 0 case, so we return a projection of `div` with the second parameter bound to
10.
```q
    x~"bksp";div[;10];
```

## Part 1
We split the input on spaces and drop the first and last character of each segment (the brackets):
```q
q)a
,"9"
"*9"
"/2"
"1->9"
"oct"
"bksp"
```
We use the common function to find the functions corresponding to the buttons:
```q
q)fns:.d5.getfn each a
+[9]*[10]
*[9]
div[;2]
$["J"]k){,/@[x;1+2*!_.5*#x:(0,/(0,{n:x?"[";$[n=#x;n;n+.z.s$[(#x)=p:x?"]";'"unmatched ]";p]_x:(n+2+..
k){x/:y}[10]k){x\:y}[8]
div[;10]
```
(The definitions of `ssr`, `sv` and `vs` are expanded in place due to the quirks of q's parsing
logic.)

We initialize a list to hold the found numbers, as well as a queue that initially contains a zero:
```q
q)nums:()
q)queue:enlist 0
```
We perform a plain iteration 3 times:
```q
    do[3;
        ...
    ];
```
In the iteration, we apply all the buttons to all the queue items to get the next state of the
queue, making sure to not repeat any numbers, including those already found:
```q
q)queue:distinct[raze fns@\:/:queue]except nums
q)queue
9 0
```
We add the found numbers to the list:
```q
q)nums,:queue
q)nums
9 0
```
The code for the iteration ends here. After the iteration, we have the numbers in the `nums` list,
and their sum is the answer.
```q
q)nums
9 0 99 81 4 11 999 891 49 143 819 729 40 89 121 8 36 2 119 5 13 1
q)asc nums
`s#0 1 2 4 5 8 9 11 13 36 40 49 81 89 99 119 121 143 729 819 891 999
q)sum nums
4268
```

## Part 2
The only changes necessary are:

The iteration no longer happens a fixed number of times. We iterate as long as there are items in
the queue.
```q
    while[count queue;
        ...
    ];
```
Before adding the numbers to the list, we throw out any number with four or more digits:
```q
    queue:queue where queue<10000;
```
The rest still plays out like part 1.
```q
q)asc nums
`s#0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 ..
q)sum nums
35332647
```
