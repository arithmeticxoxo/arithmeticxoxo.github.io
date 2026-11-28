# LOSTNFOUND

A responsive Lost & Found community board plus a LostNFound-themed Story Kernel OS simulator for ITEC 55 – Platform Technologies.

## What's included

### Community application
- Email/password sign-up and sign-in with Supabase Auth.
- Guest browsing mode for previewing the interface.
- Create, view, search, filter, edit, delete, and mark listings as returned.
- Public listings shared between browsers/devices through Supabase PostgreSQL.
- Supabase Realtime subscription refreshes the board when another device changes a listing.
- Five preset accent themes and a custom color picker (saved locally per device).
- Responsive layout for desktop and mobile.

### LostNFound Story Kernel simulator
- LostNFound Help Desk is the only scenario used in the simulator.
- Kernel boot and kernel activity log.
- User Mode / Kernel Mode indicator.
- System-call controls: create process, terminate process, create thread, join thread, I/O request, and yield CPU.
- PCB fields: PID, state, priority, arrival, burst, remaining time, registers, parent and child relationship, and completion information.
- Five-state process lifecycle: NEW, READY, RUNNING, WAITING, TERMINATED.
- TCB-style worker threads, with shared item-case data and private thread registers explained in the interface.
- FCFS, SJF, Round Robin (adjustable quantum), and Priority scheduling.
- Gantt timeline, ready queue, visible context switches, average waiting/turnaround/response metrics.
- Start, Pause, Step, Reset, decision explanation, and rewind to earlier simulation steps.
- Benchmark lab for CPU-heavy, short-CPU/I/O-oriented, and balanced workloads.
- Story ↔ OS mapping table and OS View / Story View toggle.

## Run locally

No build step is needed. This is a static HTML/CSS/JavaScript application.

1. Extract the ZIP.
2. Open `index.html` in a browser, or serve the folder with a local static server (recommended):

   ```bash
   python -m http.server 8000
   ```

3. Visit `http://localhost:8000`.
4. Without Supabase credentials, the app opens in Demo mode. Guest mode and the simulator work; demo listings are saved only in that browser's local storage. Local demo data is not shared across devices.

## Configure Supabase (required for real multi-device sharing)

1. Create a project at https://supabase.com.
2. In the Supabase dashboard, open **SQL Editor** and run all of `supabase.sql`.
3. In **Project Settings → API**, copy the Project URL and the public anon/publishable key. Never put a `service_role` or secret key in browser code.
4. Open `app.js` and replace the first two constants:

   ```js
   const SUPABASE_URL = 'YOUR_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY';
   ```

5. In Supabase **Authentication → URL Configuration**, add your deployed URL to Site URL / Redirect URLs as appropriate (for example `https://lostnfound25.netlify.app/**`).
6. For a classroom project, decide whether to require email confirmation. If confirmation is enabled, users must confirm their email before signing in.
7. Deploy the updated folder to Netlify. Upload the folder contents or connect the Git repository. The site must be redeployed after changing `app.js`.
8. Open the deployed site on two devices, sign in with separate accounts, and publish a test listing. It should appear on the other device after the Realtime event / refresh.

### Supabase security notes
- The SQL enables Row Level Security.
- Anyone can read public item listings; only the authenticated owner can insert, edit, or delete their own rows.
- The public anon/publishable key is designed for browser use with RLS. Do not expose the service-role key.
- Contact information is displayed to people viewing the listing. Only post contact details you are comfortable sharing with the community. A production deployment should add a private contact relay and moderation/reporting tools.
- If `alter publication supabase_realtime add table public.items` says the table is already included, that is okay; check **Database → Publications** and ensure `items` is enabled for `supabase_realtime`.

## Deployment to the existing Netlify site

The requested URL is `https://lostnfound25.netlify.app`. This source package does not have access to your Netlify account and cannot publish to it directly. To update the existing site:

1. Download and extract this ZIP.
2. Configure Supabase as above.
3. In Netlify, open the site `lostnfound25` and deploy the contents of this `LOSTNFOUND` folder using your existing deploy workflow (manual deploy or connected Git repository).
4. Confirm the deployed URL and test with two devices.

If your existing site uses a connected Git repository, replace the repository's site files with these files and push the update instead of creating a second Netlify site.

## Project structure

```text
LOSTNFOUND/
├── index.html       Main UI and page structure
├── styles.css       Responsive layout, components, and theme styling
├── app.js           Auth, listings, Supabase integration, themes, OS simulator
├── supabase.sql     Database table, indexes, RLS policies, Realtime publication
├── ARCHITECTURE.md  Mermaid class diagram, PCB/TCB shapes, scheduling flowchart
├── PROJECT_MANUAL_DRAFT.pdf  Starter project manual with scenario map, user guide and benchmark data
└── README.md        Setup and deployment guide
```

## Technical choices and scope notes

- Framework: Vanilla JavaScript (ES2020+), HTML5, CSS3; Supabase JS v2 loaded from jsDelivr CDN. No bundler or framework install is required.
- Supabase is the real shared backend. The local demo fallback exists only to preview the app before credentials are configured; browser local storage cannot synchronize devices.
- The simulator is a teaching model, not a real operating system. A deadlock monitor demonstrates a sample circular-wait situation and recovery recommendation; it is not a general-purpose lock manager. It simulates one CPU and a simplified I/O wait. Scheduling algorithms and benchmark calculations are implemented in the app's own JavaScript.
- The benchmark uses predefined CPU burst/arrival/priority workloads. Its I/O-heavy workload is represented by shorter CPU bursts; it does not model disk device contention in the benchmark calculation.
- Thread controls illustrate create/join and shared/private resources. The core CPU scheduler schedules processes, not independent threads.
- Time Machine restores recorded simulation snapshots. Use Reset to start a fresh run after changing the scheduling algorithm or quantum.

## Suggested acceptance test checklist

- [ ] Create a user and sign in.
- [ ] Sign out and sign back in.
- [ ] Post a lost item and a found item.
- [ ] Open the site on another device and confirm the posts are visible.
- [ ] Edit and delete your own listing; verify another account cannot do so.
- [ ] Search and filter by listing type and category.
- [ ] Change the accent color and reload the page.
- [ ] Run each of the four scheduling algorithms.
- [ ] Use Start, Pause, Step, Reset, Why, and Time Machine.
- [ ] Try all six system-call controls and switch User/Kernel Mode.
- [ ] Run the workload benchmark and compare its results.

## ITEC 55 documentation items still to prepare

The PDF project brief also asks for a separate comprehensive documentation file containing full class diagrams, PCB/TCB data model shapes, algorithm flowcharts, screenshots and a user manual, measured experimental results and analysis, member contribution breakdown, and an AI-use disclosure. This package includes `ARCHITECTURE.md` and `PROJECT_MANUAL_DRAFT.pdf` as documentation starters, including a scenario mapping, conceptual class diagram, PCB/TCB shapes, scheduling flowchart, user guide, and benchmark output for the predefined workloads. The manual still needs your actual screenshots, verified team member contributions, and final tests from the deployed build. Add those after the team tests the deployed system. The AVP is a separate 8–10 minute presentation, and each member must speak.
