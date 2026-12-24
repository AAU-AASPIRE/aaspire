# Registration service

<span class="pillar integration">Integration</span> `modreg serve`: takes a module's AASs from
its AASX file, checks them against the resource ontology, publishes them with their pictures and CAD on the AAS server, and finds new
modules on the network by itself. A package of
[aaspire-tools](https://github.com/AAU-AASPIRE/aaspire-tools).

<figure markdown="span">
  [![A new module announcing its OPC UA server and serving its AASX file; the service's five steps
  from Discover to Publish; the AAS server and those who read it](../figures/registration.png)](../figures/registration.png)
  <figcaption>A module is found (1), its AASX file fetched from beside FORTE (2) and read (3), the AASs
  checked against ARSO (4) and published (5). An AASX file can also be sent by hand.</figcaption>
</figure>

## What it does

1. **Discover** (`--discover`): FORTE announces its OPC UA server by mDNS when it starts; the service
   notices a server it does not know.
2. **Fetch** the module's AASX file from beside FORTE (`http://<module>:8088/<Module>.aasx`): its AAS and
   its components' AASs, with every file they name. Or one arrives by hand: `POST /packages`, or
   `modreg register`.
3. **Read** the AASs and their files. A profile (`POST /profiles`: the values of an aas-model type, as JSON)
   is built into its AAS instead.
4. **Check** against ARSO, closed: a broken restriction refuses the module; `--strict` also refuses
   what the ontology does not describe.
5. **Publish** to the AAS server, with the offered capabilities derived from the skills, and with the
   pictures and CAD files. An AAS registered again unchanged is not published again, and a file the server
   has is not sent again.

## The AASX file

AASX is the exchange format of the AAS (IDTA 01005): one ZIP file with the AASs as XML and every file they
name. The AASX Package Explorer and BaSyx open it too. `modreg package` makes a module's from its spec:

- the AAS of the module and of each of its components;
- each one's picture, as the thumbnail of its shell;
- its 3D models, in the submodel *Provision of 3D Models* (IDTA 02026): a light glTF file to look at in the
  browser, and the CAD as STEP where there is one. Each says what it is good for.

The pictures and models come from a folder of CAD files (`AASPIRE_CAD`). The lab's own is not public; without
one, an AAS gets a drawing as its picture and no models. An AAS server takes files of a few megabytes only when its
upload limit allows it: the [server stack](../deployment/deploy.md) sets 128 MB.

**Where it stands.** The lab's registration (`register.py` in the
[deploy](https://github.com/AAU-AASPIRE/deploy) repository) also reads the network switch: each port belongs to a
place at the table, so the port a module is plugged into gives its AAS the module's coordinates.

A module is known by its asset. Unplugged, its AAS stays on the server, marked as disconnected; plugged in
at another place, it is the same AAS with the new place. What the agents do meanwhile is on
[Line agents](../execution/agents.md#a-module-unplugged-and-plugged-in-again).

The service keeps what was registered, its AAS and the integrator's record in its store folder (`--store`,
`registry/` by default).

## Its endpoints

| Endpoint | For |
| --- | --- |
| `POST /packages` | Registering a module from its AASX file; `?check=1` only checks |
| `POST /profiles`, `GET /profiles`, `GET /profiles/<id>[/profile\|/aas\|/registration]`, `DELETE /profiles/<id>` | Registering, reading and removing a resource |
| `POST /check/<module>` | The Skill Editor: is this skill buildable on this module? |
| `POST /plan/<module>` | The Skill Editor and the Planner's Match and plan: plan a skill for a requirement ([modplan](../planning/modplan.md)); written, the offered capabilities derived anew |
| `POST /match` | The Planner: which resources offer what a step requires, with the one matcher the agents and the plan check use (`modreg.match`) |
| `POST /capabilities/<module>` | The offered capabilities derived from the skills |
| `POST /process/<product>` | The Planner and the Configurator: the product's process AAS on a line, from the bindings, with the plan check's result |
| `GET /build/<id>`, `PUT /build/<id>` | The integrator's record of what was built |
| `GET /discovered`, `GET /health` | What discovery found; whether it runs |

## Use it

From the workspace folder, with the [server stack](../deployment/deploy.md) running:

```powershell
python -m pip install -e aaspire-tools
python -m modreg serve --ontology ontologies/ARSO --basyx http://localhost:8081 --discover   # on :8090
python -m modreg register <module-spec.yaml> --service http://localhost:8090 --check   # only check
python -m modreg register <module-spec.yaml> --service http://localhost:8090           # register
python -m modsync pull --host <module host> --register http://localhost:8090         # what runs on a module
```

`register` takes an AASX file, a profile (`.json`) or a module spec; `--target` picks the spec's target. `--register`
also works with `modsync describe`, `push` and `watch`: a module is then registered whenever it comes
online or changes.

!!! warning "A shared AAS server"
    If your organization runs a shared AAS server with live shells, an AAS with the same ids
    overwrites them. Try things on the [stack on your own PC](../deployment/deploy.md) first, and
    publish to a shared server only when its owners agree.

Read further: [the AAS models](../reference/aas-models.md).
