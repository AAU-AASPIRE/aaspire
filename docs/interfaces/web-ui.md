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
| **Production** | One module with a sidebar for running the line. *Live*: the planar table from above with its shuttles and products, the modules round it at their places (a robot module drawn as its robot), their coordinate frames, and the line's controls from its gateway: the commands (Start, Hold, Unhold, Stop, Abort, Reset, each asked why) enabled as the line takes them, the unit mode (Production, Maintenance, Manual; changed while the line is Stopped or Aborted), each machine's state and mode below, and the choice of orchestrator; a stock card with each module's stock
(left or free, the call to replenish or take away) and its Refilled, Emptied and settings (capacity, call,
nest, off), each asked why. *Agents* and *BT orchestrator*: what each orchestrator does. *Health*: the lab's network as a tree, each module's own service asked for its health. *Configure*: products, the process sequence, the production line, the process AASs and orders. The table comes over MQTT from the planar controller, the agents over Zenoh (WebSockets), the line's state from the gateway (HTTP, port 8096), the modules' health and places from their module services | `src/pages/modules/Production` |
| **HMI** (to come) | The modules operated from their AAS, as the Python HMI does today with [modlink](../integration/modlink.md) | |

Every change is a draft until it is reviewed and saved; existing AASs are read again and compared
before they are written, and only what changed is saved.

## Running it

The server stack starts the web UI as an image, on `http://localhost:3000`, beside the AAS server
([Deployment](../deployment/deploy.md)). The Planner and the Skill Editor need the registration
service's address (`modreg serve`, port 8090), set in the Process Sequence editor.

To work on the apps themselves, the repository's own README and AGENTS.md describe the tooling
(Node 24, pnpm) and the checks (eslint, vitest, vue-tsc).

Read further: [authoring skills](../reference/skill-authoring.md)
(the Skill Editor and the Planner), [locations and the table's layout](../reference/locations-and-layout.md)
(where things are on a line).
