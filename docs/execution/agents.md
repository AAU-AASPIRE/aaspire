# Line agents

<span class="pillar execution">Execution</span> `aaspire_mas`: the multi-agent orchestrator. A product
agent per unit ordered walks its product's recipe and asks for one step at a time; a resource agent per
module and per transport bids for the steps its resource can carry out and carries out the steps it
wins. The I4.0 language of VDI/VDE 2193, on a small runtime of its own (agents, behaviours,
conversations, a clock that can run simulated time, tracing), in one process or over Zenoh. Repository
[aaspire-mas](https://github.com/AAU-AASPIRE/aaspire-mas).

<figure markdown="span">
  [![Orders starting a product agent per unit; the bidding between a product agent and the resource
  agents in four messages; how a resource agent reaches its module](../figures/agents.png)](../figures/agents.png)
  <figcaption>An order starts a product agent per unit; each step is bid for (call for proposals,
  proposal or refusal, acceptance, result); the winner creates the skill if it is only described and
  runs it through one of three executors.</figcaption>
</figure>

## The parts and where they run

| Part | Runs | Does |
| --- | --- | --- |
| A module | its own controller: FORTE and the module's program | Occupation, its states, its skills over OPC UA; announces itself |
| Its AAS | the AAS server | What it is and offers |
| **The manager** | the server (`python -m aaspire_mas`) | A resource agent for every module the AAS server holds, started on the server's MQTT events and stopped when the AAS goes; the order agent |
| **The order agent** | in the manager | Takes an order (product, quantity) as a message or over HTTP and starts a product agent per unit |
| **A product agent** | in the manager | Walks its product's steps: calls for proposals, chooses, has the product carried to the module, reports to whoever ordered |
| **A resource agent** | in the manager | Bids what its resource offers; creates a described skill first when its bid is accepted; runs the skill; commands its module's state and mode as the line does |
| **The gateway** | the server (`python -m aaspire_mas.gateway`, port 8096) | The line's state and unit mode; passes the web UI's commands to the agents as people's orders, or [to the behaviour tree](#under-the-behaviour-tree) where that is in charge |

The agents run on the server, not on the modules' devices: a device runs the module's control program
and nothing that decides. The module stays what it is delivered as, an IEC 61499 program and an AAS,
and the agents stay replaceable.

## The bidding

<figure markdown="span">
  [![A vial's agent asks who can stopper it; the two stoppering modules answer with their times, capping cannot; the transport agent brings the vial to the one that is done first](../figures/agents-talk.svg)](../figures/agents-talk.svg)
  <figcaption>One step on the planar table. The times are examples.</figcaption>
</figure>

For each step the product agent sends a **call for proposals** with the step's required capability to
every resource agent. Each answers with a **proposal** (the offered capability that covers the values,
the skill that realizes it, whether it is built or only described) or a **refusal**. A proposal is
binding: the resource refuses others, saying it is busy, until the product agent decides. The product
agent takes a proposal whose skill is built before one that needs a reconfiguration, has the product
carried to the module, **accepts** it and rejects the rest; the resource agent **informs** of the
result or of the failure. A failed step is asked for again of the others.

Custody decides who may carry a product: a resource holds a product from the Receiving it carried out
until the Releasing, and only the transport that holds a product moves it.

## Reaching the module

| Executor | How |
| --- | --- |
| `opcua` | Straight to the module's OPC UA server with [modlink](../integration/modlink.md); the agent occupies the module from its start on |
| `opcua-step` | The same, the module occupied for each step alone: occupy, Execute, start, wait, release |
| `dmp` | The skill's Operation invoked at the AAS server; the [DMP](../integration/dmp.md) calls the module; the state read from InfluxDB |
| `simulated` | No module: the time a skill takes (tests, a demo without hardware) |

## Use it

```powershell
python -m pip install -e aaspire-mas
python -m aaspire_mas --aas http://localhost:8081 --transport inprocess                          # a resource agent per module
python -m aaspire_mas --aas http://localhost:8081 --transport inprocess --order <Product>AAS:3   # ... and three units
python -m aaspire_mas --aas http://localhost:8081 --mqtt localhost:1883 --http 8095              # as in the server stack
```

`--transport inprocess` keeps every agent in the process; by default the agents talk over Zenoh and the
process listens on `tcp/0.0.0.0:7447`, so agents in other processes reach it (`--connect`); `--trace`
writes every message and decision, with its correlation ids, to a file.
`--executor opcua|dmp|simulated` chooses how skills run; `--http` takes orders over HTTP too
(`POST /orders {"product": "<Product>AAS", "quantity": 3}`).

Start with `--executor simulated` to watch the bidding without any hardware, then switch to `opcua`
against [a module on a PC](../how-to/simulation.md).

## A module unplugged and plugged in again

A module is known by its asset, not by its port or address. The registration on the server marks its AAS
(`Registration` in its Variables: `Connected`, the place its switch port stands for), and its resource agent
follows it. The AAS and the agent stay while the module is away.

<figure markdown="span">
  [![What the module, the registration, its AAS, its agent and the vials do while it works, is unplugged, is away,
  is plugged in again and is reset](../figures/agents-unplugged.svg)](../figures/agents-unplugged.svg)
  <figcaption>From unplugged to working again, not to scale in time.</figcaption>
</figure>

- **Away**, the agent quotes Unavailable and stands nowhere on the table; it keeps its stock and timings. Units that
  booked it are told and plan again. The line's reset passes over it and the line's stop does not wait for it.
- **Back**, at the same place or another, the module is not brought to Execute by itself: a reset homes its axes, and
  someone has just plugged it in. It takes work after a person's reset (Reset and Start on the module, or the order
  `recover` to its agent). So does a module that is new to a running line. When the agents are started, they do
  bring up every module that is connected.
- **No `Registration`** in the AAS (a simulated or planned module): the agent takes it as there.

<figure markdown="span">
  [![Nine vials on seven modules; Stoppering 2 unplugged at 32 s, plugged in at 62 s and reset at 72
  s](../figures/agents-batch.svg)](../figures/agents-batch.svg)
  <figcaption>A simulated batch (`tests/test_disconnected.py`): Stoppering 2 is unplugged during vial 2's step. The
  figure is from before 29 December 2026, when that step was done again at Stoppering and all nine vials were finished (132.2 s
  against 128.7 s with nothing unplugged). Now vial 2 goes to quarantine and the other eight are finished.</figcaption>
</figure>

## The line's state and its modes

The gateway is the line's PackML state machine (Idle, Execute, Held, Stopping, Stopped, Aborted, Resetting) with a unit
mode (Production, Maintenance, Manual). A command goes down as a person's order to each agent
(`control/<agent>`, journaled with who gave it and why) and is answered; each machine's agent (a resource agent
for its module, the transport agent for the planar table) commands its machine's state machine, and inside a
module the skills follow the module's state. States come back up as kept publications
(`resource/<agent>/state`: the machine's state and mode; `line/state`), so the web UI and the gateway read
the latest without asking.

| Command | Taken in | The agents |
| --- | --- | --- |
| start | Idle | the batches admit units again |
| hold, unhold | Execute, Held | units and batches paused (a unit finishes the step it runs) and resumed |
| stop | Idle, Execute, Held | no unit admitted; the ones on the line finish; then every machine stopped (a module's Stopping procedure, the table's legs ended) |
| abort | any (in Aborted: once more) | at once, whatever runs: units and batches paused, every machine aborted |
| reset | Stopped, Aborted | Resetting: every machine brought to Execute; from Aborted the units that were on the line go to quarantine; then Idle |
| mode | Stopped, Aborted | every machine stopped and put in the mode (the module's `SetMode`), the line where it was |

**An ordered abort:** each module is aborted under the session that runs its skill. Each shuttle ends the
straight move it is in and nobody is sent on, and only a person's reset clears it. It is not a safety function:
the emergency stop is.

**One command at a time, but abort:** a command waits for the one under way; abort is taken at once, and
neither the gateway nor an agent clears it with a reset, stop or mode change that was under way. **The stop is
strict:** the line is Stopped only once every machine shows Stopped; a machine that refuses (a module already
Aborted by a fault is not cleared by the stop), aborts, or does not show Stopped within 10 s of its answer
aborts the line, and the journal says which and why; a machine taken out of the line is its operator's and
left as it is. **Started again,** the gateway takes up the line as it was left, and an agent started while the
line is Stopped, Aborted or outside Production follows it instead of bringing its module up. **Outside Production** the line is the operators' (cleaning, refilling, reconfiguring, a product change):
start and reset are refused, each resource agent releases its module for an operator to occupy and quotes
Unavailable, and a module refuses a skill not meant for that mode (ErrorID 9 WrongMode). Back in Production,
reset brings the machines to Execute.

### Under the behaviour tree

One orchestrator is in charge of the line at a time, the agents (`mas`) or the lab's behaviour tree (`bt`), switched in the web UI
while the line is Idle or Stopped. The commands and the page stay the same; under `bt` the gateway carries them out at
[bt-controller](index.md) and the order manager, and no agent has to run:

| Command | Under the behaviour tree |
| --- | --- |
| start | A checked order is released. How its machines come up is planned first, then they are brought up; until its units run the line is Starting, and only an abort is taken |
| hold, unhold | The units finish the step they run and wait; go on |
| stop | No more units; the ones on the line finish. The order ends with those it has, and is not fulfilled if that is fewer than ordered. The machines stay as they are |
| abort | At once: no further step is begun. **A step that a module has begun goes on to its end.** An order that is still being prepared is called off too |
| reset | bt-controller back to Idle, for the next order |
| mode | Refused: the unit mode is the agents' to change |

The machines on the page are then those in the state store, what the scheduler itself reads, with a check whether each one answers at
the address in its AAS. A simulated module is shown the same way as a real one: which of them runs is a matter of that address.

```powershell
python -m aaspire_mas.gateway --http 8096 --orchestrator bt --controller http://localhost:8090 --orders http://localhost:8098 --store http://localhost:7878 --aas http://localhost:8081
```

### Faults, service and stock

**Faults while the line runs** are obstacles the agents work around rather than stops: a module out of
Execute quotes Unavailable and the units plan without it (another module with the same skill takes over), a
step that ended Failed is planned again elsewhere, a shuttle out of service stays where it is and the others route round
it (its unit goes to quarantine). A shuttle whose vial was given up goes to a waiting place and takes no other
until a person has cleared it and says so (*Back in service*). Which faults should abort the line is still to be decided.

**A step cut off** was begun and nobody saw how it ended: the module was lost or aborted in the middle of it, its agent
crashed, or the result never came. It is not done again, at that module or another, because the stopper may be half in or the
vial half full. The vial goes to quarantine. Its shuttle stays at the dock until the module says that none of its skills runs any more;
if the module cannot be reached, until a person says *Back in service*. A module's agent that is started again after a crash
reads from its last state that a step was cut off, and takes no new one until its module is at rest.

**Each module is occupied by its agent** while the agents run the line, also between two steps, so nobody else commands it
meanwhile. It is let go when its agent stops, is paused or is taken out, outside Production, and when the behaviour tree is put in
charge. (`--executor opcua-step` occupies it for each step alone.)

**A shuttle taken off for maintenance** goes to the line's service point (a coordinate of the line's AAS that means
`ServicePoint`; the layout keeps the free place nearest to it clear). On the order `to service` (`POST /line/shuttle` with
`"to": "service"`) a shuttle that carries a vial finishes that vial first and is given no other; at the place it is out of
service, the others drive round it, and a person can lift it off. Put back on the table, it takes work again after `back in
service`. One stands there at a time; the next waits until it is taken off.

**Stock:** what a module uses up or fills is counted by its resource agent (`--stock`, a file per line;
the lab's is deploy `aas/stock.yaml`): a supply that runs out (the stoppers, the caps, the doses, the
infeed robot's nest) or a collection that fills (the outfeed robot's nest), one unit per run that ended
well. At its low mark the agent publishes `StockLow`, a call to refill it or take it away; empty or full,
the module quotes Unavailable for those skills, so units wait or go to another module and the line goes on.
A person refills, empties or changes it (capacity, low mark, nest; a capacity of 0 never runs out, for a
showcase) from the web UI through the gateway (`POST /line/stock`), and units plan again. A robot's nest (25
places, for big or small vials, prefilled syringes or cartridges) is counted slot by slot: the next slot goes
to the robot module's skill, and the robot program finds it from slot 1 and the nest's pitch.

**A vial that does not pass:** when an inspection's result says so, the unit drops its remaining steps and asks for the
capability `Rejecting` as it asks for any other. The rejecting module offers it, so the table takes the vial there and the
robot puts it in a bin. The unit's AAS says NOK and links to the inspection's image; the order goes on without a
replacement. With no module to take it, the vial goes to the Outfeed as NOK. To see this happen, the inspection module
has the skills `FailNext` and `FailEvery` (every nth vial, 0 for none). No agent chooses them; a person calls them
over the module's OPC UA, or through the gateway while the agents hold the module (`POST /line/skill`). The result marks such a vial
as forced. The lab's inspection takes a real image and simulates the verdict: OK, unless one of these two skills made it NOK.
In simulation, `--reject-every N` does the same.

```powershell
python -m aaspire_mas.gateway --connect tcp/localhost:7447 --http 8096
curl.exe http://localhost:8096/line                                         # state, mode, machines, last commands
curl.exe -X POST http://localhost:8096/line/command -H "Content-Type: application/json" -d '{\"command\": \"stop\", \"by\": \"me\", \"why\": \"BCO\"}'
curl.exe -X POST http://localhost:8096/line/stock -H "Content-Type: application/json" -d '{\"agent\": \"stopperingmodule\", \"action\": \"refill\", \"arguments\": {\"count\": 7}, \"by\": \"me\", \"why\": \"a new bag\"}'
curl.exe -X POST http://localhost:8096/line/skill -H "Content-Type: application/json" -d '{\"agent\": \"inspectionmodule\", \"skill\": \"FailNext\", \"arguments\": {}, \"by\": \"me\", \"why\": \"showcase\"}'
```

### Who may give orders

Started with `--keys <file>`, the gateway takes an order only with a person's key, and journals it in the name the key was made
for. Reading needs no key, and neither does an abort (journaled as *not logged in*). Without `--keys` anybody who reaches the port can
give orders. In the lab stack the file is `aas/keys/keys.json`, used when `LINE_KEYS=/keys/keys.json` is set.

```powershell
python -m aaspire_mas.keys keys.json add anna          # prints the key once; the file keeps only its hash
python -m aaspire_mas.gateway --connect tcp/localhost:7447 --keys keys.json
curl.exe -X POST http://localhost:8096/line/command -H "Authorization: Bearer <key>" -H "Content-Type: application/json" -d '{\"command\": \"hold\", \"why\": \"a look\"}'
```

The web UI asks for the key beside the line's commands. The login covers this interface only: the key travels unencrypted over HTTP, and
whoever reaches the Zenoh router or the order agent's port 8095 needs no key.

## On the planar table

The planned line (`aaspire_mas.baby.planned_line`) runs the same negotiation on the lab's planar table: the
product agents choose the module of their next step from the resource agents' quotes and book it by priority, and a
transport agent has the table route every unit's shuttle at once (the [planar controller](planar-controller.md)'s
planner), on Planar Motor's controller or its simulator. One resource agent per module holds its module while
it is ready and runs its skills over OPC UA. Each unit has a minimal AAS of its own, derived from its product
type and referring to its batch, written from the agents' journal. The repository's README has the commands
and the benchmark (`planned_bench`).

### Docks and the waiting area

The agents of an AAS server's line run on the planar table with
`python -m aaspire_mas --aas <server> --table auto` (`--driver pmc` on Planar Motor's controller; without it,
the simulated table). With `--table auto` nobody draws where the shuttles stop: the agents make the table's
route layout from the modules' AASs, in about a second.

<figure markdown="span">
  [![The lab's table from above with its four modules, a dock in front of each, the Infeed's queue and two waiting
  places](../figures/agents-docks.svg){ width="520" }](../figures/agents-docks.svg)
  <figcaption>The layout made for the lab's modules on 22 December 2026, when the Infeed still had a queue of its own; since
  24 December those places are waiting places like the others.</figcaption>
</figure>

- **Docks** are the points where the modules work on the product, the shuttle turned towards the module. Where a
  robot's point is not on the table, the end is where the line's AAS has its Infeed or Outfeed. No shuttle drives over
  another module's dock, so a module can close the one beside it in. Of the two, the one that was there first is served;
  the other is not, and the agents say why.
- **The waiting places** are shared: any shuttle stands on any of them, a full one while its next module is taken, an
  empty one until it is loaded, and they leave in any order. They are chosen so that a shuttle gets from every dock to
  every other, and away from every waiting place, while shuttles stand on all the rest. The Infeed gets a queue of its own only where there is no room for enough of them.
  In simulation, 3 of 50 random lines (five modules, 2 to 6 shuttles) got stuck this way, against 17 with a queue for every shuttle.
- **The next shuttle waits beside its dock:** each dock has a ready place, the waiting place its shuttle gets in from
  soonest. The first shuttle for a module stands there, already turned as the dock wants it, and drives in as the one before
  leaves; the others wait further off. With 5 and 6 shuttles a batch of 12 vials takes 18 s less this way (of some 240 s, in simulation).
- **What falls short is said in words:** "from Infeed to any module a shuttle waits until Stoppering is free", or
  "Capping is not served: its point is not on the table".
- **A module at a new place** gets its dock while the line runs: the steps at the docks end, the shuttles stop for a
  moment, and all go on in the new layout. The module itself waits for a person's reset, as above.

To see the layout for the modules as they stand now (reads only; exit code 0: nothing to remark):

```powershell
python -m aaspire_mas.line.table --aas http://localhost:8081 --shuttles 3
```

It is a good start, not the best there is: it knows neither the product's sequence nor the traffic. In simulation nine
vials took 130.1 s on the layout of 22 December, against 128.7 s on the one drawn by hand for the same places. A layout drawn by hand
can still be named (`--table lab`).
