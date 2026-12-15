s# Automated Reasoning — the "Port Tavern" problem

Assignment for the *Automated Reasoning* course. The goal is to encode the **Port Tavern** problem (statement in [`05-pt.png`](05-pt.png)) with two declarative technologies and to compare them experimentally:

- **Answer Set Programming (ASP)**, solved with [clingo](https://potassco.org/clingo/);
- **MiniZinc**, a constraint modelling language, solved with OR-Tools CP-SAT (also tried with Gecode and Chuffed).

---

## The problem

A tavern keeper has `k` rooms with 4 tables each, and each table has 4 seats. Among the guests who booked, `p1, …, pn`, he knows:

- `same_table(pi, pj)` — the two guests belong to the same group and must sit at the same table (groups have at most 4 people);
- `hate(pi, pj)` — the two guests hate each other and must **not** be in the same room;
- `dangerous(pi)` — the guest is dangerous and must be seated in a room with **security cameras** (only some rooms have them).

If a table is occupied by a group of one or two people, a further (non-dangerous) group of one or two people may share it.

The task is to find an assignment of guests to tables/rooms that satisfies all the constraints and uses the **minimum number of rooms**.

---

## Contents

| File / folder           | Description                                                                       |
| ----------------------- | --------------------------------------------------------------------------------- |
| `05-pt.png`             | The problem statement                                                             |
| `portTavern.lp`         | ASP encoding for clingo                                                           |
| `assign.mzn`            | MiniZinc model                                                                    |
| `instances_generator.c` | C program that pseudo-randomly generates instances in both formats                |
| `run_pipeline.sh`       | Bash script that generates instances, runs clingo and prepares the MiniZinc files |
| [`Report/`](Report/)    | Report (PDF) with the modelling choices and the experimental results              |

---

## Input format

### ASP (`ASPinstance*.txt`)

Facts, which are concatenated with `portTavern.lp`:

```
room(1..k).            table(1..4*k).           person(1..n).
same_table(i,j).       hate(i,j).               dangerous(i).        security_cameras(r).
```

### MiniZinc (`MZNinstance*.txt`)

A data fragment that is concatenated with `assign.mzn`:

```
int : k = ...;   int : t = 4*k;   int : n = ...;
array[1..n,1..n] of 0..1 : same_table = [| ... |];
array[1..n,1..n] of 0..1 : hate       = [| ... |];
array[1..n]      of 0..1 : dangerous  = [ ... ];
array[1..k]      of 0..1 : security_cameras = [ ... ];
```

---

## Models

### ASP (`portTavern.lp`)

- **Placement.** Every table is in exactly one room (`1{is_in(T,R)}1`), every room has exactly 4 tables (`4{is_in(T,R)}4`), and every person is assigned to exactly one table of one room (`assign(X,T,R)`).
- **Capacity.** The number of people at each table is counted with `#count`; assignments with more than 4 are forbidden.
- **`same_table`.** An integrity constraint forbids two people of the same group from being assigned to different tables.
- **`hate`.** An integrity constraint forbids two people who hate each other from being assigned to the same room.
- **`dangerous`.** An integrity constraint forbids a dangerous person from being assigned to a room without `security_cameras`.
- **Objective.** `room_used(C)` counts the rooms that host at least one person, and `#minimize` minimises it.

### MiniZinc (`assign.mzn`)

- Decision variables: a 0/1 matrix `is_in` (which room each table belongs to), a matrix of sets `assign` (which people sit at each table of each room) and the objective `s`, the number of rooms used.
- Constraints mirror the ASP ones: each table belongs to exactly one room, each room has exactly 4 tables, each person sits at exactly one table, groups stay together, people who hate each other are in different rooms, dangerous people are in rooms with cameras, at most 4 people per table; `s < k` is also imposed.
- The solve statement uses a sequential search annotation (`seq_search`) on `is_in` and `assign`, minimising `s`.

> The model in `assign.mzn` differs in some details from the formulation described in the report (for example, the report describes `is_in` as a vector indexed by table and a search with the `occurrence` / `indomain_random` annotations and restarts). Refer to the report for the models used in the experiments.

---

## Instance generator (`instances_generator.c`)

`generateInput(n, k, N, name)` creates a pair of files `ASP<name>` and `MZN<name>` containing the same pseudo-random instance:

| Parameter | Meaning                                                                                                                                    |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `n`       | number of guests                                                                                                                           |
| `k`       | number of rooms (and `4k` tables)                                                                                                          |
| `N`       | controls the number of constraints: it draws `N/2` same-table pairs, `N/3` hate pairs, `N/3` dangerous guests and `k/2` rooms with cameras |

The generator discards pairs that would create a group of more than four people, symmetric duplicates, and hate pairs between members of the same group, so the actual numbers can be lower than the draws. The random generator is seeded with the current time, so every run produces a different instance.

The `main` function currently generates a single instance (`n = 10, k = 4, N = 5` → `ASPinstance1.txt` and `MZNinstance1.txt`). The calls that produce the other benchmark instances (with different `n`, `k`, `N`) are left commented out in `main`; uncomment the ones you need.

```bash
gcc instances_generator.c -o generator
./generator
```

---

## Running the experiments

### ASP

```bash
cat ASPinstance1.txt portTavern.lp > run1.lp
clingo run1.lp 0 --time-limit 300
```

### MiniZinc

```bash
cat MZNinstance1.txt assign.mzn > run1.mzn
minizinc --solver cp-sat run1.mzn   # the report used OR-Tools CP-SAT; any installed solver works
```

### Automated script

`run_pipeline.sh` automates the pipeline: it compiles and runs the generator, then for each `ASPinstance*.txt` builds the ASP program, runs clingo with a 300-second time limit and stores `result<i>.txt` in a folder `inst<i>`; it also builds the MiniZinc program `provaMZN<i>.mzn` in the same folder, to be run manually with MiniZinc.

Requirements: `bash`, `gcc`, `clingo`.


