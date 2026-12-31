# Web UI

<span class="pillar interfaces">Interfaces</span> `basyx-aas-web-ui`: the Eclipse BaSyx AAS web UI
with AASPIRE's apps beside BaSyx's own views of the AASs: the Planner, the Skill Editor, the
Configurator and Production, the operators' view of the line; the HMI to come. Every app works on
the AASs on the server, so whatever you do in an app is visible to every other tool. Vue and TypeScript. Repository
[basyx-aas-web-ui](https://github.com/AAU-AASPIRE/basyx-aas-web-ui).

<figure markdown="span">
  [![The four apps on top, and what they read and write below: the AAS server with the product, process
  and resource AASs, the registration service and modsync](../figures/web-ui.png)](../figures/web-ui.png)
  <figcaption>The apps work on the AASs on the server; the registration service checks, plans and writes
  process AASs for them; modsync builds what the Skill Editor saved.</figcaption>
</figure>

## The apps

| App | Does | Where in the code |
| --- | --- | --- |
| **Planner** | A product's recipe (its Production Sequence) as a graph, under *Production, Process sequence*; each step's required capability matched against the resources' offered capabilities; a step bound to a resource, a skill and its inputs. Saving has the registration service write the process AAS | `src/pages/modules/Production/process` |
| **Skill Editor** | A module's composite skill as a flow of its components' primitives, also in BPMN: sequences, parallel blocks, decisions; values within the primitives' limits; a new skill from an existing one. It asks the registration service to check a skill and to plan one, and saves it to the Skills submodel as `Described` | `Production/process/skills`, `Production/process/bpmn` |
| **Configurator** | Under *Production, Configure*: products assembled from their parts; a line laid out on its transport's grid (read from the transport's AAS, e.g. a planar table's); the shuttles' routing kept in the line's AAS; a process AAS written for a product on the line | `Production/configure` |
| **Production** | One module with a sidebar for running the line. *Live and simulation*: one page with a switch, for [a line that is simulated](#the-line-simulated) or [the real line in 3D](#the-line-live) as its own data has it (or drawn from above, *Plan*), with the cycle time, the vials made, the slowest step and what needs a look, and the last steps of every module; nothing can be moved here, and a click on a module, robot or shuttle opens a window with how it is. Over it the line's controls from its gateway: the commands (Start, Hold, Unhold, Stop, Abort, Reset, each asked why) enabled as the line takes them, the unit mode (Production, Maintenance, Manual; changed while the line is Stopped or Aborted), and the choice of orchestrator (under the [behaviour tree](../execution/agents.md#under-the-behaviour-tree) *Start* asks which checked order, and there is no unit mode); beside it the modules, the shuttles and a stock card with each module's stock (left or free, the call to replenish or take away) and its Refilled, Emptied and settings (capacity, call,
nest, off), each asked why. *Agents* and *BT orchestrator*: what each orchestrator does; Agents live, or [step by step](#the-agents-step-by-step). *Health*: the lab's network as a tree, each module's own service asked for its health, for the work on the modules' computers. *Orders*: the orders and the queue, and the chosen one with its commands (release, hold, abort), units and history. *Configure*: products, the process sequence, the production line with its saved layouts, the process AASs, and *New order*: a product on a layout of the line, for the BT controller or the agents, with its quantity, sampling, goal and due date; the page says whether the product's process is there already for these modules or will be planned. The table comes over MQTT from the planar controller, the agents over Zenoh (WebSockets), the line's state from the gateway (HTTP, port 8096), the modules' health and places from their module services | `src/pages/modules/Production` |
| **HMI** (to come) | The modules operated from their AAS, as the Python HMI does today with [modlink](../integration/modlink.md) | |

Every change is a draft until it is reviewed and saved; existing AASs are read again and compared
before they are written, and only what changed is saved.

## The agents, step by step

Under *Production, Agents*, the page shows the running line's agents (*Live*) or a small case taken slowly (*Step by
step*): what each agent sends over Zenoh, what is in the message, and where its values come from.

<figure markdown="span">
  [![The agents above, joined by Zenoh; the table with the modules and two shuttles below them; beside it vial 2's
  choice between the two stoppering modules, as bars of travel, waiting and the step](../figures/web-ui-agents.png)](../figures/web-ui-agents.png)
  <figcaption>The negotiation, step 10 of 11: the near stoppering module is busy and still finishes first, so vial 2
  waits for it.</figcaption>
</figure>

| Part | Shows |
| --- | --- |
| *One vial, two modules* | A shuttle takes a vial to filling and to stoppering: the product agent asks for quotes, books, rides and has its step done, with two resource agents and the transport agent |
| *The negotiation* | Two vials and two stoppering modules: the quotes side by side, and why one is chosen |
| *Inside the agents* | What a product agent, a resource agent and the transport agent each do between two messages, and which value comes from an AAS, from a message or from the agent's own state |

Both cases are recordings of the real agents on simulated modules, not made-up messages. To record them again after a
change to the agents, run `python -m aaspire_mas.line.story --out story.json` (in
[aaspire-mas](../execution/agents.md)) and put the file in the web UI as `Production/story/recording.json`.

## The line, live

*Production, Live and simulation* is one view of the line. A switch at the top changes the tools round it, between *Live* and *Simulation*: it keeps
the picture where it was, and a simulation that runs. *Live* only shows. A click on a module or a robot, in the picture or in the
list, opens a window over the picture with its state, its running step, how long its steps take, what it measures, and its health
(program, skills, ports, containers, computer). Several can be open, and are moved by their heads. A shuttle's window has its state,
its product and where it stands.

The cycle time is the middle one of the times between the last few vials out of the last module that is seen, so a pause between two
batches does not count. It needs the simulation service, which follows the modules over OPC UA; without it the states come from the
modules' own services every 3 s, and no times are shown. *Simulate this line* takes the line over to the simulation, its modules
following the real ones.

## The line, simulated

*Simulation*, on the same page, runs a line that is only on the page, in simulated time. It can also
[follow the real line](#from-the-simulation-to-the-real-line), or have real modules in it.

The line is run by its agents, by the lab's scheduler and behaviour trees, or by a simplified central controller (*Run by*).
Three engines do this, and the page says which one a result comes from:

- **The real agents:** the code that runs the line ([aaspire-mas](../execution/agents.md)) with the planar controller's own
  layout and planner, on a simulated table with simulated modules. The simulation service does this
  (`python -m aaspire_mas.simulation --http 8097`), a batch of 12 vials in some 5 to 10 s of computing.
- **The real scheduler:** the lab's own [bt-controller](../execution/index.md) with its scheduler, behaviour trees and
  journal, on the lab's AASs with the line changed as on the page, and on the same simulated table and step times as the
  agents. A service of its own does this (`python -m modsim` in aaspire-tools, port 8099), a batch of 12 vials in one to two
  minutes of computing.
- **The quick model:** a simplified model in the browser, thousandths of a second a run. It is shown until the real
  control's runs arrive, and when its service is not there. It knows the agents and a simplified central controller; for the
  scheduler, that controller is a rough estimate.

Opening the page runs nothing: it shows the line as it stands. *Run 10 batches* runs it, and *Stop* ends the runs. A change of the
line puts its result away until the button is pressed again; with the quick model chosen, each change is run at once. The picture is
drawn only while something in it moves, so a page left open costs next to nothing.

One bar over the page holds the three choices that every run and result below follows: what *the line is* (*Simulation*, or *Mixed*
with real modules), who it is *run by*, and what it is *computed by* (the real code or the quick model).

| Part | Does |
| --- | --- |
| *Parameters* | All that can be set, in one place under the picture. Each module in a row: its place, what it is in a live run, its time per vial and spread, its faults. Then the product, whose steps the vials get (or steps ticked by hand), the batch, the table and robots (speed, acceleration, what each move adds, loading), and the agents' ways (choice of module, who goes first, look-ahead, how long messages take). Where a real module was seen to take another time, or a real shuttle to go at another speed, that measured value is offered |
| The table in 3D | Modules are dragged from the catalogue to the places round the table, moved and taken off; a batch is played with its shuttles, robots and messages. *Lab* or *Isolator* over the picture: the line as it stands in the lab, or the same line in stainless steel in a gloveless isolator with rapid transfer ports; only the look changes |
| *Run live* | The agents run the line while it is watched, at 1/4 to 16 times the real speed. Meanwhile modules are dragged off the table (unplugged) and onto a place (plugged in again, or a new one); one that was plugged in starts up, waits for a person's *Reset*, homes and joins. The agents find out by themselves and plan again |
| Full screen | Only the picture and its player |
| *From the AASs* | Reads the line from the AAS server: its modules at their places, and its shuttles. The product stays |
| *Result* | From ten batches: vials an hour, the time of the batch, what each module and vial waited for, what the agents decided (plans made, bookings given up or missed), and vials given up or batches that got stuck, with the reason |
| *Compare* | Lines side by side on the same random times, each under its own real control; all on the quick model where one of them can only run there. Lines kept on an earlier visit are run again with a button |
| *Find the best* | Tries many lines on the quick model, then runs the best on the real agents or the real scheduler and orders them by that; those that got stuck there are left out |

On the lab's line the agents' runs take 300 s for the batch that took 302 s on the real table on 22 December 2026 with
the same step times. One number, 0.1 s added to each move, was fitted to that run, so it is not an independent test.
Simulated time stands still while the agents compute; the time they think and the time messages take are drawn from
what was measured. For the scheduler it stands still too, but a new schedule is taken only once the time its solver took has
passed on the line, and a call takes as long as measured in the lab. A batch that took 70.6 s in the lab's stack on
24 December 2026 (6 vials, 6 shuttles) takes 72.4 s there. The simplified central controller is in the quick model only.

What the scheduler does not run yet: a vial without one of the four steps (the lab's process has them all), and modules with
faults (it leaves the vial on its shuttle for an operator, and no operator is simulated). The page then says so. Under every
control the shuttles stay levitated at the docks. Under the scheduler a rejected vial leaves at the rejecting module, as in the
lab; under the agents at the rejecting module's place. As the solver's computing time counts on the line, a busy computer makes the
scheduler's batches somewhat longer.

### What the products are packed in, and who refills

A line makes one or two packagings: big vials, small vials, cartridges or syringes (*Parameters*). Each has its own nest, holder on the
shuttle and shape under the heads. The first is in the nests beside the two robots, a second one in S1 and S3, and the shuttles take turns.
The packaging is a picture only: no time of the run depends on it. In *Live* it is that of the product the line says it makes.

With *A full module holds* above 0 the modules run out, and whoever refills them (the operator or the mobile robot of the
line) walks to the module, stands there as long as the refill takes and goes back. When they come and how long they take is the
run's; the way they walk is only drawn.

### From the simulation to the real line

The same view goes from a line that is only a model to one with real modules in it, a step at a time:

| Step | What comes from where | What goes to the real line |
| --- | --- | --- |
| Simulation | Everything is simulated | Nothing |
| Digital shadow (*Live*) | The real line in the picture: the modules where their AASs place them, their PackML state, running skill and sensor values over OPC UA, the shuttles' poses from the planar controller over MQTT | Nothing |
| A live run with shadows | A simulated batch. A module that follows a real one is ready only while the real one is in Execute, is unplugged when that is, and takes as long as its steps were last seen to take (from three on) | Nothing |
| A live run with real modules | The same, and a module set to be the real one runs each step itself, without a vial | It is occupied, reset, and its skill is started: **its axis moves** |

Each module is chosen for by itself (*Parameters*, *In a live run it is*), so real modules run beside ones that are not
built yet. *Mixed* has every module follow the real one at its place, as far as one answers. *Simulate this line* in *Live* makes a line of the real modules that answer; the others are
simulated only. With real modules in it a run keeps to the real time.

The simulation service follows the real modules when it is started with `--aas <AAS server>`; it then reads and subscribes
only. It may run them only with `--commands` too. Even then a real module waits for *Reset* on the page, which asks
whether somebody stands at it, and it is released when the run ends. The shuttles and the robots of a run are always simulated.

One service follows the modules for everybody who looks: the simulation service with `--aas <AAS server> --mqtt <broker>`. It keeps
the last word on every module on the broker, so a page that opens knows the line at once, and the modules carry one connection however many
pages are open:

| Topic | What | When |
| --- | --- | --- |
| `aaspire/<line>/module/<AAS>` | State, running skill, sensor values, whether it answers | On a change, at most 20 times a second; every 5 s in any case |
| `aaspire/<line>/module/<AAS>/steps` | Its last steps | With each step |
| `aaspire/<line>/module/<AAS>/motion` | Its axis | While it moves |

An empty message on a topic takes a module off the line. Where nobody publishes these, the page asks the service itself (the WebSocket
`/simulate/shadow`), as before.

The digital shadow shows where things were a moment ago, by the clocks of those who measured it, so an uneven network does not
show. How long ago is written below the picture. The page finds it from how long the values made it wait in the last 20 s: 0.12 s at
least, 1 s at most, and one stall alone does not count. With every program on one PC it was 0.3 to 0.6 s. Sent as
fast as they are read, and only while something moves:

| What | Measured by | How often | Way to the page |
| --- | --- | --- | --- |
| Shuttles | The PMC | 50 times a second | The planar controller, MQTT `aaspire/<line>/table/motion`, in batches of a tenth of a second |
| Robots' joints | The KUKA controller (`$AXIS_ACT`) | Every 50 ms at best (not yet timed on a robot) | The robot modules (`modpy serve --motion`), MQTT `aaspire/<line>/robot/<Module>/motion` |
| The modules' axes | Nothing: FORTE counts the way from the speed it drives at, between the home switch and the next | 4 to 5 times a second, exact in between as the speed is constant | OPC UA with the controller's own time on each value, then the service, MQTT `aaspire/<line>/module/<AAS>/motion` |

A robot that does not tell its joints, such as a simulated one, is drawn going through its module's program (open, pick, close, place,
open, home) in the time its steps take. Where its module tells its gripper (`Gripper/Closed`), it takes and lets go when that does, and
waits for it at the vial and where the vial goes. Its window says that the way between is calculated, not measured.

What a shadow does not tell: what is in a vial, and anything a module has no sensor for. What the
picture has not heard of (a module out of reach, a table whose controller is quiet) it says instead of showing it as it was.

The browser finds the services on the AAS server's host at ports 8097 (agents) and 8099 (scheduler); `production.simulator`
and `production.scheduler` in its local storage set other addresses.

The models of the table, the modules and the robots are not in the public repository: put them in
`aas-web-ui/public/line-parts/` before the build. Without them the page draws plain shapes.

## Pictures of the things

Modules, robots, products, shuttles and the table have a picture each. The apps have drawings built in. On the AAS
server each AAS has its picture as the shell's thumbnail, and its 3D models in the submodel *Provision of 3D Models*,
which the AAS viewer shows and turns. An AAS gets them when it is published or
[registered](../integration/registration.md#the-aasx-file). `modreg pictures` gives them to the AASs that are on a
server already:

```powershell
python -m modreg pictures --basyx http://localhost:8081 --say   # only say what would be sent
python -m modreg pictures --basyx http://localhost:8081         # send those that are missing (--again: all)
```

The registration service keeps an AAS's thumbnail and models when it registers the AAS again without them.

## Running it

The server stack starts the web UI as an image, on `http://localhost:3000`, beside the AAS server
([Deployment](../deployment/deploy.md)). The Planner and the Skill Editor need the registration
service's address (`modreg serve`, port 8090), set in the Process Sequence editor.

To work on the apps themselves, the repository's own README and AGENTS.md describe the tooling
(Node 24, pnpm) and the checks (eslint, vitest, vue-tsc).

Read further: [authoring skills](../reference/skill-authoring.md)
(the Skill Editor and the Planner), [locations and the table's layout](../reference/locations-and-layout.md)
(where things are on a line).
