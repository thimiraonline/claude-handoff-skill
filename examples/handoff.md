# handoff.md — Make large CSV report exports finish under 30 s
_Updated: 2026-11-18 17:40 · Session 3 · Status: IN PROGRESS · Branch/commit: fix/csv-export-timeout @ 9c41e2a_
_History: keep 10 snapshots · committed_

> Example only. A fictional project, filled in the way `/handoff update` writes a session-3 handoff.

## Since Last Handoff
- Planned (session 2, step 1): stream rows with a server-side cursor. Done; peak memory dropped from 2.1 GB to 180 MB.
- Planned (step 2): gzip the response. Done, but it moved the timeout instead of fixing it (see 05).
- Open question "can the proxy timeout be raised?" answered: no, ops keep nginx at 60 s.
- New risk materialised: `tests/test_export.py::test_large_export` is flaky on CI (3 of 10 runs time out).
- Priorities shifted: background job + download link is now the main path; streaming stays as the fast path for small reports.

## Stale References
- `export_utils.chunk_rows()` — named in session 2's 03, not found in the code now (removed in commit 7b20d1f when streaming replaced chunking).

## 01 THE GOAL
- Monthly sales reports (up to 1.2 M rows) must export to CSV without the "504 Gateway Timeout" users get today. Finance downloads these every month-end and currently asks engineering to run the export by hand.
- Done when: a 1.2 M-row export completes for the user in under 30 s of waiting (or hands them a download link), `test_large_export` passes 10 of 10 runs on CI, and memory stays under 500 MB.
- Constraints: nginx timeout stays at 60 s (ops decision). No new infrastructure beyond the existing Redis + RQ worker. Column order and headers must not change (finance macros depend on them).

## 02 CURRENT STATE
- Works: reports up to 300 k rows stream directly in 11–14 s (verified: `make bench ROWS=300000`, 3 runs).
- Works: `ReportExportJob` enqueues on RQ and writes `exports/<job_id>.csv.gz`; verified locally with 1.2 M rows in 41 s.
- Broken: the download endpoint `GET /reports/exports/<job_id>` returns 404 for finished jobs on staging. Repro: `curl -i https://staging.example.test/reports/exports/<job_id>` after the job shows `finished`. Local works, so likely the storage path (see Open Questions).
- Broken: `test_large_export` flaky on CI (3/10 timeouts at 60 s).
- Progress: streaming ✅ · background job ✅ · download endpoint 🟡 (staging 404) · frontend polling ⬜ · CI test fix ⬜

## 03 FILES INVOLVED
### Source
- `app/reports/export.py` — CSV writer; `stream_report_csv()` uses a server-side cursor — [modified this session]
- `app/reports/jobs.py` — `ReportExportJob.run()`, writes gzip to `EXPORT_DIR` — [new]
- `app/reports/routes.py` — `POST /reports/<id>/export` (enqueue), `GET /reports/exports/<job_id>` (download) — [needs changes]
- `app/config.py` — `EXPORT_DIR`, `STREAM_ROW_LIMIT = 300_000` — [modified this session]
### Tests
- `tests/test_export.py` — `test_stream_small`, `test_large_export` (flaky), `test_job_writes_file` — [needs changes]
### Config
- `deploy/staging.env` — sets `EXPORT_DIR=/tmp/exports` — [read only]
### Data & results
- `bench/results_2026-11-18.csv` — timings for 50 k / 300 k / 1.2 M rows

## 04 WHAT CHANGED
### Session 3 — 2026-11-18
- `app/reports/jobs.py` → new `ReportExportJob` (RQ) that streams to `exports/<job_id>.csv.gz` → exports over the 60 s proxy limit can't be synchronous
- `app/reports/routes.py` → reports over `STREAM_ROW_LIMIT` return `202` + `job_id` instead of streaming → keeps small exports instant
- `app/config.py` → added `STREAM_ROW_LIMIT = 300_000` → threshold from bench (300 k rows ≈ 14 s, safe margin)
- `tests/test_export.py` → added `test_job_writes_file`
### Earlier sessions (summary)
- Session 1: reproduced the 504 with a 1.2 M-row fixture; profiled: 78% of time in building the full list in memory.
- Session 2: replaced list building with a server-side cursor (`stream_report_csv`); removed `chunk_rows()`; memory 2.1 GB → 180 MB; tried gzip (failed, see 05).
### Temporary hacks to clean up
- `app/reports/jobs.py:58` — `print(f"job {job_id} done")` debug line
- `tests/test_export.py:91` — `@pytest.mark.skip` on `test_large_export` locally (remove once CI fix lands)

## 05 WHAT FAILED + WHY ⚠️ DO NOT REPEAT
- **Approach:** raise gunicorn `--timeout` to 300 s (session 1). **Result:** still 504 at 60 s. **Why:** nginx in front cuts at 60 s regardless; ops won't change it. **Status:** DEAD END — RULED OUT (session 1)
- **Approach:** `chunk_rows()` paging with LIMIT/OFFSET in 10 k batches (session 1). **Result:** 1.2 M rows took 212 s; later pages slower each time. **Why:** OFFSET scans all skipped rows. **Status:** DEAD END — RULED OUT (session 1)
- **Approach:** gzip the streamed response (session 2). **Result:** 1.2 M rows 58–66 s, still over 60 s on 4 of 6 runs. **Why:** CPU cost of gzip in the request thread; the DB is not the bottleneck any more. **Status:** DEAD END — RULED OUT (session 2)
- **Approach:** add an index on `sales(report_id, created_at)` (session 2). **Result:** no change (query already used `ix_sales_report`). **Status:** DEAD END — RULED OUT (session 2)
- **Approach:** run the job export with pandas `to_csv` (session 3). **Result:** 1.2 M rows used 1.6 GB memory. **Why:** loads the frame whole. **Status:** DEAD END — RULED OUT (session 3)

## KEY DECISIONS
- Background job + download link for big reports; streaming only up to 300 k rows — rejected: one path for everything (big exports can't fit in 60 s), raising proxy timeout (ops said no) (session 3)
- Store exports as `.csv.gz` on disk, delete after 24 h — rejected: S3 (no new infrastructure allowed) (session 3)
- Server-side cursor instead of ORM objects — rejected: LIMIT/OFFSET paging (see 05) (session 2)

## EVIDENCE & DATA
| Rows | Before (s) | Streaming (s) | Background job (s) | Peak memory |
| --- | --- | --- | --- | --- |
| 50 k | 9.8 | 2.1 | — | 60 MB |
| 300 k | 61 (504) | 13.7 | — | 120 MB |
| 1.2 M | 504 at 60 | 52–58 | 41 | 180 MB |
- CI flake: `test_large_export` 3 of 10 runs > 60 s on the shared runner (local: 10 of 10 pass in ~45 s).
- Raw timings: `bench/results_2026-11-18.csv`.

## USER FEEDBACK & PREFERENCES
- "Finance must not see any change in the CSV columns. Their macros break." (session 1)
- "Don't add S3 or anything new to deploy." (session 2)
- "A download link is fine, they already get emails for other reports." (session 3)
- "Keep small exports instant, that's 90% of usage." (session 3)
- Prefers small commits per step, with the bench numbers in the commit message.

## 06 NEXT STEP
1. Fix the staging 404: compare `EXPORT_DIR` between `app/config.py` and `deploy/staging.env` (`/tmp/exports`), and check whether the RQ worker and the web app run in separate containers with separate `/tmp`.
2. Add frontend polling: after `202`, poll `GET /reports/exports/<job_id>/status` every 3 s and show the download link.
3. Fix the CI flake: mark `test_large_export` to use 300 k rows on CI, keep 1.2 M for `make bench`.
4. Add the 24 h cleanup task for `exports/`.
5. Remove the temporary hacks in 04.

## RISKS & OPEN QUESTIONS
- Risk: if web and worker don't share a volume on staging, the download design needs a shared path (ask ops before changing deploy files).
- Question: does production mount a shared volume for the app and worker containers? (needs the user / ops)
- Question: should finance get an email when the export is ready, or is the in-page link enough?

## QUICK START
    # Key files to read first
    app/reports/routes.py  app/reports/jobs.py  app/config.py  deploy/staging.env
    # Verify current state
    make test && make bench ROWS=300000
    # Next action
    Diff EXPORT_DIR handling between web and worker on staging (06 step 1)

## RESUME INSTRUCTIONS
1. Read this file fully.
2. Check the files in 03; flag any drift from this handoff.
3. Do NOT retry anything in 05 unless the user says so.
4. Read the key files, then 2–3 adjacent files not listed (configs, shared utils): this file covers what the last session focused on, not everything that matters.
5. Continue from 06, step 1, after the user's go-ahead.
