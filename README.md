# PentAGI on PillDrops

Run [PentAGI](https://github.com/vxcontrol/pentagi), the open-source AI penetration testing agent, in its own isolated machine. PentAGI plans the test, runs tools like nmap and sqlmap inside containers, and writes a report. On PillDrops all of it runs inside one sandbox, so nothing touches your laptop.

See [`sample-report.md`](sample-report.md) for a real report from a scoped run against a bundled vulnerable app.

[![Run on PillDrops](https://img.shields.io/badge/Run%20on-PillDrops-111?style=for-the-badge)](https://pilldrops.com/run?repo=pilldrops-oss/pentagi-on-pilldrops)

## Run it

1. Click **Run on PillDrops** and sign in. The deploy page opens with this repo and its settings filled in.
2. Under **Environment variables**, add `ANTHROPIC_API_KEY=<your key>`. `OPEN_AI_KEY` or `GEMINI_API_KEY` work too.
3. Click **Create sandbox**. The first start downloads about 6.5 GB of images and takes a few minutes.
4. Open the preview and sign in as `admin@pentagi.com`. The password is generated on first start; read it with:

   ```sh
   pilldrops exec <sandbox-id> -- cat pd-repo/admin-password.txt
   ```

## What it needs

4 vCPU, 8 GB of memory and 60 GB of disk, which is the **Large** plan or higher. PentAGI unpacks its images and a full Kali toolset to around 25 GB, and each scan needs room on top of that, so smaller plans run out of disk mid-scan. See [pricing](https://pilldrops.com/pricing).

## Test only what you own

Point PentAGI only at systems you own or have written permission to test. Scanning anything else is illegal in most countries and breaks the PillDrops terms. To try it safely, start a deliberately vulnerable app in the same sandbox and test that.

## How it works

`pilldrops.json` picks the `docker` template and runs `start.sh`, which:

- downloads PentAGI's `docker-compose.yml` for a pinned release and writes a `.env` with fresh random secrets
- starts PentAGI listening inside the sandbox only, replaces the default admin password, then opens it on port 8443
- turns off PentAGI's own TLS, since the PillDrops preview already serves HTTPS

## License

MIT for this repo. PentAGI has its own license and terms.
