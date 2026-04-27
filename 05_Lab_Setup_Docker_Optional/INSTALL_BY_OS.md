# Install guide by OS — **Optional self-hosted (Docker) mode**

> **v3.1 default path is Google Colab — see the Student Quick Start.**
> This guide is for cohorts that cannot use Colab (corporate IT block,
> offline venue, air-gapped lab) or for students who want the full
> on-prem experience. Nothing in the v3.1 curriculum requires it.

This stack runs everything inside Docker containers. You do not need to
install Python, Java, or Elasticsearch on your host.

Requirements (all OSes):
- 16 GB RAM minimum (8 GB works but Labs 3, 11, 12 will be slow)
- 40 GB free disk
- Docker Desktop 4.x or Docker Engine 24+
- Git
- A web browser (Chrome, Firefox, or Safari)

---

## macOS (Apple Silicon or Intel)

1. Install Docker Desktop: https://www.docker.com/products/docker-desktop/
2. Open Docker Desktop once so it initializes. In Settings → Resources,
   allocate at least 8 GB RAM and 4 CPUs to Docker.
3. Install git if you don't have it. The easiest path:
   `xcode-select --install`
4. Clone the workshop repo:
   ```
   git clone <repo-url> ai-cybersec-workshop
   cd ai-cybersec-workshop/Lab_Setup
   ```
5. Copy the env template and add your API key (or set USE_MOCK_LLM=true):
   ```
   cp .env.example .env
   open -a TextEdit .env
   ```
6. Bring up the stack:
   ```
   chmod +x setup.sh teardown.sh
   ./setup.sh
   ```
7. Open Jupyter at http://localhost:8888 in your browser.

Apple Silicon note: most images are multi-arch. If you see
"no matching manifest for linux/arm64", add `platform: linux/amd64`
under the affected service in `docker-compose.yml` — it will run via
Rosetta 2.

---

## Windows 10/11

1. Enable WSL 2 (if not already): open PowerShell as Administrator and run:
   ```
   wsl --install
   ```
   Reboot when prompted.
2. Install Docker Desktop with the WSL 2 backend:
   https://www.docker.com/products/docker-desktop/
3. Install Git for Windows: https://git-scm.com/download/win
4. Open the Ubuntu (WSL 2) shell and clone into your WSL home, not into
   `/mnt/c/...` — performance is much better:
   ```
   cd ~
   git clone <repo-url> ai-cybersec-workshop
   cd ai-cybersec-workshop/Lab_Setup
   ```
5. Copy and edit the env file (still inside WSL):
   ```
   cp .env.example .env
   nano .env
   ```
6. Bring up the stack:
   ```
   chmod +x setup.sh teardown.sh
   ./setup.sh
   ```
7. Open Jupyter at http://localhost:8888 in your browser.

Common Windows gotchas:
- Port 8888 in use → close Jupyter running on the host, or change the
  `ports:` mapping in `docker-compose.yml`.
- Docker says "resource unavailable" → increase memory in Docker Desktop
  Settings → Resources.
- `setup.sh` line-endings errors → run `dos2unix setup.sh teardown.sh`
  (install with `sudo apt install dos2unix` inside WSL).

---

## Linux (Ubuntu 22.04 / Debian 12 / Fedora 39)

1. Install Docker Engine using the official script:
   ```
   curl -fsSL https://get.docker.com | sudo sh
   sudo usermod -aG docker $USER
   newgrp docker
   ```
2. Install Docker Compose plugin (if not bundled):
   ```
   sudo apt install docker-compose-plugin
   # or on Fedora:
   sudo dnf install docker-compose-plugin
   ```
3. Clone and set up:
   ```
   git clone <repo-url> ai-cybersec-workshop
   cd ai-cybersec-workshop/Lab_Setup
   cp .env.example .env
   $EDITOR .env
   chmod +x setup.sh teardown.sh
   ./setup.sh
   ```
4. Open Jupyter at http://localhost:8888.

Elasticsearch on Linux needs one kernel tweak (one-time):
```
sudo sysctl -w vm.max_map_count=262144
# Persist across reboot:
echo 'vm.max_map_count=262144' | sudo tee -a /etc/sysctl.conf
```

---

## Verify your setup

After `./setup.sh` finishes, all five checks should pass:

```
curl -s localhost:9200 | head -c 200     # Elasticsearch JSON response
curl -s -o /dev/null -w "%{http_code}\n" localhost:5601   # expect 200 (Kibana)
curl -s -o /dev/null -w "%{http_code}\n" localhost:8888   # expect 200 (Jupyter)
curl -s -o /dev/null -w "%{http_code}\n" localhost:8080   # expect 200 (DVWA)
docker ps --format '{{.Names}}'                           # expect 6 containers
```

If any fail, check:
1. `docker ps -a` — did a container exit?
2. `docker logs <container-name>` — what did it say?
3. Port conflicts: `lsof -i :8888` (macOS/Linux) or `netstat -ano | findstr 8888` (Windows).

Once verified, open `Lab1_Environment_Setup.ipynb` in Jupyter and run all cells.
That is your Lab 1 under the self-hosted path.

---

## Mapping v3.1 Colab labs onto the Docker stack

| Lab | Colab path | Docker path |
|---|---|---|
| 1 | Colab + Drive + Secrets smoke test | `Lab1_Environment_Setup.ipynb` in local Jupyter |
| 2, 3, 7, 9, 10, 11 | Open notebook in Colab, mount Drive | Open same notebook in local Jupyter; `sample_data/` is mounted |
| 4 | Claude Desktop / claude.ai | Same — Claude Desktop / claude.ai |
| 5 | Target the SECPlayground VM | Target the DVWA + Kali containers (`http://dvwa:80` from Kali) |
| 6 | Fetch EPSS + KEV over the internet | Same (needs egress) |
| 8 | Notebook loads `capstone_logs.json` directly | Same, or optionally query Kibana for the visual context |
| 12 | `!apt install -y radare2 clang yara` in Colab | Same command inside Jupyter container |

The notebooks themselves are identical — the environment variables and
target hosts change. See `.env.example` for the Docker-mode knobs.

---

## Bringing it down

```
./teardown.sh           # stops all containers (preserves data volumes)
./teardown.sh --purge   # stops AND removes data volumes (fresh start)
```

---

## Getting help during the workshop

- Drop your error message plus `docker ps -a` output into the chat.
- Instructor has a "plan B" fallback path for every service — no single
  failure stops the workshop.
- If Docker fails on your machine and Colab is available, switch to the
  Colab path — the curriculum is identical.
