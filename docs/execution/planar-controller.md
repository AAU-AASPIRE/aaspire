# Planar controller

<span class="pillar execution">Execution</span> How to bring a machine with its own controller into
the line: wrap it so that it offers the same interface as every IEC 61499 module (occupation, PackML
states, skills over OPC UA) and give it an AAS. The orchestrators then treat it as one more module.
`planar-controller` does this for a Planar Motor table, offering the table and each shuttle as
modules; follow the same pattern for a robot, a conveyor or any other machine. Python in Docker.
Repository [planar-controller](https://github.com/AAU-AASPIRE/planar-controller).

<figure markdown="span">
  [![The table with its xbots on a grid of flyways, the controller and its modules over OPC UA, and its
  clients: the agents, the Configurator, any OPC UA client](../figures/planar-controller.png)](../figures/planar-controller.png)
  <figcaption>The controller moves every xbot as one plan and offers the table and each shuttle as a
  module with occupation, PackML states and skills.</figcaption>
</figure>

## A shuttle

<figure markdown="span">
  [![A shuttle taken apart: the product, its holder, the mover, its magnets, the table's surface and coils; a shuttle floating and one landed](../figures/shuttle-parts.svg)](../figures/shuttle-parts.svg)
  <figcaption>What a shuttle is made of. The coils in the table lift and move the magnets under it; the shuttle has no motor and no
  battery.</figcaption>
</figure>

## The modules

The table (`PlanarTable`) and one module per xbot (`PlanarShuttle<N>`), in the namespace
`urn:aau:smartproductionlab:planar`:

| Below `/Objects/<Module>` | |
| --- | --- |
| `Occupation/Occupy(Session)`, `Release(Session)`, `Occupied` | the session is an id the client picks |
| `Module/Reset`, `Start`, `Stop`, `Abort`, `Clear` `(Session)`; `State`, `ErrorID` | PackML: Stopped, Resetting, Idle, Execute, Stopping, Aborted |
| `Skills/MoveToPosition/Start(Session, X, Y, Rz)`, `Stop`, `Abort`, `Reset` | shuttles only; millimetres and degrees |
| `Skills/MoveToPosition/State`, `ErrorID`, `Parameters`, `Results` | the skill's state machine is ModLib's |
| `Skills/Land/Start(Session)`, `Skills/Levitate/Start(Session, Z)` | shuttles only; Z in mm, at most 4 on the lab's S3 xbots |
| `Equipment/Xbot/X`, `Y`, `Rz`, `XbotState` | a shuttle's live pose |
| `Equipment/PMC/Connected`, `Columns`, `Rows`, `FlywaySize`, `Holes` | the table's layout as the PMC reports it |

This is the interface to copy for your own wrapper: the same folders, the same methods with a session
id, the same states and the same `[Accepted, ErrorID]` answers. Every method answers at once; an
accepted move ends when the xbot has arrived.

**A module in Execute takes the next call.** A skill can fail and the module stay in Execute, if it can start
again at once. A module that takes no call until it is reset goes to Aborted by itself, with its `ErrorID`, as a
shuttle does whose xbot failed. The planner, the scheduler and the recovery know a module only by its state:
one that says Execute and refuses every start gets the next product too, and fails it.
The table's Reset connects to the PMC, takes mastership and levitates the xbots; its Stop and Abort
reach every shuttle, so one Reset and one Start of the table bring everything up.

Land sets a shuttle down on the table where it stands, so that what it carries rests on what stands under it
there; Levitate lifts it again. Only a shuttle that stands still with no goal is landed or levitated, and a
landed shuttle is given no goal until it is levitated.

All xbots move as one plan, so they pass each other in narrow places, and requests for the same place
are served in the order they came. In line mode, the shuttles follow a routing (lanes, turn spots, an
idle area) that the [Configurator](../interfaces/web-ui.md) keeps in the line's AAS and the controller
reads at every Reset.

## Its AAS and its clients

`modreg profile planar` describes the table and each shuttle as modules, with the table's frame
(Columns, Rows, FlywaySize) and the flyways' coordinates. Each shuttle gets a resource agent that
receives a product, carries it to a module's transfer point and releases it ([line agents](agents.md)).

## Use it

```bash
./install.sh --pmc-ip <PMC address> --autostart      # on a Linux machine that reaches the PMC
docker compose up -d --build                          # or from a clone; settings in .env
PMC_IP=127.0.0.1 AUTOSTART=1 python -m planar         # without Docker, against the PMC's simulator
```

With `MQTT_URL` set, the controller also publishes the table's live state (each shuttle's pose, its module's
and its xbot's state) and, retained, the table's layout as the PMC reports it, for dashboards such as the web
UI's Production module. The controller's own README lists every setting and error id.
