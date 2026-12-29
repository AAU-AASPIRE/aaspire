# The line's program

<span class="pillar execution">Execution</span> The whole line controlled by one IEC 61499 program: no planner, no
agents, no server. The process is a row of blocks in the 4diac IDE, and the blocks find each other while the program
runs. `modgen` generates it from one file; the modules and the planar table keep their own programs on their own
controllers, unchanged.

```mermaid
flowchart LR
    who[Whoever wants a batch] -->|"OPC UA: MakeBatch(6, 1 mL)"| line[The line's program<br/>one FORTE]
    line -->|OPC UA| table[Planar table<br/>its shuttles]
    line -->|OPC UA| filling[Filling]
    line -->|OPC UA| stoppering[Stoppering]
    line -->|OPC UA| more[...]
```

It looks like a module itself: one occupation, one PackML state, one skill. Whoever uses it calls `MakeBatch(Session,
Quantity, Volume)` and gets the counts of good, rejected and lost units when the batch has ended.

## The process is the drawing

<figure markdown="span">
  [![A shuttle's part of the program: Unit, Load, Fill, Stopper, Cap, Inspect and Unload in a row; below them Reject, Park and the shuttle](../figures/line-program.svg)](../figures/line-program.svg)
  <figcaption>One shuttle's part of the program. A unit goes through the blocks from left to right; one that does not pass a step
  goes to Reject. Every shuttle has the same.</figcaption>
</figure>

| Block | One for | What it does |
| --- | --- | --- |
| `LINE_Step` | each step of the process, on each shuttle | Asks the step's pool for a station, sends the shuttle there, lets the station work, hands on to the next step |
| `LINE_Pool` | each step | Gives the step's free stations to the shuttles that ask, the one that has waited longest first |
| `ST_<Step>` | each module | Takes the module over, offers it to the pool, runs its skill for the shuttle at its dock |
| `LINE_Shuttle` | each shuttle | Takes the shuttle over and moves it with the table's skill `MoveToPosition`; the table finds the way |
| `LINE_Batch` | the line | Hands the units out to the shuttles that are free, and counts how they end |

So a second stoppering module is one block more, and nothing else in the program changes: it names the step it does, and
the step's pool hands it work.

The blocks talk over local channels, and every message is a *state* ("I am at the dock"), never a command: a state that is
said twice, or replaced by a newer one, does no harm. A dock is asked for before the shuttle sets off and kept until the
shuttle is sent on. No two shuttles are ever sent to the same dock, and with fewer shuttles than docks one can always go
on; `modgen` refuses a line where this does not hold.

## The file it is made from

`cell/lines/aseptic.yaml` of the [example line](../lines/aseptic-line.md), shortened:

```yaml
line: Line
table:
  endpoints: {pc: "opc.tcp://localhost:4850"}
  shuttles: 3
  parking: {ParkEast: [660, 600, 0], ...}
stations:
  Filling: {module: filling, endpoints: {pc: "opc.tcp://localhost:4852"}, dock: [60, 360, 90]}
  Stoppering: {module: stoppering, endpoints: {...}, dock: [60, 600, 90]}
  Stoppering2: {module: stoppering-2, endpoints: {...}, dock: [120, 900, 0]}
  ...
batch:
  Volume: {unit: mL, minimum: 0.5, maximum: 10.0, default: 1.0}
process:
  - {step: Fill, skill: Filling, stations: [Filling], with: {Volume: Volume}}
  - {step: Stopper, skill: Stoppering, stations: [Stoppering, Stoppering2]}
  - {step: Inspect, skill: Inspection, stations: [Inspection], passes: Passed}
  ...
reject: {step: Reject, skill: Rejecting, stations: [Rejecting]}
```

The skills' parameters, limits and results are read from the modules' own specs.

## When something goes wrong

- **A skill fails:** its unit goes to the reject and the others go on. The station takes no more units until a person has
  looked at it and called `Stations/<name>/Return`.
- **A step is cut off half way**, because the module was unplugged or aborted: the shuttle stays where it is, since the
  module's tool may still be in the unit. The others go on. A person takes the unit off and calls
  `Shuttles/<n>/Return`, and only then the station can be returned.
- **A module is unplugged while it is free:** the other stations of the step take its work.
- **No station is left for a step:** a new batch ends at once with NotReady, before a unit is begun. Units already under way
  wait for the station to be returned.
- **Stop** lets the units under way end and gives the modules back. **Abort** stops everything at once.

Six vials with the second stoppering module switched off after 90 s, as `run_line.py` prints it. The first one takes over
its vials:

```text
MakeBatch(6, 1 mL): 6 good, 0 rejected, 0 lost, 166.5 s
Loading     |1====== 2=====  3=====                   4======  5=====  6=====                                     |
Filling     |       1===== 2======  3======                  4=====   5=====  6======                             |
Stoppering  |              1=======        3=======                 4=======  5========  6=======                 |
Capping     |                         1====  2====   3====                    4====      5====     6====          |
Stoppering2 |                       2=======                                                                      |
Inspection  |                               1       2       3                        4          5         6       |
Unloading   |                                1======  2======  3=====                 4=====    5======    6===== |
```

## Try it

Everything runs on one PC, the machines simulated:

```powershell
cd forte-runtime; .\build-modules.ps1                 # FORTE with the modules' and the line's block types
cd ..\aseptic-line
python cell/sim/run_line.py --units 6                              # a batch
python cell/sim/run_line.py --units 6 --lose Stoppering2 --after 90   # ... and a module unplugged
python cell/sim/run_line.py --hold                                 # stays up, for the 4diac IDE or an OPC UA client
```

## When to choose it

| | The line's program | Agents or central planning |
| --- | --- | --- |
| Needs | One controller | An AAS server, a planner or the agents, a PC |
| The process | Drawn, the same for every unit of a batch | From each product's AAS, units may differ |
| A new module | A block more, and the program downloaded again | Joins the running line with its AAS |
| A step no module can do | Refused | May be answered with a new skill |
| How long six vials take (simulated) | 158 s | 154 to 161 s (agents) |

One product in large numbers does not need more than the program. The times say the same: on this line, with one product and
no surprises, asking around and handing out in order come out level.

What it does not do: it does not read the AASs, does not count stock, and does not mix products. It has up to four shuttles
and four modules per step, and a batch has to end within 15 min, because FORTE keeps the call of `MakeBatch` open no longer.
It has run in simulation only, not on the real line.
