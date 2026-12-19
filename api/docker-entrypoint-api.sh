#!/bin/bash
set -e

# Read environment variables with defaults
API_HOST="${API_HOST:-0.0.0.0}"
API_PORT="${API_PORT:-3000}"

# A browser with a window is harder to tell apart from a browser of a person
# than a browser without one, and some stores only answer a browser with a
# window. A window needs a display, and the image has Xvfb, so the image starts
# a virtual one.
if ! pgrep -x Xvfb >/dev/null 2>&1; then
    Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp >/dev/null 2>&1 &

    for _ in $(seq 1 20); do
        pgrep -x Xvfb >/dev/null 2>&1 && break
        sleep 0.2
    done
fi

echo "***** SeleniumBase Docker Machine with API *****"
echo "Starting SeleniumBase API Server on ${API_HOST}:${API_PORT}..."

# If no command specified or bash is specified, run API server in foreground
if [ "$#" -eq 0 ] || [ "$1" = "/bin/bash" ]; then
    echo "API available at http://${API_HOST}:${API_PORT}"
    echo "Endpoints:"
    echo "  - GET /api/article?url=<URL>"
    echo "  - GET /health"
    echo "  - GET /"
    # Run API server in foreground to keep container alive
    exec python3 /SeleniumBase/api/server.py
else
    # If another command is specified, execute it
    exec "$@"
fi
