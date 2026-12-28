# The example line: its AASs

23 AASs, the example line's reference models, to copy from when you describe a line of your own: the line, the planar table and its shuttles, the modules
(filling, stoppering, capping and inspection; the robots' modules are not among them),
the components of each module, three products (a 2 mL vial, a prefilled syringe of 1 mL, a
cartridge of 3 mL) and the process of each on the line. A process AAS binds a product's recipe to
the modules: per step the module, the skill and what each of its inputs is handed, each a
reference; the plan check follows every one into the product's and the modules' AASs, and a
process whose Validation says otherwise is refused. Every AAS is an instance of aas-model's types
(`Module`, `Component`, `ProductionSystem`, `Product`, `Process`; aas-model's `docs/lab-aas.md`).
What the submodels are and how they link is in [aas-models.md](aas-models.md).

This file is written by `python cell/examples/describe.py`. The modules' and their components'
AASs are built by `modreg` from the module specs (`cell/modules`), the
table's and the shuttles' from what the planar controller says; the products and the processes are
written out in Python (`cell/examples/products`, `cell/examples/processes`).
`python cell/examples/example_line.py --out <folder> --publish <server>` builds them all and puts
them on an AAS server.

## The line: what it is made of

```
FillingLine
  point Infeed (PlacePoint) at (60, 180, 0) relative to TableBase
  point Outfeed (PickPoint) at (660, 60, 0) relative to TableBase
  LoadingModule (not described yet)
  FillingModule at (120, 960, 0), Yaw -90 relative to TableBase
    skill Filling(Volume = 1.0 mL, InsertPosition = 40.0 mm) → FillWeight [g]
    skill Occupy()
    skill Release()
    skill Reset()
    skill Start()
    skill Stop()
    skill Abort()
    skill Clear()
    skill SetMode(Mode = 1)
    FillingLinearAxis: Home(), MoveAxis(Position = 0.0 mm)
    FillingPump: Dispensing(Volume = 1.0 mL, FlowRate = 1.0 mL/s)
    FillingScale: Tare(), Weigh() → Weight [g]
  StopperingModule at (480, 960, 0), Yaw -90 relative to TableBase
    skill Stoppering()
    skill Occupy()
    skill Release()
    skill Reset()
    skill Start()
    skill Stop()
    skill Abort()
    skill Clear()
    skill SetMode(Mode = 1)
    StopperingLinearAxis: Home(), MoveAxis(Position = 0.0 mm), InsertStopper(Position = 50.0 mm)
    StopperingArm: LoadStopper(), TurnArm(Angle = 0.0 deg, Settle = 1.0 s)
  CappingModule at (1200, 480, 0), Yaw 180 relative to TableBase
    skill Capping()
    skill Occupy()
    skill Release()
    skill Reset()
    skill Start()
    skill Stop()
    skill Abort()
    skill Clear()
    skill SetMode(Mode = 1)
    CappingLinearAxis: Home(), MoveAxis(Position = 0.0 mm)
    CappingCrimper: Crimp(Duration = 1.5 s)
  InspectionModule at (1200, 240, 0), Yaw 180 relative to TableBase
    skill Inspection() → Passed, ImageNo, Forced, InspectionResult
    skill FailNext()
    skill FailEvery(Vials = 0.0)
    skill Occupy()
    skill Release()
    skill Reset()
    skill Start()
    skill Stop()
    skill Abort()
    skill Clear()
    skill SetMode(Mode = 1)
    InspectionSideCamera: CaptureSide() → Passed, ImageNo, Forced, ArmFailure(), SetFailureRate(Vials = 0.0)
  UnloadingModule (not described yet)
  PlanarTable
    skill Occupy()
    skill Release()
    skill Reset()
    skill Start()
    skill Stop()
    skill Abort()
    skill Clear()
    skill SetMode(Mode = 1)
    PlanarShuttle1: MoveToPosition(X = 0.0 mm, Y = 0.0 mm, Rz = 0.0 deg) → ReachedX [mm], ReachedY [mm], ReachedRz [deg], Occupy(), Release(), Reset(), Start(), Stop(), Abort(), Clear(), SetMode(Mode = 1)
    PlanarShuttle2: MoveToPosition(X = 0.0 mm, Y = 0.0 mm, Rz = 0.0 deg) → ReachedX [mm], ReachedY [mm], ReachedRz [deg], Occupy(), Release(), Reset(), Start(), Stop(), Abort(), Clear(), SetMode(Mode = 1)
    PlanarShuttle3: MoveToPosition(X = 0.0 mm, Y = 0.0 mm, Rz = 0.0 deg) → ReachedX [mm], ReachedY [mm], ReachedRz [deg], Occupy(), Release(), Reset(), Start(), Stop(), Abort(), Clear(), SetMode(Mode = 1)
```

| AAS | Kind | Submodels |
| --- | --- | --- |
| `FillingLine` | system | Variables, HierarchicalStructures |
| `PlanarTable` | module | Nameplate, AssetInterfacesDescription, Skills, Variables, Parameters, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `PlanarShuttle1` | module | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `PlanarShuttle2` | module | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `PlanarShuttle3` | module | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `FillingModule` | module/fillingmodule | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, Parameters, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `StopperingModule` | module/stopperingmodule | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, Parameters, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `CappingModule` | module/cappingmodule | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, Parameters, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `InspectionModule` | module/inspectionmodule | Nameplate, AssetInterfacesDescription, Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration, HierarchicalStructures |
| `FillingLinearAxis` | component/linearaxis | Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration |
| `FillingPump` | component/fillingpump | Skills, CapabilityDescription |
| `FillingScale` | component/scale | Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration |
| `StopperingLinearAxis` | component/linearaxis | Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration |
| `StopperingArm` | component/stopperarm | Skills, CapabilityDescription, Variables |
| `CappingLinearAxis` | component/linearaxis | Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration |
| `CappingCrimper` | component/capcrimper | Skills, CapabilityDescription |
| `InspectionSideCamera` | component/camera | Skills, CapabilityDescription, Variables, AssetInterfacesMappingConfiguration |
| `Vial2mL` | product | Nameplate, HierarchicalStructures, ProcessParameters, CapabilityDescription, ProductionSequence |
| `PrefilledSyringe1mL` | product | Nameplate, HierarchicalStructures, ProcessParameters, CapabilityDescription, ProductionSequence |
| `Cartridge3mL` | product | Nameplate, HierarchicalStructures, ProcessParameters, CapabilityDescription, ProductionSequence |
| `Vial2mLOnFillingLine` | process | ProcessInformation, Bindings, Validation |
| `PrefilledSyringe1mLOnFillingLine` | process | ProcessInformation, Bindings, Validation |
| `Cartridge3mLOnFillingLine` | process | ProcessInformation, Bindings, Validation |

## Class diagram: the resources

A line is made of modules and a module of components. What kind of resource an AAS is, is its
asset type; a component's ends in its kind, which every component like it shares (the three
linear axes). A part is found by its asset id.

```mermaid
classDiagram
  direction LR
  class SystemAAS {
    assetType = .../Resource/System
    the line
  }
  class ModuleAAS {
    assetType = .../Resource/Module
    one per module
  }
  class ComponentAAS {
    assetType = .../Resource/Component/<Kind>
    one per component as built in
  }
  class HierarchicalStructures {
    <<IDTA 02011>>
    ArcheType = OneDown
    parts by their asset id
  }
  class Skills {
    <<ARSO, from IDTA 02015>>
  }
  class Skill {
    kind: Primitive or Composite
    SemanticId: what it does
  }
  SystemAAS *-- HierarchicalStructures
  ModuleAAS *-- HierarchicalStructures
  ModuleAAS *-- Skills : its composites
  ComponentAAS *-- Skills : its primitives
  Skills *-- "0..*" Skill
  SystemAAS ..> ModuleAAS : part (asset id)
  ModuleAAS ..> ComponentAAS : part (asset id)
  Skill --> Skill : a step runs it
```

## Class diagram: a module AAS

What the AAS holds: its submodels and their main elements. A component's AAS holds only Skills,
with the same Skill, Command, Operation, Conditions and Completion.

```mermaid
classDiagram
  direction LR
  class ModuleAAS {
    id, idShort
    globalAssetId
    assetType = .../Resource/Module
  }
  class Nameplate {
    <<IDTA 02006>>
    ManufacturerName
    ModelNameOfProduct
  }
  class HierarchicalStructures {
    <<IDTA 02011>>
    ArcheType = OneDown
  }
  class Part {
    <<Entity>>
    idShort
    globalAssetId of its AAS
  }
  class AssetInterfacesDescription {
    <<IDTA 02017>>
  }
  class Interface {
    title
    EndpointMetadata base, security
  }
  class Action {
    title, synchronous
    input, output
    forms href, browse path
    command and skill: supplemental ids
  }
  class InterfaceProperty {
    key, title, type, unit
    observable
    forms href, browse path
  }
  class MappingConfiguration {
    <<IDTA 02027>>
  }
  class Mapping {
    Sources, Sinks
    Transformation
  }
  class CapabilityDescription {
    <<IDTA 02020>>
  }
  class Capability {
    meaning: supplemental id
    role = Offered
  }
  class CapabilityProperty {
    meaning: supplemental id
    value or range, unit
  }
  class Skills {
    <<ARSO>>
    its skills, its own elements
    Errors: name = code
  }
  class Skill {
    semanticId = skill
    supplemental ids: its kind (Primitive,
    Composite or ModuleControl), its type
  }
  class Command {
    Start, Stop, Abort, Reset
    semanticId = skill/Start ...
  }
  class Operation {
    named like the command
    in: Session, parameters
    out: Accepted, ErrorID, results
  }
  class Variable {
    value, unit, limits
    semanticId of its data point
    meaning of a capability property
  }
  class Step {
    Step_0000, ... (the planner's elements)
    NodeId, Kind, Name, Order
    Kind step: Skill, Bindings, Outputs
    parallel, decision: Branches
    decision, conditional: Condition
  }
  class Conditions {
    of a primitive (ARSO 0.16)
    Subjects: the resource itself
    Pre, Invariant, Post: terms
    over its Knowledge and the Start's inputs
  }
  class Duration {
    of a primitive a time ends
    Value | Formula
  }
  class Timeout {
    of a primitive its Postcondition ends
    Value | Formula
  }
  class Variables {
    <<aas-model>>
  }
  class TimeSeries {
    <<State/... or Measurements/..., IDTA 02008>>
    a group of values that change together
    Segment: where its rows are (InfluxDB)
  }
  class Field {
    <<the series' Record>>
    decimal, no value in the AAS
    supplementalSemanticId: what it shows
  }
  class Coordinate {
    <<Variables: Measurements/Coordinates>>
    meaning: ModuleBase, Mount, EndEffector, ProcessingPoint ...
    RelativeTo: another coordinate
    X Y Z mm, Roll Pitch Yaw deg
    XSource ... YawSource: a field
  }

  ModuleAAS *-- Nameplate
  ModuleAAS *-- HierarchicalStructures
  ModuleAAS *-- AssetInterfacesDescription
  ModuleAAS *-- MappingConfiguration
  ModuleAAS *-- CapabilityDescription
  ModuleAAS *-- Skills
  ModuleAAS *-- Variables
  HierarchicalStructures *-- "0..*" Part
  AssetInterfacesDescription *-- "1" Interface
  Interface *-- "0..*" Action
  Interface *-- "0..*" InterfaceProperty
  MappingConfiguration *-- "1..*" Mapping
  CapabilityDescription *-- "1..*" Capability
  Capability *-- "0..*" CapabilityProperty
  Skills *-- "0..*" Skill
  Skill *-- "1..4" Command
  Skill *-- "0..1" Conditions
  Skill *-- "0..1" Duration
  Skill *-- "0..1" Timeout
  Command *-- "1" Operation
  Operation *-- "2..*" Variable
  Command *-- "0..*" Step : Steps
  Variables *-- "1..*" TimeSeries : State, Measurements
  TimeSeries *-- "1..*" Field : Record
  Variables *-- "1..*" Coordinate : Measurements/Coordinates
  Coordinate --> Coordinate : RelativeTo
  Coordinate --> Field : follows
```

Then how those elements refer to each other. Every solid arrow is a reference stored in the AAS,
named like the element that carries it; a dashed arrow is a link by a shared id.

```mermaid
classDiagram
  direction LR
  class Capability
  class Skill
  class Command
  class Operation
  class Variable
  class Step
  class Action
  class InterfaceProperty
  class Part
  class ComponentAAS
  class Mapping
  class TimeSeries
  class Field
  class Instance

  Capability --> Skill : RealizedBy
  Command --> Action : InterfaceReference
  Step --> Skill : Skill (of this AAS or of a component's)
  Step --> Variable : a variable of the command's Operation
  Mapping --> InterfaceProperty : Source
  Mapping --> TimeSeries : Sink (its segment: a row)
  Mapping ..> Field : SourceId (a field per source)
  Mapping --> Operation : Source
  Mapping --> Action : Sink
  Instance --> Skill : Skill
  Instance --> Step : Skill
  Part ..> ComponentAAS : globalAssetId
  Variable ..> Field : same meaning (supplemental id)
  Variable ..> Capability : same meaning as its property
```

## Class diagram: a product AAS

The classes marked as another AAS are in the resource AAS above; the dashed arrows are links that
are followed by meaning or by name, not by a stored reference. The recipe names no equipment.

```mermaid
classDiagram
  direction LR
  class ProductAAS {
    id, idShort
    globalAssetId
    assetKind = Type
  }
  class Nameplate {
    <<IDTA 02006>>
    ModelNameOfProduct
  }
  class HierarchicalStructures {
    <<IDTA 02011>>
    ArcheType = OneDown
  }
  class Part {
    <<Entity>>
    Quantity
    QuantityUnit
  }
  class ProcessParameters {
    <<IDTA 02031>>
  }
  class Process {
    ProcessId, ProcessName
    ProcessDescription
    PlannedProcessTime
    ProcessParameters
    ResourceParameters
  }
  class MaterialUse {
    <<lab extension>>
    Role
    Quantity, Unit
  }
  class ProductParameter {
    value, unit
    meaning: semantic id
  }
  class CapabilityDescription {
    <<IDTA 02020>>
  }
  class RequiredCapability {
    meaning: supplemental id
    role = Required
  }
  class RequiredProperty {
    Value, unit
    meaning: supplemental id
  }
  class ProductionSequence {
    <<planner template 2.0>>
    PlanSchema, Revision
    SequenceId, Name, Role
    Subject
  }
  class Step {
    NodeId, Kind, Name, Order
    no equipment
  }
  class OfferedCapability {
    <<in the resource AAS>>
  }

  ProductAAS *-- Nameplate
  ProductAAS *-- HierarchicalStructures
  ProductAAS *-- ProcessParameters
  ProductAAS *-- CapabilityDescription
  ProductAAS *-- ProductionSequence
  HierarchicalStructures *-- "0..*" Part
  ProcessParameters *-- "1..*" Process
  Process *-- "0..*" ProductParameter : ProductParameters
  Process *-- "0..*" MaterialUse : ProcessBoM
  CapabilityDescription *-- "0..*" RequiredCapability
  RequiredCapability *-- "0..*" RequiredProperty
  ProductionSequence *-- "1..*" Step

  MaterialUse --> Part : MaterialReference
  MaterialUse --> ProductParameter : QuantityParameterReference
  Process --> RequiredCapability : RequiredCapability
  Step --> Process : ProcessReference
  Step --> RequiredCapability : RequiredCapabilities
  RequiredCapability ..> OfferedCapability : matches (same meaning, values covered)
```

## Class diagram: a process AAS

A product's recipe bound to the line: per step of the recipe, the module and the skill that carry
it out, and what each input of the skill is handed.

```mermaid
classDiagram
  direction LR
  class ProcessAAS {
    id, idShort
    assetKind = Type
    specificAssetIds: product, line
  }
  class ProcessInformation {
    RecipeRevision
    Status: Draft, Approved, Withdrawn
  }
  class Bindings
  class StepBinding {
    NodeId
    ExecutionMode
  }
  class InputBinding {
    Name: an input of the skill
    Value: constant if no source
  }
  class Validation {
    Result: Fits, DoesNotFit
    CheckedBy
    Findings
  }
  class ProductAAS {
    <<another AAS>>
  }
  class LineAAS {
    <<another AAS>>
  }
  class Step {
    <<in the product's recipe>>
  }
  class ProductParameter {
    <<in the product AAS>>
  }
  class ModuleAAS {
    <<another AAS>>
  }
  class Skill {
    <<in the module AAS>>
  }
  class Variable {
    <<an input of the skill's Start>>
  }

  ProcessAAS *-- ProcessInformation
  ProcessAAS *-- Bindings
  ProcessAAS *-- Validation
  Bindings *-- "1..*" StepBinding : one per step
  StepBinding *-- "0..*" InputBinding : Bindings

  ProcessInformation --> ProductAAS : Product
  ProcessInformation --> LineAAS : Line
  ProcessInformation --> ProductionSequence : Recipe
  StepBinding --> Step : Step
  StepBinding --> ModuleAAS : Resource
  StepBinding --> Skill : Skill
  InputBinding --> ProductParameter : SourceElement
  InputBinding --> Variable : InputReference
```

## The modules

Read upwards: a module level skill runs skills of the module's components in order, and a
capability is realized by a module level skill.

### FillingModule

`https://smartproductionlab.aau.dk/aas/FillingModule`, asset `https://smartproductionlab.aau.dk/aas/FillingModule`. Its program is generated from its spec and runs on FORTE, on the PC against the simulator.

```mermaid
flowchart BT
  subgraph FillingLinearAxis["FillingLinearAxis (component, LinearAxis)"]
    FillingLinearAxisHome["Home"]
    FillingLinearAxisMoveAxis["MoveAxis"]
  end
  subgraph FillingPump["FillingPump (component, FillingPump)"]
    FillingPumpDispensing["Dispensing"]
  end
  subgraph FillingScale["FillingScale (component, Scale)"]
    FillingScaleTare["Tare"]
    FillingScaleWeigh["Weigh"]
  end
  subgraph CO_FillingModule["FillingModule: module level skills"]
    FillingModuleFilling["Filling"]
  end
  subgraph CA_FillingModule["FillingModule: capabilities (offered)"]
    FillingModulecapFilling(["Filling"])
  end
  FillingModuleFilling -- "1" --> FillingScaleTare
  FillingModuleFilling -- "2" --> FillingLinearAxisMoveAxis
  FillingModuleFilling -- "3" --> FillingPumpDispensing
  FillingModuleFilling -- "4" --> FillingLinearAxisHome
  FillingModuleFilling -- "5" --> FillingScaleWeigh
  FillingModulecapFilling -- realized by --> FillingModuleFilling
```

| Skill | Held by | Kind | Start runs | Stop runs |
| --- | --- | --- | --- | --- |
| Filling(Volume = 1.0 mL, InsertPosition = 40.0 mm) → FillWeight [g] | the module | Composite | Tare → MoveAxis (Position ← InsertPosition) → Dispensing (Volume ← Volume, FlowRate = 1.0) → Home → Weigh (Weight → FillWeight) | Home |
| Home() | FillingLinearAxis | Primitive | – (Post AtHome = TRUE; Timeout 60.0 s) | – |
| MoveAxis(Position = 0.0 mm) | FillingLinearAxis | Primitive | – (Pre Referenced = TRUE; Post Moving = FALSE AND Position > Position - 0.001 AND Position < Position + 0.001; Timeout 30.0 s) | – |
| Dispensing(Volume = 1.0 mL, FlowRate = 1.0 mL/s) | FillingPump | Primitive | – (Duration Volume / FlowRate) | – |
| Tare() | FillingScale | Primitive | – (Duration 2.0 s) | – |
| Weigh() → Weight [g] | FillingScale | Primitive | – (Duration 0.2 s) | – |

- **Capability Filling** (`https://smartproductionlab.aau.dk/semantics/Filling`), realized by Filling: ContainerType vial or syringe or cartridge; GraspDiameter 6.0 to 30.0 mm; AbsoluteFillError 0.05 mL; FillVolume 0.5 to 10.0 mL; Pre Closed of unit being filled = false, Pre MaterialAmount >= ?, Pre Incorporated of unit being filled not in ?, Invariant HeldBy of unit being filled = ?, Invariant Location of shuttle holding it = Fill, Invariant OccupiedBy = ?, Invariant Landed of shuttle holding it = true, Start MaterialAmount -= Volume, End ContentVolume of unit being filled = Volume, End Incorporated of unit being filled add ?, End FillWeight of unit being filled = FillWeight, End Weighed of unit being filled = true, End MaterialAmount -= $0 / $1 - $2, End a decision, Duration 10.0.
- **The components' capabilities** (role NotAssigned: parts of the module's, what the planner composes skills from), what each needs, does and keeps: ModuleControl's Occupying (Occupy): Pre HeldBy of unit served = ?, Pre a disjunction, Pre UnitMode = https://smartproductionlab.aau.dk/semantics/ProductionMode, End OccupiedBy = ?, Duration 2.0; ModuleControl's Releasing (Release): Pre HeldBy of unit released = ?, Pre OccupiedBy = ?, Pre Location of collecting shuttle != Fill, End OccupiedBy clear, Duration 2.0; LinearAxis's Referencing (Home): End Position = 0.0 at Speed, End Referenced = true; LinearAxis's Positioning (MoveAxis): Pre Referenced = true, Invariant Position <= $0 - $1 - $2, End Position = Position at Speed; Pump's Dosing (Dispensing): Pre Position of linear axis >= FillPosition, Invariant Position of linear axis >= $0 - $1 + $2, During OutletImmersion of the unit = $0 - $1 + $2 + 1000 * $3 / (pi * $4 * $4 / 4), End ContentVolume of the unit += Volume at FlowRate, End Weighed of the unit = false, Duration $0 / $1; Scale's Taring (Tare): End Tared = true, Duration 2.0; Scale's Weighing (Weigh): Pre Tared = true, Pre Position of linear axis = 0.0, Invariant Position of linear axis unchanged, End Weight measured, End Weighed of the unit = true, Duration 0.2.
- **The module's own commands** (skills of the kind ModuleControl): Occupy, Release, Reset (Home → Tare), Start, Stop (Home), Abort, Clear, SetMode.
- **Components:** LinearAxis → `FillingLinearAxis`, Pump → `FillingPump`, Scale → `FillingScale`.
- **Coordinates** (Variables, mm and degrees): ModuleBase (ModuleBase) at (120, 960, 0), Yaw -90 relative to TableBase; LinearAxisOrigin (AxisOrigin) at (300, 120, 100), Roll 180 relative to ModuleBase; LinearAxis (EndEffector) at (0, 0, 0) relative to LinearAxisOrigin, Z = LinearAxis_ActualPosition; Fill (ProcessingPoint) at (300, 120, 60) relative to ModuleBase.
- **Interface:** OPC UA at `opc.tcp://localhost:4840`, 32 actions and 50 properties; 53 time series with 134 fields (State/Module, State/Procedures, State/Filling, State/Home, State/MoveAxis, State/Dispensing, State/Tare, State/Weigh, Measurements/LinearAxis, Measurements/Scale, Log/Occupation_Occupy, Log/Occupation_Release, Log/Module_Reset, Log/Module_Start, Log/Module_Stop, Log/Module_Abort, Log/Module_Clear, Log/Module_SetMode, Log/Filling_Start, Log/Filling_Stop, Log/Filling_Abort, Log/Filling_Reset, Log/Home_Start, Log/Home_Stop, Log/Home_Abort, Log/Home_Reset, Log/MoveAxis_Start, Log/MoveAxis_Stop, Log/MoveAxis_Abort, Log/MoveAxis_Reset, Log/Dispensing_Start, Log/Dispensing_Stop, Log/Dispensing_Abort, Log/Dispensing_Reset, Log/Tare_Start, Log/Tare_Stop, Log/Tare_Abort, Log/Tare_Reset, Log/Weigh_Start, Log/Weigh_Stop, Log/Weigh_Abort, Log/Weigh_Reset, Knowledge/OccupiedBy, Knowledge/PackMLState, Knowledge/UnitMode, Knowledge/Material, Knowledge/MaterialLot, Knowledge/MaterialAmount, Knowledge/AmountWanted, Knowledge/FillX, Knowledge/FillY, Knowledge/FillYaw, Knowledge/Target); 45 mappings.
- **Program:** built by the rule set `https://smartproductionlab.aau.dk/rules/module/2`; module level skills Filling built. Which block is which skill or step is the integrator's record, outside the AAS.

### StopperingModule

`https://smartproductionlab.aau.dk/aas/StopperingModule`, asset `https://smartproductionlab.aau.dk/aas/StopperingModule`. Its program is generated from its spec and runs on FORTE, on the PC against the simulator.

```mermaid
flowchart BT
  subgraph StopperingLinearAxis["StopperingLinearAxis (component, LinearAxis)"]
    StopperingLinearAxisHome["Home"]
    StopperingLinearAxisMoveAxis["MoveAxis"]
    StopperingLinearAxisInsertStopper["InsertStopper"]
  end
  subgraph StopperingArm["StopperingArm (component, StopperArm)"]
    StopperingArmLoadStopper["LoadStopper"]
    StopperingArmTurnArm["TurnArm"]
  end
  subgraph CO_StopperingModule["StopperingModule: module level skills"]
    StopperingModuleStoppering["Stoppering"]
  end
  subgraph CA_StopperingModule["StopperingModule: capabilities (offered)"]
    StopperingModulecapStoppering(["Stoppering"])
  end
  StopperingModuleStoppering -- "1" --> StopperingArmLoadStopper
  StopperingModuleStoppering -- "2" --> StopperingLinearAxisMoveAxis
  StopperingModuleStoppering -- "3" --> StopperingLinearAxisInsertStopper
  StopperingModuleStoppering -- "4" --> StopperingLinearAxisHome
  StopperingModulecapStoppering -- realized by --> StopperingModuleStoppering
```

| Skill | Held by | Kind | Start runs | Stop runs |
| --- | --- | --- | --- | --- |
| Stoppering() | the module | Composite | LoadStopper → MoveAxis (Position = 40.0) → InsertStopper (Position = 50.0) → Home | Home |
| Home() | StopperingLinearAxis | Primitive | – (Post AtHome = TRUE; Timeout 60.0 s) | – |
| MoveAxis(Position = 0.0 mm) | StopperingLinearAxis | Primitive | – (Pre Referenced = TRUE; Post Moving = FALSE AND Position > Position - 0.001 AND Position < Position + 0.001; Timeout 30.0 s) | – |
| InsertStopper(Position = 50.0 mm) | StopperingLinearAxis | Primitive | – (Pre Referenced = TRUE; Post Moving = FALSE AND Position > Position - 0.001 AND Position < Position + 0.001; Timeout 30.0 s) | – |
| LoadStopper() | StopperingArm | Primitive | – (Duration 5.0 s) | – |
| TurnArm(Angle = 0.0 deg, Settle = 1.0 s) | StopperingArm | Primitive | – (Duration Settle) | – |

- **Capability Stoppering** (`https://smartproductionlab.aau.dk/semantics/Stoppering`), realized by Stoppering: ContainerType vial or syringe or cartridge; GraspDiameter 6.0 to 30.0 mm; StopperDiameter 6.0 to 20.0 mm; Pre ContentVolume of unit stoppered > 0.0, Pre Closed of unit stoppered = false, Pre MaterialAmount >= 1.0, Pre Incorporated of unit stoppered not in ?, Invariant HeldBy of unit stoppered = ?, Invariant OccupiedBy = ?, Start MaterialAmount -= 1.0, End Stoppered of unit stoppered = true, End Incorporated of unit stoppered add ?, End Closed of unit stoppered = ?, Duration 5.0.
- **The components' capabilities** (role NotAssigned: parts of the module's, what the planner composes skills from), what each needs, does and keeps: ModuleControl's Occupying (Occupy): Pre HeldBy of unit served = ?, Pre a disjunction, Pre UnitMode = https://smartproductionlab.aau.dk/semantics/ProductionMode, End OccupiedBy = ?, Duration 2.0; ModuleControl's Releasing (Release): Pre HeldBy of unit released = ?, Pre OccupiedBy = ?, End OccupiedBy clear, Duration 2.0; LinearAxis's Referencing (Home): End Position = 0.0 at Speed, End Referenced = true; LinearAxis's Positioning (MoveAxis): Pre Referenced = true, End Position = Position at Speed; LinearAxis's Pressing (InsertStopper): Pre Position = ApproachPosition, End Stoppered of the unit = true; Arm's Feeding (LoadStopper): End StopperLoaded = true, Duration 5.0; Arm's Positioning (TurnArm): Pre Referenced = true, Duration $0.
- **The module's own commands** (skills of the kind ModuleControl): Occupy, Release, Reset (Home → TurnArm (Angle = 0.0, Settle = 2.5)), Start, Stop (Home), Abort, Clear, SetMode.
- **Components:** LinearAxis → `StopperingLinearAxis`, Arm → `StopperingArm`.
- **Coordinates** (Variables, mm and degrees): ModuleBase (ModuleBase) at (480, 960, 0), Yaw -90 relative to TableBase; LinearAxisOrigin (AxisOrigin) at (300, 120, 100), Roll 180 relative to ModuleBase; LinearAxis (EndEffector) at (0, 0, 0) relative to LinearAxisOrigin, Z = LinearAxis_ActualPosition; Press (ProcessingPoint) at (300, 120, 50) relative to ModuleBase.
- **Interface:** OPC UA at `opc.tcp://localhost:4840`, 32 actions and 44 properties; 52 time series with 128 fields (State/Module, State/Procedures, State/Stoppering, State/Home, State/MoveAxis, State/LoadStopper, State/InsertStopper, State/TurnArm, Measurements/LinearAxis, Log/Occupation_Occupy, Log/Occupation_Release, Log/Module_Reset, Log/Module_Start, Log/Module_Stop, Log/Module_Abort, Log/Module_Clear, Log/Module_SetMode, Log/Stoppering_Start, Log/Stoppering_Stop, Log/Stoppering_Abort, Log/Stoppering_Reset, Log/Home_Start, Log/Home_Stop, Log/Home_Abort, Log/Home_Reset, Log/MoveAxis_Start, Log/MoveAxis_Stop, Log/MoveAxis_Abort, Log/MoveAxis_Reset, Log/LoadStopper_Start, Log/LoadStopper_Stop, Log/LoadStopper_Abort, Log/LoadStopper_Reset, Log/InsertStopper_Start, Log/InsertStopper_Stop, Log/InsertStopper_Abort, Log/InsertStopper_Reset, Log/TurnArm_Start, Log/TurnArm_Stop, Log/TurnArm_Abort, Log/TurnArm_Reset, Knowledge/OccupiedBy, Knowledge/PackMLState, Knowledge/UnitMode, Knowledge/Material, Knowledge/MaterialLot, Knowledge/MaterialAmount, Knowledge/AmountWanted, Knowledge/PressX, Knowledge/PressY, Knowledge/PressYaw, Knowledge/Target); 44 mappings.
- **Program:** built by the rule set `https://smartproductionlab.aau.dk/rules/module/2`; module level skills Stoppering built. Which block is which skill or step is the integrator's record, outside the AAS.

### CappingModule

`https://smartproductionlab.aau.dk/aas/CappingModule`, asset `https://smartproductionlab.aau.dk/aas/CappingModule`. Its program is generated from its spec and runs on FORTE, on the PC against the simulator.

```mermaid
flowchart BT
  subgraph CappingLinearAxis["CappingLinearAxis (component, LinearAxis)"]
    CappingLinearAxisHome["Home"]
    CappingLinearAxisMoveAxis["MoveAxis"]
  end
  subgraph CappingCrimper["CappingCrimper (component, CapCrimper)"]
    CappingCrimperCrimp["Crimp"]
  end
  subgraph CO_CappingModule["CappingModule: module level skills"]
    CappingModuleCapping["Capping"]
  end
  subgraph CA_CappingModule["CappingModule: capabilities (offered)"]
    CappingModulecapCapping(["Capping"])
  end
  CappingModuleCapping -- "1" --> CappingLinearAxisMoveAxis
  CappingModuleCapping -- "2" --> CappingCrimperCrimp
  CappingModuleCapping -- "3" --> CappingLinearAxisHome
  CappingModulecapCapping -- realized by --> CappingModuleCapping
```

| Skill | Held by | Kind | Start runs | Stop runs |
| --- | --- | --- | --- | --- |
| Capping() | the module | Composite | MoveAxis (Position = 40.0) → Crimp → Home | Home |
| Home() | CappingLinearAxis | Primitive | – (Post AtHome = TRUE; Timeout 60.0 s) | – |
| MoveAxis(Position = 0.0 mm) | CappingLinearAxis | Primitive | – (Pre Referenced = TRUE; Post Moving = FALSE AND Position > Position - 0.001 AND Position < Position + 0.001; Timeout 30.0 s) | – |
| Crimp(Duration = 1.5 s) | CappingCrimper | Primitive | – (Duration Duration) | – |

- **Capability Capping** (`https://smartproductionlab.aau.dk/semantics/Capping`), realized by Capping: ContainerType vial; GraspDiameter 6.0 to 30.0 mm; CapDiameter 13.0 to 20.0 mm; Pre Stoppered of unit capped = true, Pre Closed of unit capped = true, Pre Capped of unit capped = false, Pre MaterialAmount >= 1.0, Pre Incorporated of unit capped not in ?, Invariant HeldBy of unit capped = ?, Invariant OccupiedBy = ?, Start MaterialAmount -= 1.0, End Capped of unit capped = true, End Incorporated of unit capped add ?, Duration 5.0.
- **The components' capabilities** (role NotAssigned: parts of the module's, what the planner composes skills from), what each needs, does and keeps: ModuleControl's Occupying (Occupy): Pre HeldBy of unit served = ?, Pre a disjunction, Pre UnitMode = https://smartproductionlab.aau.dk/semantics/ProductionMode, End OccupiedBy = ?, Duration 2.0; ModuleControl's Releasing (Release): Pre HeldBy of unit released = ?, Pre OccupiedBy = ?, End OccupiedBy clear, Duration 2.0; LinearAxis's Referencing (Home): End Position = 0.0 at Speed, End Referenced = true; LinearAxis's Positioning (MoveAxis): Pre Referenced = true, End Position = Position at Speed; Crimper's Crimping (Crimp): Pre Position of linear axis = CrimpPosition, Invariant Position of linear axis unchanged, End Capped of the unit = true, Duration $0.
- **The module's own commands** (skills of the kind ModuleControl): Occupy, Release, Reset (Home), Start, Stop (Home), Abort, Clear, SetMode.
- **Components:** LinearAxis → `CappingLinearAxis`, Crimper → `CappingCrimper`.
- **Coordinates** (Variables, mm and degrees): ModuleBase (ModuleBase) at (1200, 480, 0), Yaw 180 relative to TableBase; LinearAxisOrigin (AxisOrigin) at (360, 120, 100), Roll 180 relative to ModuleBase; LinearAxis (EndEffector) at (0, 0, 0) relative to LinearAxisOrigin, Z = LinearAxis_ActualPosition; Crimp (ProcessingPoint) at (360, 120, 0) relative to ModuleBase.
- **Interface:** OPC UA at `opc.tcp://localhost:4840`, 24 actions and 32 properties; 42 time series with 92 fields (State/Module, State/Procedures, State/Capping, State/Home, State/MoveAxis, State/Crimp, Measurements/LinearAxis, Log/Occupation_Occupy, Log/Occupation_Release, Log/Module_Reset, Log/Module_Start, Log/Module_Stop, Log/Module_Abort, Log/Module_Clear, Log/Module_SetMode, Log/Capping_Start, Log/Capping_Stop, Log/Capping_Abort, Log/Capping_Reset, Log/Home_Start, Log/Home_Stop, Log/Home_Abort, Log/Home_Reset, Log/MoveAxis_Start, Log/MoveAxis_Stop, Log/MoveAxis_Abort, Log/MoveAxis_Reset, Log/Crimp_Start, Log/Crimp_Stop, Log/Crimp_Abort, Log/Crimp_Reset, Knowledge/OccupiedBy, Knowledge/PackMLState, Knowledge/UnitMode, Knowledge/Material, Knowledge/MaterialLot, Knowledge/MaterialAmount, Knowledge/AmountWanted, Knowledge/CrimpX, Knowledge/CrimpY, Knowledge/CrimpYaw, Knowledge/Target); 34 mappings.
- **Program:** built by the rule set `https://smartproductionlab.aau.dk/rules/module/2`; module level skills Capping built. Which block is which skill or step is the integrator's record, outside the AAS.

### InspectionModule

`https://smartproductionlab.aau.dk/aas/InspectionModule`, asset `https://smartproductionlab.aau.dk/aas/InspectionModule`. It is run from its spec in Python (modpy), without FORTE.

```mermaid
flowchart BT
  subgraph InspectionSideCamera["InspectionSideCamera (component, Camera)"]
    InspectionSideCameraCaptureSide["CaptureSide"]
    InspectionSideCameraArmFailure["ArmFailure"]
    InspectionSideCameraSetFailureRate["SetFailureRate"]
  end
  subgraph CO_InspectionModule["InspectionModule: module level skills"]
    InspectionModuleInspection["Inspection"]
    InspectionModuleFailNext["FailNext"]
    InspectionModuleFailEvery["FailEvery"]
  end
  subgraph CA_InspectionModule["InspectionModule: capabilities (offered)"]
    InspectionModulecapInspection(["Inspection"])
  end
  InspectionModuleInspection -- "1" --> InspectionSideCameraCaptureSide
  InspectionModuleFailNext -- "1" --> InspectionSideCameraArmFailure
  InspectionModuleFailEvery -- "1" --> InspectionSideCameraSetFailureRate
  InspectionModulecapInspection -- realized by --> InspectionModuleInspection
```

| Skill | Held by | Kind | Start runs | Stop runs |
| --- | --- | --- | --- | --- |
| Inspection() → Passed, ImageNo, Forced, InspectionResult | the module | Composite | CaptureSide (Passed → Passed, ImageNo → ImageNo, Forced → Forced) | – |
| FailNext() | the module | Composite | ArmFailure | – |
| FailEvery(Vials = 0.0) | the module | Composite | SetFailureRate (Vials ← Vials) | – |
| CaptureSide() → Passed, ImageNo, Forced | InspectionSideCamera | Primitive | – (Pre Ready = TRUE AND Done = FALSE; Post Done = TRUE; Timeout 5.0 s) | – |
| ArmFailure() | InspectionSideCamera | Primitive | – (Post Armed = TRUE; Timeout 2.0 s) | – |
| SetFailureRate(Vials = 0.0) | InspectionSideCamera | Primitive | – (Post FailingEvery >= Vials - 0.5 AND FailingEvery <= Vials + 0.5 AND Armed = FALSE; Timeout 2.0 s) | – |

- **Capability Inspection** (`https://smartproductionlab.aau.dk/semantics/Inspection`), realized by Inspection: ContainerType vial or syringe or cartridge; GraspDiameter 6.0 to 30.0 mm; InspectionMethod vision; Pre Inspected of unit inspected = false, Invariant HeldBy of unit inspected = ?, Invariant OccupiedBy = ?, End Inspected of unit inspected = true, End a decision, End InspectionResult of unit inspected = InspectionResult, Duration 3.0.
- **The components' capabilities** (role NotAssigned: parts of the module's, what the planner composes skills from), what each needs, does and keeps: ModuleControl's Occupying (Occupy): Pre HeldBy of unit served = ?, Pre a disjunction, Pre UnitMode = https://smartproductionlab.aau.dk/semantics/ProductionMode, End OccupiedBy = ?, Duration 2.0; ModuleControl's Releasing (Release): Pre HeldBy of unit released = ?, Pre OccupiedBy = ?, End OccupiedBy clear, Duration 2.0; SideCamera's Imaging (CaptureSide): End Inspected of the unit = true.
- **The module's own commands** (skills of the kind ModuleControl): Occupy, Release, Reset, Start, Stop, Abort, Clear, SetMode.
- **Components:** SideCamera → `InspectionSideCamera`.
- **Coordinates** (Variables, mm and degrees): ModuleBase (ModuleBase) at (1200, 240, 0), Yaw 180 relative to TableBase; Inspect (ProcessingPoint) at (360, 120, 0) relative to ModuleBase.
- **Interface:** OPC UA at `opc.tcp://localhost:4840`, 32 actions and 41 properties; 47 time series with 129 fields (State/Module, State/Inspection, State/FailNext, State/FailEvery, State/CaptureSide, State/ArmFailure, State/SetFailureRate, Measurements/SideCamera, Log/Occupation_Occupy, Log/Occupation_Release, Log/Module_Reset, Log/Module_Start, Log/Module_Stop, Log/Module_Abort, Log/Module_Clear, Log/Module_SetMode, Log/Inspection_Start, Log/Inspection_Stop, Log/Inspection_Abort, Log/Inspection_Reset, Log/FailNext_Start, Log/FailNext_Stop, Log/FailNext_Abort, Log/FailNext_Reset, Log/FailEvery_Start, Log/FailEvery_Stop, Log/FailEvery_Abort, Log/FailEvery_Reset, Log/CaptureSide_Start, Log/CaptureSide_Stop, Log/CaptureSide_Abort, Log/CaptureSide_Reset, Log/ArmFailure_Start, Log/ArmFailure_Stop, Log/ArmFailure_Abort, Log/ArmFailure_Reset, Log/SetFailureRate_Start, Log/SetFailureRate_Stop, Log/SetFailureRate_Abort, Log/SetFailureRate_Reset, Knowledge/OccupiedBy, Knowledge/PackMLState, Knowledge/UnitMode, Knowledge/InspectX, Knowledge/InspectY, Knowledge/InspectYaw, Knowledge/Target); 42 mappings.

## The products and their processes

### Vial2mL

`https://smartproductionlab.aau.dk/aas/Vial2mL`, asset `https://smartproductionlab.aau.dk/aas/Vial2mL`; on the line by `Vial2mLOnFillingLine`.

```mermaid
flowchart LR
  subgraph S_Filling["Step 1"]
    pFilling["process Filling"] -- requires --> cFilling(["Filling"])
    cFilling -. offered by .-> sFilling["FillingModule<br/>skill Filling"]
  end
  subgraph S_Stoppering["Step 2"]
    pStoppering["process Stoppering"] -- requires --> cStoppering(["Stoppering"])
    cStoppering -. offered by .-> sStoppering["StopperingModule<br/>skill Stoppering"]
  end
  S_Filling --> S_Stoppering
  subgraph S_Capping["Step 3"]
    pCapping["process Capping"] -- requires --> cCapping(["Capping"])
    cCapping -. offered by .-> sCapping["CappingModule<br/>skill Capping"]
  end
  S_Stoppering --> S_Capping
  subgraph S_Inspection["Step 4"]
    pInspection["process Inspection"] -- requires --> cInspection(["Inspection"])
    cInspection -. offered by .-> sInspection["InspectionModule<br/>skill Inspection"]
  end
  S_Capping --> S_Inspection
```

Bill of material (Hierarchical Structures):

| Part | Name | Quantity |
| --- | --- | --- |
| Vial | Glass vial 2R | 1.0 piece |
| Liquid | Demo liquid | 2.0 mL |
| Stopper | Rubber stopper 13 mm | 1.0 piece |
| Cap | Crimp cap 13 mm | 1.0 piece |

Processes (Process Parameters) and what they require (Capability Description):

| Process | Planned time | Product parameters | Materials | Required capability |
| --- | --- | --- | --- | --- |
| Filling | PT10S | ContainerType = vial, GraspDiameter = 16.0 mm, FillVolume = 2.0 mL | Vial (workpiece, 1.0 piece), Liquid (incorporated, FillVolume) | `https://smartproductionlab.aau.dk/semantics/Filling` |
| Stoppering | PT20S | ContainerType = vial, GraspDiameter = 16.0 mm, StopperDiameter = 13.0 mm | Stopper (incorporated, 1.0 piece) | `https://smartproductionlab.aau.dk/semantics/Stoppering` |
| Capping | PT5S | ContainerType = vial, GraspDiameter = 16.0 mm, CapDiameter = 13.0 mm | Cap (incorporated, 1.0 piece) | `https://smartproductionlab.aau.dk/semantics/Capping` |
| Inspection | PT3S | ContainerType = vial, GraspDiameter = 16.0 mm, InspectionMethod = vision | – | `https://smartproductionlab.aau.dk/semantics/Inspection` |

The recipe (Production Sequence, `production-sequence/2.0`) and its binding to the line (the process AAS's Bindings; Validation: Fits):

| Order | Step | Resource | Skill | Inputs handed |
| --- | --- | --- | --- | --- |
| 1 | Filling | FillingModule | Filling | Volume ← FillVolume |
| 2 | Stoppering | StopperingModule | Stoppering | – |
| 3 | Capping | CappingModule | Capping | – |
| 4 | Inspection | InspectionModule | Inspection | – |

### PrefilledSyringe1mL

`https://smartproductionlab.aau.dk/aas/PrefilledSyringe1mL`, asset `https://smartproductionlab.aau.dk/aas/PrefilledSyringe1mL`; on the line by `PrefilledSyringe1mLOnFillingLine`.

```mermaid
flowchart LR
  subgraph S_Filling["Step 1"]
    pFilling["process Filling"] -- requires --> cFilling(["Filling"])
    cFilling -. offered by .-> sFilling["FillingModule<br/>skill Filling"]
  end
  subgraph S_Stoppering["Step 2"]
    pStoppering["process Stoppering"] -- requires --> cStoppering(["Stoppering"])
    cStoppering -. offered by .-> sStoppering["StopperingModule<br/>skill Stoppering"]
  end
  S_Filling --> S_Stoppering
  subgraph S_Inspection["Step 3"]
    pInspection["process Inspection"] -- requires --> cInspection(["Inspection"])
    cInspection -. offered by .-> sInspection["InspectionModule<br/>skill Inspection"]
  end
  S_Stoppering --> S_Inspection
```

Bill of material (Hierarchical Structures):

| Part | Name | Quantity |
| --- | --- | --- |
| Barrel | Glass syringe barrel 1 mL long, staked needle | 1.0 piece |
| Liquid | Demo liquid | 1.0 mL |
| Stopper | Plunger stopper 6.35 mm | 1.0 piece |

Processes (Process Parameters) and what they require (Capability Description):

| Process | Planned time | Product parameters | Materials | Required capability |
| --- | --- | --- | --- | --- |
| Filling | PT10S | ContainerType = syringe, GraspDiameter = 8.15 mm, FillVolume = 1.0 mL | Barrel (workpiece, 1.0 piece), Liquid (incorporated, FillVolume) | `https://smartproductionlab.aau.dk/semantics/Filling` |
| Stoppering | PT20S | ContainerType = syringe, GraspDiameter = 8.15 mm, StopperDiameter = 6.35 mm | Stopper (incorporated, 1.0 piece) | `https://smartproductionlab.aau.dk/semantics/Stoppering` |
| Inspection | PT3S | ContainerType = syringe, GraspDiameter = 8.15 mm, InspectionMethod = vision | – | `https://smartproductionlab.aau.dk/semantics/Inspection` |

The recipe (Production Sequence, `production-sequence/2.0`) and its binding to the line (the process AAS's Bindings; Validation: Fits):

| Order | Step | Resource | Skill | Inputs handed |
| --- | --- | --- | --- | --- |
| 1 | Filling | FillingModule | Filling | Volume ← FillVolume |
| 2 | Stoppering | StopperingModule | Stoppering | – |
| 3 | Inspection | InspectionModule | Inspection | – |

### Cartridge3mL

`https://smartproductionlab.aau.dk/aas/Cartridge3mL`, asset `https://smartproductionlab.aau.dk/aas/Cartridge3mL`; on the line by `Cartridge3mLOnFillingLine`.

```mermaid
flowchart LR
  subgraph S_Filling["Step 1"]
    pFilling["process Filling"] -- requires --> cFilling(["Filling"])
    cFilling -. offered by .-> sFilling["FillingModule<br/>skill Filling"]
  end
  subgraph S_Stoppering["Step 2"]
    pStoppering["process Stoppering"] -- requires --> cStoppering(["Stoppering"])
    cStoppering -. offered by .-> sStoppering["StopperingModule<br/>skill Stoppering"]
  end
  S_Filling --> S_Stoppering
  subgraph S_Inspection["Step 3"]
    pInspection["process Inspection"] -- requires --> cInspection(["Inspection"])
    cInspection -. offered by .-> sInspection["InspectionModule<br/>skill Inspection"]
  end
  S_Stoppering --> S_Inspection
```

Bill of material (Hierarchical Structures):

| Part | Name | Quantity |
| --- | --- | --- |
| Cartridge | Glass cartridge 3 mL | 1.0 piece |
| Liquid | Demo liquid | 3.0 mL |
| Stopper | Plunger stopper 10.3 mm | 1.0 piece |

Processes (Process Parameters) and what they require (Capability Description):

| Process | Planned time | Product parameters | Materials | Required capability |
| --- | --- | --- | --- | --- |
| Filling | PT10S | ContainerType = cartridge, GraspDiameter = 11.6 mm, FillVolume = 3.0 mL | Cartridge (workpiece, 1.0 piece), Liquid (incorporated, FillVolume) | `https://smartproductionlab.aau.dk/semantics/Filling` |
| Stoppering | PT20S | ContainerType = cartridge, GraspDiameter = 11.6 mm, StopperDiameter = 10.3 mm | Stopper (incorporated, 1.0 piece) | `https://smartproductionlab.aau.dk/semantics/Stoppering` |
| Inspection | PT3S | ContainerType = cartridge, GraspDiameter = 11.6 mm, InspectionMethod = vision | – | `https://smartproductionlab.aau.dk/semantics/Inspection` |

The recipe (Production Sequence, `production-sequence/2.0`) and its binding to the line (the process AAS's Bindings; Validation: Fits):

| Order | Step | Resource | Skill | Inputs handed |
| --- | --- | --- | --- | --- |
| 1 | Filling | FillingModule | Filling | Volume ← FillVolume |
| 2 | Stoppering | StopperingModule | Stoppering | – |
| 3 | Inspection | InspectionModule | Inspection | – |
