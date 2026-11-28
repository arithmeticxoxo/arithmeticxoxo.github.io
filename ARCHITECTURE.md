# LOSTNFOUND – Architecture and diagrams

These diagrams document the current prototype implementation. The simulator is implemented in `app.js`; these are conceptual class/data relationships rather than compiled Java classes.

## Class / component diagram

```mermaid
classDiagram
  class LostNFoundApp {
    +currentUser
    +listings
    +signIn(email, password)
    +signUp(email, password, name)
    +loadListings()
    +publishListing(item)
    +subscribeListings()
  }
  class SupabaseClient {
    +Auth
    +PostgreSQLItems
    +RealtimeChannel
  }
  class ItemListing {
    +UUID id
    +UUID user_id
    +String title
    +String type
    +String category
    +String description
    +String location
    +Date item_date
    +String contact
    +String status
    +DateTime created_at
  }
  class StoryKernel {
    +Integer time
    +String mode
    +List processes
    +List readyQueue
    +List kernelLog
    +boot()
    +step()
    +systemCall()
    +snapshot()
    +restoreTime()
  }
  class ProcessControlBlock {
    +Integer pid
    +String state
    +Integer priority
    +Integer arrival
    +Integer burst
    +Integer remaining
    +Object registers
    +Integer parent
    +List children
    +List threadStates
  }
  class ThreadControlBlock {
    +String name
    +String state
    +String privateRegister
  }
  class Scheduler {
    +selectFCFS(readyQueue)
    +selectSJF(readyQueue)
    +selectRoundRobin(readyQueue, quantum)
    +selectPriority(readyQueue)
  }
  class TimeMachine {
    +List snapshots
    +saveSnapshot()
    +restore(index)
  }
  LostNFoundApp --> SupabaseClient : uses
  SupabaseClient --> ItemListing : reads/writes
  StoryKernel o-- ProcessControlBlock : manages
  ProcessControlBlock o-- ThreadControlBlock : contains
  StoryKernel --> Scheduler : dispatches through
  StoryKernel --> TimeMachine : records state in
```

## PCB and TCB shapes

```text
PCB {
  pid: integer
  name: string
  state: NEW | READY | RUNNING | WAITING | TERMINATED
  priority: integer
  arrival: integer
  burst: integer
  remaining: integer
  registers: { PC: integer, ACC: integer }
  firstStart: integer | null
  completion: integer | null
  waiting: integer
  turnaround: integer
  ioAt: integer
  ioFor: integer
  ioRemaining: integer
  parent: integer | null
  children: integer[]
  threadStates: TCB[]
}

TCB {
  name: string
  state: READY | RUNNING | WAITING | JOINED | TERMINATED
  privateRegister: string
}
```

Shared thread resources: the process's LostNFound item-case data and status. Private thread resources: the worker's program/execution state and working register.

## Scheduling flowchart

```mermaid
flowchart TD
  A[Boot LostNFound Kernel] --> B[Register item service processes]
  B --> C{Any process ready?}
  C -- No --> D[Advance clock and check arrivals or I/O]
  D --> C
  C -- Yes --> E[Select using FCFS, SJF, RR, or Priority]
  E --> F[Dispatch process and update context switch]
  F --> G[Execute one CPU time unit]
  G --> H{Process outcome?}
  H -- Finished --> I[Mark TERMINATED]
  H -- I/O request --> J[Move to WAITING]
  H -- RR quantum expired --> K[Move to READY]
  H -- Continue --> L[Keep RUNNING]
  I --> M[Update Gantt, metrics, log, snapshot]
  J --> M
  K --> M
  L --> M
  M --> N{All terminated?}
  N -- No --> C
  N -- Yes --> O[Kernel idle]
```

## Architectural notes

- Presentation layer: `index.html` and `styles.css`.
- Application layer: `app.js` handles authentication, CRUD, themes, simulation, and rendering.
- Data layer: Supabase Auth and the `public.items` PostgreSQL table.
- Access pattern: public SELECT; authenticated owner-only INSERT, UPDATE, and DELETE using RLS.
- Realtime: `postgres_changes` on `public.items` triggers a reload of the listing board.
- Local fallback: localStorage is for a single-browser demo only and does not provide cross-device synchronization.
