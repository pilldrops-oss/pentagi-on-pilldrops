#!/usr/bin/env bash
# Installs and starts PentAGI on a PillDrops docker sandbox. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")"

REF=v2.2.0
RAW=https://raw.githubusercontent.com/vxcontrol/pentagi/$REF
PUBLIC=https://8443-$PD_SANDBOX_ID.$PD_SANDBOX_DOMAIN

until docker version >/dev/null 2>&1; do sleep 1; done

if [ ! -f .env ]; then
  curl -fsSL "$RAW/docker-compose.yml" -o docker-compose.yml
  curl -fsSL "$RAW/examples/configs/custom-openai.provider.yml" -o example.custom.provider.yml
  curl -fsSL "$RAW/examples/configs/ollama-llama318b.provider.yml" -o example.ollama.provider.yml
  curl -fsSL "$RAW/examples/configs/bedrock.provider.yml" -o example.bedrock.provider.yml
  secret() { openssl rand -hex 16; }
  scraper_user=$(secret) scraper_pass=$(secret)
  umask 077
  cat > .env <<EOF
PENTAGI_IMAGE=vxcontrol/pentagi:${REF#v}
ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-}
OPEN_AI_KEY=${OPEN_AI_KEY:-}
GEMINI_API_KEY=${GEMINI_API_KEY:-}
SERVER_USE_SSL=false
PUBLIC_URL=$PUBLIC
CORS_ORIGINS=$PUBLIC
COOKIE_SIGNING_SALT=$(secret)
PENTAGI_POSTGRES_PASSWORD=$(secret)
LOCAL_SCRAPER_USERNAME=$scraper_user
LOCAL_SCRAPER_PASSWORD=$scraper_pass
SCRAPER_PRIVATE_URL=https://$scraper_user:$scraper_pass@scraper/
EOF
fi

# Listen inside the VM only until the default admin password is replaced.
if [ ! -f admin-password.txt ]; then
  PENTAGI_LISTEN_IP=127.0.0.1 docker compose up -d
  until curl -fs -o /dev/null http://127.0.0.1:8443/; do sleep 2; done
  pass="Pd1!$(openssl rand -hex 12)"
  curl -fsS -c cookies.txt -H 'Content-Type: application/json' \
    -d '{"mail":"admin@pentagi.com","password":"admin"}' http://127.0.0.1:8443/api/v1/auth/login >/dev/null
  curl -fsS -b cookies.txt -X PUT -H 'Content-Type: application/json' \
    -d "{\"current_password\":\"admin\",\"password\":\"$pass\",\"confirm_password\":\"$pass\"}" \
    http://127.0.0.1:8443/api/v1/user/password >/dev/null
  rm -f cookies.txt
  (umask 077; echo "$pass" > admin-password.txt)
fi

PENTAGI_LISTEN_IP=0.0.0.0 docker compose up -d
echo "PentAGI: $PUBLIC  login admin@pentagi.com, password in $(pwd)/admin-password.txt"
exec docker compose logs -f --no-log-prefix pentagi
