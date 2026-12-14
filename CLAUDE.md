# CLAUDE.md — starting point for a new session

The `prosumer` library (`src/prosumer/`: day-ahead forecasting, diagnostics and economics of PV generation and
household consumption) and the research around it: the TCC, the forecasting benchmark, the future master's.
GitHub `JoaoCarlos134/prosumer` (PUBLIC since 2026-11-04, AGPL-3.0-only; the full original history, plant data
included, is the private `prosumer-private`; the private `prosumer-old` is the scrubbed pre-recreate copy). The
user (João Carlos Jachenski Junior) works in English with Claude. The LIBRARY (`src/prosumer/`, `tests/`,
README, pyproject, `docs/library/`) is in English; project docs (`docs/projeto`, `docs/proposta`), benchmark
scripts and their comments stay in Portuguese (code comments without accents): keep that convention there.

This file holds the rules and the current state. **The plan is README "Versions and roadmap"** (the only one for
the library; the thesis has its own, `tcc/PLANO.md`, private). `docs/REPO_MAP.md` is the map of the whole repository
(every part, its main functions, where each piece of data comes from and goes). The dated diary of 05/10-07/12/2026
(every run, pilot, environment fix and decision, with numbers) is `docs/projeto/HISTORICO.md` (moved verbatim from
here on 17/10 and 11/12): look there for the history of anything below. Keep only the latest "Where to continue"
here; move the older one to HISTORICO when writing a new one.

## Ground rules

- **Plant data is NOT in this repo (since 2026-11-04) and must never come back.** The plant series came to the
  user through his teacher, who is responsible for them; publishing needs his explicit written permission. To
  make the repo public, every per-hour plant file was removed from the WHOLE history with `git filter-repo`
  (173 paths: `dados/usinas_horario.parquet`, every `*__usinas__*` / `horizonte_usina_*` forecast and pilot,
  `Emb-redes__usinas.npz`, both `dias_exemplo_cascavel.png`); `.gitignore` now blocks them, so a re-sync from
  the private source cannot re-add them. Kept on purpose: aggregate metrics, ranking figures, legacy metric CSVs, the
  `.tflite` models, and the public Open-Meteo forecasts at the rounded sites. The full original history,
  plant data included, is in the PRIVATE repo `JoaoCarlos134/prosumer-private` and in a
  private backup (`CLAUDE.local.md`). GitHub kept the rewritten-away commits
  reachable by SHA, so the GitHub repo itself was recreated the same day: the old one is `prosumer-old`
  (private; never make it public), the current `prosumer` has only the clean history. Tests and scripts that need
  the plant files skip without them. Owner names were replaced by city ("Usina Cascavel", "Usina Curitiba");
  Cascavel coordinates rounded to 2 decimals (-24.83, -53.65); Curitiba's are the city's. Never reintroduce
  names or exact coordinates. The name map is private
  (`CLAUDE.local.md`), never copied here. **Every clone made before
  2026-11-04 has the old history: re-clone it, or purge it as one clone was on 2026-11-16 (`reset --hard`
  to the new `origin/main`, delete every old branch/worktree/remote and the old `v0.1.0` tag, refetch tags,
  `reflog expire` + `gc --prune=now`; restore the plant files from the old history into the ignored paths first
  if still needed). Old work lives only in `prosumer-private`; never fetch it into a working clone. A purged
  clone gets a local `.git/hooks/pre-push` that refuses any push whose history ever touched `usinas_horario.parquet`.**
- **Licence: AGPL-3.0-only (decided 2026-11-04).** The path recorded on 19/10 (AGPL-3.0 + dual licensing,
  product layer closed, an exception for `embedded` output) was followed; "-only" rather than "-or-later" so
  the author, as sole copyright holder, keeps control of future terms for dual licensing. Rejected: MIT and
  Apache-2.0 (would let anyone close a fork, which dual licensing needs to prevent). Still open from 19/10,
  before PyPI: the employer's ownership (Lei 9.609 art. 4), the university's IP rules. An employer is involved ONLY
  if the user formally ties the project to one of its projects.
- **Audience (decided 2026-10-09): international core + Brazilian layer.** English code and main docs (power
  sector worldwide + research/dev community), plus a Brazilian economics module (ANEEL, bandeiras, tarifa
  branca, Lei 14.300) and a Portuguese guide. The user wants the option of a master's/doctorate abroad. The
  rename to English was DONE on 2026-10-09 (package `prosumer`, free on PyPI that day; recheck before
  publishing). Name map old -> new: top of `docs/proposta/PROPOSTA_BIBLIOTECA.md`. New library code is
  written in English; the benchmark keeps its Portuguese files and CSV columns (`metricas.csv` unchanged).
- **Every bug fix ships with a regression test (decided 2026-10-15).** In the library (`src/prosumer`,
  `examples`), a fix includes a test that reproduces the bug (fails before the fix, passes after), in the
  same commit. Test the bug actually hit plus its obvious neighbour; no retroactive tests for old bugs
  unless that code is touched again. Pilots and one-off benchmark scripts are exempt (their record is the
  saved output and the write-up).
- **Nada sob medida para os nossos dados (decidido 16/10/2026).** A biblioteca e o aplicativo tem de ler e fazer
  tudo para QUALQUER sistema: outras marcas de inversor (nao so Fronius Solar.web), outros paineis e telhados,
  medidores, resolucoes, hemisferios e climas. Fronius, as duas usinas do Parana e as casas de Dingle sao so as
  amostras que temos. Codigo de marca = adaptador fino que devolve o `EnergySeries` generico; o nucleo nunca supoe
  marca. Constante medida nos nossos sitios (`outlook.TRUST`/`SKILL`, `diagnostics.PENALTY`, limiares de dia claro,
  do relogio) fica DECLARADA como "medida em X" e vira parametro, nao padrao escondido; validar, quando der, num
  sitio/fonte que nao serviu para escolhe-la. Leitor novo ganha teste com amostra do formato REAL (o leitor do
  Fronius, escrito de suposicoes, recusava todo arquivo real: unidades `[Wh]`).
- **The 20 houses** (`casas`, H1-H20) are the public dataset of Khadem et al. (2024), "Comprehensive Dataset
  on Electrical Load Profiles for Energy Community in Ireland", Scientific Data, doi:10.1038/s41597-024-03454-2
  (figshare doi:10.6084/m9.figshare.c.6829134). Dingle Peninsula, Ireland (Europe/Dublin, with DST), 2020,
  1-min. Licence **CC0**: they can be published and used as real example data — cite the paper.
  (Identified 2026-10-07; before that they were treated as unknown origin and kept private.)

## Layout

- `docs/proposta/` — `PROPOSTA_BIBLIOTECA.md` (8 modules, where each comes from). The TCC proposal and plan
  (PDFs, their generator) are private since 2026-11-16 (`CLAUDE.local.md`).
- `docs/projeto/` — the project's records (Portuguese); `LEIA-ME.md` there says which are live
  (`PILOTOS_F1_F2.md`: every gate and result; `REVISAO_TESTES_2026-11-16.md`: the server plan) and which are dated
  records (`HISTORICO.md`, the old plans of September-October).
- `docs/literatura/` — `Visao_geral_modelos_previsao.xlsx` (127 models found, which were tested and why the
  rest weren't, no results), `Modelos_previsao_geracao_consumo.xlsx` (same survey with a results column),
  references, review draft `smart_buildings.docx`.
- `experimentos/testes_previsao/` — the forecasting benchmark (details below). `LEIA-ME.md` there is the
  v2 write-up (rewritten 2026-10-06), with the protocol, the final numbers and the six defects fixed
  along the way; `ambientes/LEIA-ME.md` has the install deviations each of the six envs needs.
- `webapp/` — the TCC's site (FastAPI over `prosumer.app.run` + React/ECharts page; standalone exe planned):
  `webapp/README.md` has its layout, how to run it and its to-do (the UI plan of 16/11 and "Left").
- `tcc/` — the thesis (gitignored until the author publishes it): `PLANO.md`, the draft, and `referencias/`
  (the literature reviews, their PDFs and analyses).
- `legado/` — the project's original scripts (ia_solar analysis, modelling base, TFLite models, ANEEL
  tariffs, graph scripts). Reference only: raw 5-min data are private, so most won't run here.
  Some file names were changed by the anonymization (e.g. `*_curitiba*` scripts).

## The forecasting benchmark (`experimentos/testes_previsao/`)

Task: forecast the next day's 24 hourly values, issued at 00:00. Protocol lives in `scripts/comum.py`.
Cases: `usinas` (Cascavel 3.96 kWp + Curitiba ~9.6 kWp, test 2025-08-01→2026-05-31), `casas_prod`
(10 houses with PV), `casas_cons` (20 houses; test 2020-10-01→12-31). Skill = 1 − RMSE/RMSE of the reference
(clear-sky persistence for plants, "same as yesterday" for houses); 95% CI by day bootstrap.

Regimes (plants only beyond A):
- **A** history only. **B** + NASA weather of the day itself (perfect forecast, a ceiling).
- **C** + the real day-ahead NWP forecast (ECMWF IFS 0.25°, Open-Meteo Previous Runs, `*_previous_day1`),
  in training and test. Archive starts 2024-03-06, so C trains from 2024-03-07. Value labelled h+1 covers
  hour h. Diagnostics: `B-curto` (B with C's short training), `C-gfs` (GFS instead of ECMWF).

**Protocol v2 (2026-10-05):** rolling origin — every trained model is retrained from scratch at each fold
start (plants: 5 folds of 61 days; houses: 3 of ~31 days); identical batch settings for all networks;
regime C added. `05_avalia.py` writes metrics per fold, Diebold–Mariano vs the best model with Holm
correction (`dm_vs_melhor.csv`), and between regimes (`dm_regimes.csv`). v1 (single cut) is kept in
`resultados_v1_corte_unico/` for reference.

Pipeline (run from `scripts/`):

    02_referencias.py            references, linear physics, LightGBM (all regimes, all folds) — DONE in v2
    03_fundacionais.py           zero-shot foundation models (A/B done in v1, unchanged; C done in v2)
    03b_moirai.py                Moirai 2.0 (moirai env)
    04_redes_treinadas.py        trained networks; skips anything already in resultados/tempos_redes_*.json
    03c_fundacionais_lote2.py    batch 2 foundation models (lote2 / lote2_hf / moirai envs)
    07_ensemble.py → 05_avalia.py → 06_figuras.py
    05b_resolucao.py             metricas em 4 resolucoes (hora, dia/noite, pico 17-21 h, dia); roda no ambiente da
                                 BIBLIOTECA (usa prosumer.metrics.by_resolution) e confere o skill por hora
    atualiza.py                  ONE command for everything derived from saved forecasts: 07 -> 05 -> 06 -> 05b ->
                                 both spreadsheets -> regression test, each in its env (~1 min). Use after any new model
    redes_proprias.py            SparseTSF, ResNet-1D, CycleNet + their training loop, shared by 04 and the pilots
    piloto_*.py, piloto_comum.py step-A / F2 pilots; outputs in resultados/pilotos/, never in metricas.csv
    historico/                   finished one-off queues (roda_v2, roda_lote2, roda_B, ...): record only, don't rerun
    08_previsao_tempo.py         re-downloads the Open-Meteo forecast archive (already in dados/)
    09_clima_casas.py            measured weather of the houses (Dingle station, figshare CC0) -> dados/clima_casas_horario.parquet
    01_prepara_dados.py          builds dados/*.parquet from the private raw data — runs only where they are

Environments: six (`previsao`, `previsao_gpu`, `lote2`, `lote2_hf`, `moirai`, `classicos`), frozen in `ambientes/*.txt` (see `ambientes/LEIA-ME.md` for uv commands). Scripts
expect them in `~/.venvs/<name>` (override with `VENVS`). `previsao` runs almost everything.

Benchmark results and findings (v2, 57 models, 260 rows of `resultados/metricas.csv`): `experimentos/testes_previsao/LEIA-ME.md`;
the state of 06/10 and its findings are in `docs/projeto/HISTORICO.md`. Pilots: `docs/projeto/PILOTOS_F1_F2.md`
(gate committed before every run; outputs in `resultados/pilotos/`, never in `previsoes/`).

## Machines

Which machines exist, their environments and how to run the tests on each, the private raw data and the
compute server: `CLAUDE.local.md` (gitignored, copied by hand to each machine). **No tracked file names the
employer, a machine, a server or a private path** (decided 2026-11-16, the repo is public): write "a CPU-only
machine", "a GPU", "the private raw data", "a compute server". Library tests: `pytest -n 6` in the library env.

## How to work here (the user's standing rules)

- **One numbering for all plans (decided 2026-11-25).** Every step, pilot, server run and plan is a version
  (`MAJOR.MINOR.PATCH`, left = bigger change) in README "Versions and roadmap": done and planned in one table each.
  New work gets a planned version there (MINOR if it changes a default or adds a capability, PATCH otherwise),
  never a new letter code (E, F, A, V, C, P, G and the numbered UI items are retired; README "Old labels" maps
  them). When a version is finished, move its row to "Done" with the date and the README status line. Rejected:
  the user's literal `v0.021` (PEP 440 reads it as 0.21); kept `0.x.y`, continuing the `v0.1.0` tag. Private
  details of a planned item stay in `CLAUDE.local.md`, under the same version number.
- **The TCC text lives in `tcc/` (gitignored, decided 2026-11-25)** until the author decides to publish it: plan in
  `tcc/PLANO.md` (UFPR EE rules, norms in force: NBR 14724:2024, 6023:2025, 10520:2023; template `eekBR/ufpr-abntex`),
  draft in `tcc/rascunho/`. Every reference verified by DOI before entering the .bib; plant data only as aggregates.
- **Library first.** The end product is the library and, on top of it, the app (the TCC). Papers are
  by-products. Generation (PV) forecasting is the main thing; consumption matters more to utilities. Never
  trade speed for a small skill gain: heavy foundation models stay opt-in (2026-10-16).
- **Pilot before any long run or method change**: a gate written and committed BEFORE the run, outputs in
  `resultados/pilotos/`, an honest record in `PILOTOS_F1_F2.md` (also when it fails). No model is dropped
  without study + evidence. Heavy runs at night; the day is for study, review, scripts and light tests.
- **Every bug fix ships with a regression test** (red before, green after, same commit), in `src/prosumer`
  and `examples`. Readers get a test with a sample of the REAL format.
- **Nothing tuned to our own data**: any brand, panel, roof, meter, step, hemisphere or climate must work.
  Brand code is a thin adapter returning an `EnergySeries`. A constant chosen on our sites is an argument with
  its origin declared (`docs/library/tuning.md`), validated where possible on a site that did not choose it.
- **Review after each step**: the `work-reviewer` agent (`.claude/agents/`), read-only, over the commit range.
  Builders: `library-builder`, `pilot-runner`. Keep subagents few (they count against the user's plan).
- **Before each commit**: `ruff check src tests`, `ruff format --check src tests`, mypy (all in the library
  env); the pre-commit hook runs them. On Windows, Python writes CRLF: the `mixed-line-ending` hook fixes it and
  fails the commit once, just add again. Commit messages end with the Co-Authored-By line.
- **Licence**: AGPL-3.0-only (2026-11-04, see Ground rules). Plant data stay out of the repo until the
  teacher's written permission.
- At 90% of the plan's token use: stop, update "Where to continue" below, commit and push.

## The library today (2026-10-17)

`prosumer` 0.1.0 tagged on 2026-10-12; everything since is in `docs/library/changelog.md`. Modules:
`analysis` (`analyze`, the report), `app` (`run`: the app's backend in one call, strict JSON out), `contracts`,
`protocol`, `metrics`, `forecast` (Naive, LightGBM(+Quantile), EmpiricalQuantiles, Chronos2, TiRex2, Toto2,
FlowState, each with a card), `postprocessing`, `physics`, `quality` (clock vs sun and clouds), `diagnostics`,
`outlook` (`forecast_ahead`, `best_windows`), `economics` (+ `brazil`: Lei 14.300, tarifa branca with PV),
`embedded` (C headers), `io` (auto, meter, fronius, pvdaq, open_meteo, nasa_power, geocode, aneel),
`provenance`, `data` (Dingle houses CC0, synthetic), `i18n` (every note/log line/person-facing error is a `Note`:
English text + template; `to_dict(lang="pt")`; the Portuguese catalog is `i18n/pt.py`, data only, and
`tests/test_i18n.py` fails when a `Note("...")` in the code has no translation: add it there). User guide in `docs/library/` (mkdocs; every example runs
in `tests/test_docs.py`), API reference generated from the docstrings. Example site: `examples/site_local/`.

Known open points (details in `docs/projeto/HISTORICO.md` and `PILOTOS_F1_F2.md`):
- Real Copel bills: without PV the energy is within +-5%; with compensation (GD I) the library bills ~21% less
  than paid (the tax on compensated energy above the minimum): needs detailed bills (none available now).
- The outlook's `trust`/`skill` are measured only in Parana; the PVDAQ pilot (17/10) checks the roof fit, the
  clock and the physical chain on US systems.
- Benchmark: AutoARIMA (F1 d) does not fit in memory on either machine with exogenous weather; TimeGPT waits
  for the author's decision (paid API, sends data: houses only, never the plants).
- The Curitiba NASA GHI of the benchmark is 1 h late (declared in LEIA-ME section 7; decided not to redo).

## The site (`webapp/`)

Its to-do list is `webapp/README.md`: "To do: the UI plan from the product review" (bugs 1-2 still open:
range whiskers and the flattened consumption band; the demo's speed; the preview image) and "Left". The user asked
on 26/10 to be consulted before any redesign of the pages. Functions worth adding and what a hosted beta needs are
listed there too; each is the author's decision.

## Where to continue (2026-12-11)

- **Ensemble collection stopped (09/12):** GitHub's schedule started it 11-12 h late, so no night there counts for
  P3 (only 02:00-03:59 UTC counts). Both workflows of `prosumer-ensembles` are disabled (`gh workflow enable` to
  undo). Next: the author sets up a free always-on cloud VM (cron 02:30 and 03:45 UTC, deploy key for that repo
  only); then re-enable `verifica` as the missing-day alert. The author said P3 is not essential for the TCC.
- **Literature review (11/12):** 195 papers of 2024-2026 read against the library; the roadmap's planned rows
  (0.8.1, 0.9.0, 0.10.0, 0.10.1, 1.x) now carry what they support, with DOIs. The analysis and the PDFs are private
  (`CLAUDE.local.md`). Nothing changed in the library. First steps it suggests: extend the P3 gate with the
  calibration arms BEFORE any ensemble data are analysed; then the 0.8.1 roof fit and trend/alarm pilots.
- **0.8.1 started (11/12, nothing committed in the library, no gate yet).** Step 1 done (diagnosis, scratch only):
  the PVDAQ pilot's time zones are RIGHT (production centre within +-0.6 h of the sun all year on every system, no
  jump at the DST changes; offsets follow each roof's azimuth; 1433 has the known irregular clock Aug-Oct; Cascavel
  -0.3 h). So the clock "failures" (2 of 6, Cascavel -1 h) are `quality.clock_offset` (the sun check) itself, while
  `analyze` also runs `clock_offset_weather` and prints both notes. Next: write the three gates in
  `PILOTOS_F1_F2.md` and commit before any run: (a) clock: the weather check (NASA GHI in the pilot cache) as the
  verdict when confident, sun check only as fallback; (b) roof: one declared candidate from doi:10.1016/j.solener.2026.115313
  (no intercept, Huber on relative residuals delta 0.1, zenith <= 75 deg and clear-sky GHI >= 250, >= 2 h each side
  of solar noon, clipping hours out, azimuth not reported below 10 deg, `reliable` by split-half agreement instead of
  R2), gate the old G1 (tilt +-10 deg in >= 4 of 6 PVDAQ) plus Cascavel (13 deg / 25); (c) trend: multi-year
  year-on-year on monthly clear-day index with a bootstrap interval, "not estimable" under 2 years, and the step
  note and penalty from injected steps/drifts. Papers read for this: P146, P151, P142 (clear-sky PLR unreliable in
  cloudy climates), P152, P135. Hong Kong dataset (doi:10.5061/dryad.m37pvmd99) is CC0, 296 MB, but Dryad's API
  now needs a login token. DOWNLOADED 14/12 and unpacked in `dados_publicos/hk_rooftop_pv/Dataset/`: 60 rooftop
  stations (5 min, 2021-2023), tilt and azimuth of each in `Metadata/*.ttl` (Brick), a 1-min on-site weather station.
  Use: ground truth for the roof-fit gate (b); also possible as an extra regime-B test (no regime C: the forecast
  archive starts in 2024).
- **Delivery package (14/12, outside the repo, private: carries plant data):** TiRex-2 chosen as the single model
  (the only one tied with the best in all 11 production tests; reproduces skill 0.355 / 0.369 exactly from a clean
  PyPI env). Standalone Portuguese folder with model, data, `rodar_tudo.py`, Word report and Excel annex; its
  location is in `CLAUDE.local.md`. Nothing in the library changed.
- **Still current from older notes:** the ensembles live in the public `prosumer-ensembles` (P3 counts only on-time
  nights; 15 so far); the plan of heavy runs for the compute server is `docs/projeto/REVISAO_TESTES_2026-11-16.md`
  with its queue `experimentos/testes_previsao/vm/FILA.md`; the private plant exports reach 15/11/2026, so V1 (a
  fresh test period) is unblocked. Older "Where to continue" notes (19/10-07/12): `docs/projeto/HISTORICO.md` part 2.
