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
| **Planner** | A product's recipe (its Production Sequence) as a graph, also in BPMN; each step's required capability matched against the resources' offered capabilities; a step bound to a resource, a skill and its inputs. Saving has the registration service write the process AAS | `src/pages/modules/ProcessSequence`, `ProcessSequenceBpmn` |
| **Skill Editor** | A module's composite skill as a flow of its components' primitives: sequences, parallel blocks, decisions; values within the primitives' limits; a new skill from an existing one. It asks the registration service to check a skill and to plan one, and saves it to the Skills submodel as `Described` | `ProcessSequence/skills` |
| **Configurator** | Products assembled from their parts; a line laid out on its transport's grid (read from the transport's AAS, e.g. a planar table's); the shuttles' routing kept in the line's AAS; a process AAS written for a product on the line | `src/pages/modules/Configurator` |
| **Production** | One module with a sidebar for running the line. *Live*: the planar table from above with its shuttles and products, the modules round it at their places (a robot module drawn as its robot), their coordinate frames, and the line's controls from its gateway: the commands (Start, Hold, Unhold, Stop, Abort, Reset, each asked why) enabled as the line takes them, the unit mode (Production, Maintenance, Manual; changed while the line is Stopped or Aborted), each machine's state and mode below, and the choice of orchestrator; a stock card with each module's stock (left or free, the call to replenish or take away) and its Refilled, Emptied and settings (capacity, call,
nest, off), each asked why. *Agents* and *BT orchestrator*: what each orchestrator does; Agents live, or [step by step](#the-agents-step-by-step). *Health*: the lab's network as a tree, each module's own service asked for its health. *Configure*: products, the process sequence, the production line, its [simulation](#the-line-simulated), the process AASs and orders. The table comes over MQTT from the planar controller, the agents over Zenoh (WebSockets), the line's state from the gateway (HTTP, port 8096), the modules' health and places from their module services | `src/pages/modules/Production` |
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
| *One vial, two stations* | A shuttle takes a vial to filling and to stoppering: the product agent asks for quotes, books, rides and has its step done, with two resource agents and the transport agent |
| *The negotiation* | Two vials and two stoppering modules: the quotes side by side, and why one is chosen |
| *Inside the agents* | What a product agent, a resource agent and the transport agent each do between two messages, and which value comes from an AAS, from a message or from the agent's own state |

Both cases are recordings of the real agents on simulated modules, not made-up messages. To record them again after a
change to the agents, run `python -m aaspire_mas.line.story --out story.json` (in
[aaspire-mas](../execution/agents.md)) and put the file in the web UI as `Production/story/recording.json`.

## The line, simulated

*Production, Simulation* runs a line that is only on the page, as a discrete event simulation in the browser. Nothing
there reaches the real line.

| Part | Does |
| --- | --- |
| The table in 3D | Modules are dragged from the catalogue to the places round the table, moved and taken off; a batch is played with its shuttles, robots and messages |
| *From the AASs* | Reads the line from the AAS server: its modules at their places, and its shuttles |
| *Result*, *Compare* | Vials an hour, the time of the batch, what each module and shuttle waited for; lines side by side on the same random times |
| *Find the best* | Tries many lines and keeps the best by the measure chosen |
| Check on the agents | Runs the same line on the agents' own code, through the gateway (`POST /simulate/check`); refused while there are units on the line |

The agents are simplified to their messages and the time these take. On the lines tried, the simulation was 3 to 4 %
off the agents on average and 12 % at most, so a line it finds is checked on the agents before it is built.

The models of the table, the modules and the robots are not in the public repository: put them in
`aas-web-ui/public/line-parts/` before the build. Without them the page draws plain shapes.

## Pictures of the things

Modules, robots, products, shuttles and the table have a picture each, the same in every app. The web UI has them built
in; `modreg pictures` also stores them on the AAS server as the AASs' default thumbnails, so BaSyx's own views show
them:

```powershell
python -m modreg pictures --basyx http://localhost:8081 --say   # only say what would be sent
python -m modreg pictures --basyx http://localhost:8081         # send those that are missing (--again: all)
```

The registration service keeps an AAS's thumbnail when it registers the AAS again.

## Running it

The server stack starts the web UI as an image, on `http://localhost:3000`, beside the AAS server
([Deployment](../deployment/deploy.md)). The Planner and the Skill Editor need the registration
service's address (`modreg serve`, port 8090), set in the Process Sequence editor.

To work on the apps themselves, the repository's own README and AGENTS.md describe the tooling
(Node 24, pnpm) and the checks (eslint, vitest, vue-tsc).

Read further: [authoring skills](../reference/skill-authoring.md)
(the Skill Editor and the Planner), [locations and the table's layout](../reference/locations-and-layout.md)
(where things are on a line).
