# OpenRadioss Code Structure & Development Guide

This document provides a detailed overview of the OpenRadioss codebase structure and a guide for developers wishing to contribute new features, specifically Material Laws and Element Formulations.

## 1. High-Level Architecture

OpenRadioss consists of two main executables that run sequentially:

```mermaid
flowchart LR
    Input[Input Deck .rad] --> Starter
    Starter --> Restart[Restart File _0000.rad]
    Restart --> Engine
    Engine --> Output[Animation/TimeHistory]
```

*   **Starter**: Parses the input deck, checks for consistency, allocates memory, and initializes the model state.
*   **Engine**: Performs the explicit time integration solver loop.

## 2. Directory Structure Tree

The codebase is split into `starter/` and `engine/` directories, mirroring the executable split.

### Root Directory
```
.
├── starter/            # Input processing and initialization code
└── engine/             # Explicit solver code
```

### Starter Structure (`starter/source/`)
The `starter` is responsible for reading the model. Key directories include:

```
starter/source/
├── starter/            # Main driver routines (lectur.F, starter.F)
├── materials/          # Material input readers (/MAT)
│   ├── mat/            # Individual material law readers (e.g., mat002, mat024)
│   └── read_material_models.F  # Dispatcher for material reading
├── elements/           # Element input readers (/BRICK, /SHELL)
│   ├── reader/         # Element parsing logic (hm_read_solid.F)
│   └── solid/          # Solid element data structures
├── properties/         # Property input readers (/PROP)
└── loads/              # Load case readers
```

### Engine Structure (`engine/source/`)
The `engine` performs the physics calculations. Key directories include:

```
engine/source/
├── engine/             # Main solver loop (resol.F)
├── elements/           # Element formulations (Internal Force Calculation)
│   ├── solid/          # 3D Solid elements
│   │   └── solide/     # 8-node Brick formulation (sforc3.F)
│   ├── shell/          # Shell elements
│   └── forint.F        # Dispatcher for internal force calculation
├── materials/          # Constitutive Laws (Stress Calculation)
│   ├── mat_share/      # Shared material routines (mmain.F90)
│   └── mat/            # Specific material implementations
└── kinematics/         # Nodal updates (velocity.F, displacement.F)
```

## 3. Execution Flow & Logic

### Data Flow Diagram

```mermaid
sequenceDiagram
    participant User
    participant Starter
    participant Engine_Loop
    participant Element_Routine
    participant Material_Routine

    User->>Starter: Input Deck
    Starter->>Starter: Read Materials (hm_read_mat)
    Starter->>Starter: Read Elements (hm_read_solid)
    Starter->>Engine_Loop: Initial State

    loop Every Time Step
        Engine_Loop->>Engine_Loop: Update Kinematics (Vel, Disp)
        Engine_Loop->>Element_Routine: Calculate Forces (sforc3)
        Element_Routine->>Element_Routine: Compute Strain Rate
        Element_Routine->>Material_Routine: Compute Stress (mmain -> sigeps)
        Material_Routine-->>Element_Routine: Updated Stress
        Element_Routine->>Element_Routine: Integrate Force
        Element_Routine-->>Engine_Loop: Internal Forces
        Engine_Loop->>Engine_Loop: Update Accelerations
    end
```

### Key Subroutines

| Phase | Routine | File Location | Description |
| :--- | :--- | :--- | :--- |
| **Starter** | `lectur` | `starter/source/starter/lectur.F` | Main reading loop. Calls sub-readers. |
| | `hm_read_mat` | `starter/source/materials/mat/hm_read_mat.F90` | Dispatches to specific material readers based on ID. |
| | `hm_read_solid` | `starter/source/elements/reader/hm_read_solid.F` | Reads 3D element connectivity and properties. |
| **Engine** | `resol` | `engine/source/engine/resol.F` | Main time-integration loop. |
| | `sforc3` | `engine/source/elements/solid/solide/sforc3.F` | 8-node Brick driver. Computes strain, calls material, computes force. |
| | `mmain` | `engine/source/materials/mat_share/mmain.F90` | Material wrapper. Dispatches to specific constitutive laws. |

## 4. Developer's Guide: Adding New Features

### A. Adding a New Material Law (`LAW_NEW`)

To add a new material law, you need to hook into the input reading (Starter) and the stress computation (Engine).

**Step 1: Starter - Input Reading**
1.  **Create Reader**: Create a new subroutine `hm_read_mat_new` in `starter/source/materials/mat/matuser/`. This routine should read the material parameters from the input stream and store them in the `PM` (Property Material) array.
2.  **Register Reader**: Modify `starter/source/materials/mat/hm_read_mat.F90`. Add a `CASE` statement for your new law ID (e.g., `CASE('LAW_NEW')`) and call your new reading subroutine.

**Step 2: Engine - Stress Computation**
1.  **Create Law**: Create a new subroutine `sigeps_new` in `engine/source/materials/mat/matuser/`. This routine takes strain increments (`dxx`, `dyy`...) and material properties (`PM`) as input and updates the stress tensor (`SIG`).
2.  **Register Law**: Modify `engine/source/materials/mat_share/mmain.F90`. Add a check for your material ID (e.g., `IF (mtn == 999)`) and call `sigeps_new`.

### B. Adding a New Element Formulation (`SOLID_NEW`)

Instead of creating a new element *topology*, it is standard practice to add a new *formulation* (integration scheme) for an existing element (e.g., 8-node Brick).

**Step 1: Define Formulation ID**
*   Choose an unused ID for `ISMSTR` (Solid Formulation Flag), e.g., `99`.

**Step 2: Engine - Force Calculation**
1.  **Create Routines**:
    *   `sdefo_new_form.F90`: Calculate Strain Rates (`D`) from Nodal Velocities.
    *   `sfint_new_form.F90`: Calculate Nodal Internal Forces (`F`) from Stress (`SIG`).
2.  **Register Formulation**: Modify `engine/source/elements/solid/solide/sforc3.F`.
    *   Inside the strain computation block, add: `IF (ISMSTR == 99) CALL SDEFO_NEW_FORM(...)`.
    *   Inside the force integration block, add: `IF (ISMSTR == 99) CALL SFINT_NEW_FORM(...)`.

## 5. Coding Standards

*   **Format**: Use Fixed Format (`.F`) for legacy files and Free Format (`.F90`) for new modules.
*   **Precision**: Always use `real(kind=WP)` (defined in `precision_mod`) instead of `real` or `double precision`.
*   **Modules**: Encapsulate new features in Fortran Modules to manage namespace and interfaces.
