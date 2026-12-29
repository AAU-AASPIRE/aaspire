# The line's program

<span class="pillar execution">Execution</span> The whole line controlled by one IEC 61499 program: no planner, no
agents, no server while it runs. The process is a row of blocks in the 4diac IDE, made from the same process graph and the
same AASs that the agents and the central control follow. The modules and the planar table keep their own programs on their
own controllers, unchanged.

```mermaid
flowchart LR
    who[Whoever wants a batch] -->|"OPC UA: MakeBatch(6)"| line[The line's program<br/>one FORTE]
    line -->|OPC UA| table[Planar table<br/>its shuttles]
    line -->|OPC UA| filling[Filling]
    line -->|OPC UA| stoppering[Stoppering]
    line -->|OPC UA| more[...]
```

It looks like a module itself: one occupation, one PackML state, one skill. Whoever uses it calls `MakeBatch(Session,
Quantity)` and gets the counts of good, rejected and lost units when the batch has ended. How a unit is made, the volume
included, is the order's process; which one the program follows it says at `Batch/Process`.

## From the process graph to the drawing

```mermaid
flowchart LR
    graph_["Process AAS<br/>the order's process graph"] --> derive
    modules["The modules' AASs<br/>skills, limits, docking points"] --> derive
    config["Configuration<br/>which module stands where"] --> derive
    derive["modgen.lineaas"] --> spec["lines/aseptic.yaml"] --> modgen --> program["4diac project<br/>LineControl"]
```

| In the program | Comes from |
| --- | --- |
| The steps, their order and where each outcome leads | The process graph, with the ways that part and join again |
| Which modules do a step | The modules on the line whose capability meets the one the product's step requires |
| The values a skill gets (`Volume`, `InsertPosition`) | The product's step, and the inputs the graph binds |
| When a fill is in tolerance | The product's `FillWeight`, or its volume and the error allowed |
| Whether a shuttle lands for a step | The graph's Landing and Levitating steps |
| Where a module stands | The configuration (a `LineConfiguration` AAS, or a line of the web UI's simulation), or else the point in the module's own AAS |

Another process graph is other blocks and lines between them, and another configuration is other numbers on the stations.
As long as no new *skill* comes in, no block type changes, so 4diac puts the new program on a controller that already runs.

## The process is the drawing

<figure markdown="span">
  [![A shuttle's part of the program: Unit, Loading, Filling, the check of the fill, Stoppering, Capping, Inspection, the check of its verdict and Unloading in a row; below them Rejecting, Park and the shuttle](../figures/line-program.svg)](../figures/line-program.svg)
  <figcaption>One shuttle's part of the program, made from the process graph of an order. A unit goes through the blocks from
  left to right; one that turns out otherwise goes to Rejecting. Every shuttle has the same.</figcaption>
</figure>

| Block | One for | What it does |
| --- | --- | --- |
| `LINE_Step` | each step of the graph, on each shuttle | Asks the skill's pool for a station, sends the shuttle there, lets the station work with this step's values |
| `LINE_Check` | each outcome the graph tells apart | Compares a result with its limits: this way or the other |
| `LINE_Pool` | each skill | Gives the skill's free stations to the shuttles that ask, the one that has waited longest first |
| `ST_<Skill>` | each module | Takes the module over, offers it to the pool, runs its skill for the shuttle at its dock |
| `LINE_Shuttle` | each shuttle | Takes the shuttle over and moves it with the table's skills `MoveToPosition`, `Land` and `Levitate`; the table finds the way |
| `LINE_Batch` | the line | Hands the units out to the shuttles that are free, and counts how they end |

So a second stoppering module is one block more, and nothing else in the program changes: it names the skill it does, and
the skill's pool hands it work. Two steps with the same skill, such as filling twice, share the pool and differ in their values.

The blocks talk over local channels, and every message is a *state* ("I am at the dock"), never a command: a state that is
said twice, or replaced by a newer one, does no harm. A dock is asked for before the shuttle sets off and kept until the
shuttle is sent on. No two shuttles are ever sent to the same dock, and with fewer shuttles than docks one can always go
on; `modgen` refuses a line where this does not hold.

## The file it is made from

`cell/lines/aseptic.yaml` of the [example line](../lines/aseptic-line.md), shortened. The stations and the process are
written by `modgen.lineaas`; the names, the addresses and the shuttles' waiting places are the engineer's and stay as they are.

```yaml
line: Line
follows: Order0014Process
table:
  endpoints: {pc: "opc.tcp://localhost:4850"}
  shuttles: 3
  parking: {ParkEast: [660, 600, 0], ...}
stations:
  Filling: {module: filling, endpoints: {pc: "opc.tcp://localhost:4852"}, dock: [60, 360, 90]}
  Stoppering: {module: stoppering, endpoints: {...}, dock: [60, 600, 90]}
  Stoppering2: {module: stoppering-2, endpoints: {...}, dock: [120, 900, 0]}
  ...
process:
  - step: Filling
    skill: Filling
    stations: [Filling]
    with: {Volume: 2, InsertPosition: 40}
    outcomes:
      InTolerance: {result: FillWeight, least: 1.9, most: 2.1, next: Stoppering}
      OutOfTolerance: {next: Rejecting}
    failed: Rejecting
  - {step: Stoppering, skill: Stoppering, stations: [Stoppering, Stoppering2], next: Capping, failed: Rejecting}
  ...
```

`modgen` checks it before it draws anything: every value within the module's limits, every step with a module that can do it,
every way leading to an end.

## When something goes wrong

- **A skill fails:** its unit goes to the reject and the others go on. The station takes no more units until a person has
  looked at it and called `Stations/<name>/Return`.
- **A step is cut off half way**, because the module was unplugged or aborted: the shuttle stays where it is, since the
  module's tool may still be in the unit. The others go on. A person takes the unit off and calls
  `Shuttles/<n>/Return`, and only then the station can be returned.
- **A module is unplugged while it is free:** the other stations with its skill take its work.
- **No station is left for a skill:** a new batch ends at once with NotReady, before a unit is begun. Units already under way
  wait for the station to be returned.
- **Stop** lets the units under way end and gives the modules back. **Abort** stops everything at once.

Six vials with the second stoppering module switched off after 90 s, as `run_line.py` prints it. The first one takes over
its vials:

```text
MakeBatch(6) after Order0014Process: 6 good, 0 rejected, 0 lost, 169.2 s
Loading     |1=====  2=====  3=====                  4=====   5=====  6=====                                      |
Filling     |       1====== 2====== 3======                 4====== 5======  6======                              |
Stoppering  |              1=======         3=======               4========   5=======  6=======                 |
Capping     |                         1====   2====   3====                    4====     5====     6====          |
Inspection  |                               1        2      3                         4         5         6       |
Stoppering2 |                        2=======                                                                     |
Unloading   |                                1======  2=====  3=====                  4======    5=====    6===== |
```

## Try it

Everything runs on one PC, the machines simulated. With `--process` or `--configuration` the program is made from the AASs
first, then run:

```powershell
cd forte-runtime; .\build-modules.ps1                 # FORTE with the modules' and the line's block types
cd ..\aseptic-line
python cell/sim/run_line.py --units 6                              # a batch
python cell/sim/run_line.py --units 6 --lose Stoppering2 --after 90   # ... and a module unplugged
python cell/sim/run_line.py --units 4 --process cell/lines/aas/Order0001.json     # another process graph
python cell/sim/run_line.py --units 4 --process cell/lines/aas/Order0014.json --configuration cell/lines/aas/moved.json   # the modules elsewhere
python cell/sim/run_line.py --hold                                 # stays up, for the 4diac IDE or an OPC UA client
```

Another order's graph, with two fills and a stopper after each, on the same modules. The first vial gets its second
fill before the third gets its first:

```text
MakeBatch(4) after Order0001Process: 4 good, 0 rejected, 0 lost, 176.8 s
Loading     |1=====  2=====   3=====                          4=====                                              |
Filling     |       1=====  2=====  1===== 3=====   2====     3=====  4====              4=====                   |
Stoppering  |              1======         1=======        2======    3======                   4=======          |
Stoppering2 |                        2======        3======                   4=======                            |
Inspection  |                                        1               2          3                         4       |
Unloading   |                                         1=====          2=====     3=====                    4===== |
```

## When to choose it

| | The line's program | Agents or central planning |
| --- | --- | --- |
| Needs, while it runs | One controller | An AAS server, a planner or the agents, a PC |
| The process graph | Drawn into the program beforehand, the same for every unit of a batch | Read while running, units may differ |
| Steps the graph leaves in any order | Done in one order, fixed in the drawing | The order that suits the moment |
| A new module | A block more, made from its AAS, and the program downloaded again | Joins the running line with its AAS |
| A step no module can do | Refused | May be answered with a new skill |
| How long six vials take (simulated) | 162 s | 154 to 161 s (agents) |

One product in large numbers does not need more than the program. The times say the same: on this line, with one product and
no surprises, asking around and handing out in order come out level.

What it does not do: it reads the AASs when it is made, not while it runs; it does not count stock, does not mix products, and
does not fill up a vial that got too little (it is rejected). A graph with a circle in it, or with a condition on an edge, is
refused. It has up to four shuttles and four modules per skill, and a batch has to end within 15 min, because FORTE keeps the
call of `MakeBatch` open no longer. It has run in simulation only, not on the real line.
