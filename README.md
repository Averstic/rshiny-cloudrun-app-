# R Shiny on Cloud Run

A deliberately tiny Shiny app — a histogram of R's built-in `faithful` dataset
with a slider for the bin count — plus a Dockerfile that runs it on Cloud Run.

## Files

| File         | What it is                                          |
| ------------ | --------------------------------------------------- |
| `app.R`      | The whole app: `ui`, `server`, `shinyApp(ui, server)`. |
| `Dockerfile` | `rocker/r-ver` + shiny, listening on `$PORT`.        |

## Run it locally

With R installed:

```bash
R -e "shiny::runApp('.', port = 8080)"
```

Or with Docker, which needs no local R:

```bash
docker build -t shiny-app .
docker run --rm -p 8080:8080 shiny-app
```

Then open http://localhost:8080.

## Deploy to Cloud Run

```bash
gcloud run deploy shiny-app --source . --region europe-west1
```

Two things matter for Cloud Run specifically, and both are already handled in
the `Dockerfile`:

- **Bind to `0.0.0.0`**, not `127.0.0.1`. A container listening only on
  loopback fails every health check.
- **Read the port from `$PORT`** rather than hardcoding 8080. Cloud Run
  chooses the port and injects it.

### Websockets and sessions

Shiny keeps a websocket open per user and holds session state in the R
process, which sits awkwardly with a request-scoped autoscaler. If you put
real traffic on this:

- Set `--session-affinity` so a user's requests keep landing on the same
  instance.
- Set `--min-instances=1` if you don't want the first visitor after an idle
  period to wait for a cold start — R images are large and slow to boot.
- Raise `--timeout` (default 300s); an idle open websocket can otherwise be
  cut mid-session.

Without those, a single-user demo works fine but a session can drop when the
autoscaler moves you.
