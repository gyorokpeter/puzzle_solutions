# Breakdown
Example input:
```q
x:()
x,:enlist"###########"
x,:enlist"#####.#####"
x,:enlist"###.....###"
x,:enlist"##.......##"
x,:enlist"##.>>.<<.##"
x,:enlist"#v...>...v#"
x,:enlist"##...v...##"
x,:enlist"##.......##"
x,:enlist"###.....###"
x,:enlist"#####.#####"
x,:enlist"###########"
```

## Common
The common function takes three parameters:
- the number of steps to simulate, which is fixed at 10 for part 1, but will be infinite in part 2
  to indicate the lack of a step limit
- the HP of each ghost, which will be infinite in part 1, and will be customized for parts 2/3
- the input map
```q
q)hp:10
```
We start by finding the ghosts on the map using a 2D search:
```q
q)gh0:raze til[count x],/:'where each x in"^>v<"
q)gh0
4 3
4 4
4 6
4 7
5 1
5 5
5 9
6 5
```
We put the ghosts into a table. Each ghost starts with full HP, and we also convert the starting
direction from the character representation to an integer (0 for up, 1 for right etc.):
```q
q)gh:([]c:gh0;hp;dir:"^>v<"?x ./:gh0)
q)gh
c   hp dir
----------
4 3 10 1
4 4 10 1
4 6 10 3
4 7 10 3
5 1 10 2
5 5 10 1
5 9 10 2
6 5 10 2
```
As an optimization for part 3, we store a record of the ghost table. We maintain separate memos for
position+direction and for HP:
```q
q)memo:enlist select c,dir from gh
q)memo
+`c`dir!((4 3;4 4;4 6;4 7;5 1;5 5;5 9;6 5);1 1 3 3 2 1 2 2)
q)memoH:enlist select hp from gh
q)memoH
+(,`hp)!,10 10 10 10 10 10 10 10
```
We initialize a step counter and a collision counter:
```q
q)total:0
q)step:0
```
We perform a simple iteration with the given number of steps. For part 2, since we specify the step
limit to be infinite, this would be a practically infinite loop, but there is a return in the
middle.
```q
    do[steps;
        ...
    ];
```
In the iteration, we increase the step counter:
```q
q)step+:1
q)step
1
```
We calculate the next positions for the ghosts by adding a coordinate delta corresponding to the
current direction to their position:
```q
q)gh:update nxt:c+(-1 0;0 1;1 0;0 -1)dir from gh
q)gh
c   hp dir nxt
--------------
4 3 10 1   4 4
4 4 10 1   4 5
4 6 10 3   4 5
4 7 10 3   4 6
5 1 10 2   6 1
5 5 10 1   5 6
5 9 10 2   6 9
6 5 10 2   7 5
```
We check which one will collide by comparing the map tile at the next position to the hash
character:
```q
q)gh:update coll:"#"=x ./:nxt from gh
q)gh
c   hp dir nxt coll
-------------------
4 3 10 1   4 4 0
4 4 10 1   4 5 0
4 6 10 3   4 5 0
4 7 10 3   4 6 0
5 1 10 2   6 1 1
5 5 10 1   5 6 0
5 9 10 2   6 9 1
6 5 10 2   7 5 0
```
We add the collisions to the total:
```q
q)total+:exec sum coll from gh
q)total
2
```
For the collided ghosts, we update their direction to the next one (wrapping around), override their
next coordinate with the current one, and reduce their HP by 1:
```q
q)gh:update dir:(dir+1)mod 4,nxt:c,hp-1 from gh where coll
q)gh
c   hp dir nxt coll
-------------------
4 3 10 1   4 4 0
4 4 10 1   4 5 0
4 6 10 3   4 5 0
4 7 10 3   4 6 0
5 1 9  3   5 1 1
5 5 10 1   5 6 0
5 9 9  3   5 9 1
6 5 10 2   7 5 0
```
We "commit" the next state by replacing the current position with the next one. We also remove any
ghosts with no HP at this point.
```q
q)gh:select c:nxt,dir,hp from gh where 0<hp
q)gh
c   dir hp
----------
4 4 1   10
4 5 1   10
4 5 3   10
4 6 3   10
5 1 3   9
5 6 1   10
5 9 3   9
7 5 2   10
```
We find if there are any ghosts colliding with each other. To do this, we calculate the number of
entries grouped by the coordinates, and check if the number of entries is greater than one.
```q
q)gh:update coll:1<count i by c from gh
q)gh
c   dir hp coll
---------------
4 4 1   10 0
4 5 1   10 1
4 5 3   10 1
4 6 3   10 0
5 1 3   9  0
5 6 1   10 0
5 9 3   9  0
7 5 2   10 0
```
We add these new collisions to the total:
```q
q)total+:exec sum coll from gh
q)total
4
```
For the collided ghosts, we rotate their direction by two (wrapping around) and reduce their HP by
1:
```q
q)gh:update dir:(dir+2)mod 4,hp-1 from gh where coll
q)gh
c   dir hp coll
---------------
4 4 1   10 0
4 5 3   9  1
4 5 1   9  1
4 6 3   10 0
5 1 3   9  0
5 6 1   10 0
5 9 3   9  0
7 5 2   10 0
```
We commit the ghost table, also removing any ghosts without HP:
```q
q)gh:select c,dir,hp from gh where 0<hp
q)gh
c   dir hp
----------
4 4 1   10
4 5 3   9
4 5 1   9
4 6 3   10
5 1 3   9
5 6 1   10
5 9 3   9
7 5 2   10
```
If there are zero ghosts left at this point, we are done and we return the step counter and total
collisions:
```q
    if[0=count gh;:(step;total)];
```

**The following is an optimization for part 3.**

The main challenge of part 3 is that the ghosts' HP is so high that they will keep just moving
around and colliding with each other millions of times. However, as usual with these "simulate
forever" puzzles, we can look for a pattern in the states to cut down the number of steps needed.
Therefore, we store the states of the ghosts in the memo, then we check if we have already seen the
current state.

To demonstrate, we restart the simulation with 100 HP and end up in this state:
```q
q)gh
c   dir hp
----------
7 2 1   59
7 3 3   44
7 3 3   46
7 2 1   65
5 6 1   70
5 7 3   87
5 8 1   82
1 5 1   83
```
We generate the "fingerprint" that we have to look up in the memo, which consists of the coordinates
and direction:
```q
q)ghm:select c,dir from gh
q)ghm
c   dir
-------
7 2 1
7 3 3
7 3 3
7 2 1
5 6 1
5 7 3
5 8 1
1 5 1
```
We look up the fingerprint in the memo. We also store the index if it is found. Due to how the `?`
operator works, a match is indicated with an index that is less than the count of the list.
```q
q)count[memo]>ind:memo?ghm
1b
q)ind
46
```
We append the previous HP of the ghosts from the HP memo:
```q
q)gh:gh,'select prevhp:hp from memoH[ind]
q)gh
c   dir hp prevhp
-----------------
7 2 1   59 79
7 3 3   44 64
7 3 3   46 66
7 2 1   65 85
5 6 1   70 76
5 7 3   87 91
5 8 1   82 88
1 5 1   83 87
```
We also find the delta between the current and previous HP:
```q
q)gh:update delta:prevhp-hp from gh
q)gh
c   dir hp prevhp delta
-----------------------
7 2 1   59 79     20
7 3 3   44 64     20
7 3 3   46 66     20
7 2 1   65 85     20
5 6 1   70 76     6
5 7 3   87 91     4
5 8 1   82 88     6
1 5 1   83 87     4
```
We can now skip a number of steps where the ghosts' HPs change predictably. We can skip until there
is at least one ghost that is about to die due to running out of HP. This happens for the ghost
whose HP divided by their delta is the smallest. However, we need to make sure not to skip too far
ahead, since skipping one cycle too many might skip over the exact step when the ghost dies. So we
subtract 1 from the HP before dividing by delta to find how many cycles to skip.
```q
q)exec (hp-1) div delta from gh
2 2 2 3 11 21 13 20
q)skip:exec min (hp-1) div delta from gh
q)skip
2
```
We add the step count corresponding to the skipped cycles to the step counter (not that it is used
for anything in part 2, but it's useful for progress tracking):
```q
q)step+:skip*count[memo]-ind
q)step
106
```
We update the ghost table by subtracting the HP lost through the skipped cycles:
```q
q)gh:select c,dir,hp-skip*delta from gh
q)gh
c   dir hp
----------
7 2 1   19
7 3 3   4
7 3 3   6
7 2 1   25
5 6 1   58
5 7 3   79
5 8 1   70
1 5 1   75
```
We clear both memos to avoid reprocessing the subsequent states as repetitions:
```q
    memo:();
    memoH:();
```
Finally, regardless of whether there was a hit in the memo or not, we append the current state of
the ghosts and their HP to the respective memos:
```q
    memo,:enlist ghm;
    memoH,:enlist select hp from gh;
```
The code for the iteration ends here. For part 1, we exit the loop after the given number of steps,
so we return the step counter and total collisions.
```q
    (step;total)
```

## Part 1
We call the common function with 10 steps and infinite HP. The answer is the last element of the
result.
```q
q)last d10[10;0W;x]
29
```

## Part 2
This function takes the ghosts' HP as a parameter. We call the common function with infinite steps
and the given HP. The answer is the first element of the result.
```q
q)first d10[0W;10;x]
53
q)first d10[0W;10000;x]
50000
```

## Part 3
Example input:
```q
x:()
x,:enlist"#######################"
x,:enlist"###########.###########"
x,:enlist"#######.^>.^.<^.#######"
x,:enlist"#####..<.>.v^>>^^<#####"
x,:enlist"####..v<^v.>.>v..^.####"
x,:enlist"###.................###"
x,:enlist"###.................###"
x,:enlist"##.......<...<.<....>##"
x,:enlist"##...v....>....v.v<.^##"
x,:enlist"##........###........##"
x,:enlist"##v......#####.......##"
x,:enlist"#.<......#####......>.#"
x,:enlist"##.......#####.......##"
x,:enlist"##........###........##"
x,:enlist"##...................##"
x,:enlist"##...................##"
x,:enlist"###.................###"
x,:enlist"###.................###"
x,:enlist"####...............####"
x,:enlist"#####.............#####"
x,:enlist"#######....v....#######"
x,:enlist"###########.###########"
x,:enlist"#######################"
```
The solution is the same as the one for part 2.
```q
q)first d10[0W;1000000000000;x]
13314695352588
```
