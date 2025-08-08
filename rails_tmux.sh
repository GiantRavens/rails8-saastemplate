#!/bin/bash

SESSION_NAME="railsdev"
APP_DIR="$(pwd)"

# Kill existing session
tmux kill-session -t $SESSION_NAME 2>/dev/null

# Start a new session
tmux new-session -d -s $SESSION_NAME -c $APP_DIR

# Pane 1: bin/dev
tmux send-keys -t $SESSION_NAME 'pkill -f puma || true' C-m
tmux send-keys -t $SESSION_NAME 'bin/dev' C-m

# Split vertically for Pane 2: tailwindcss:watch
tmux split-window -v -t $SESSION_NAME -c $APP_DIR
tmux send-keys -t $SESSION_NAME.1 'bin/rails tailwindcss:watch' C-m

# Split vertically again for Pane 3: rails console
tmux split-window -v -t $SESSION_NAME -c $APP_DIR
tmux send-keys -t $SESSION_NAME.2 'bin/rails console' C-m

# Resize for visibility (optional)
tmux select-layout -t $SESSION_NAME tiled

# Attach to session
tmux attach -t $SESSION_NAME
