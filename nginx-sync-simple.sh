#!/bin/bash
WATCH_DIRS=("/etc/nginx" "/etc/letsencrypt")
REMOTE_USER="root"
REMOTE_HOST="10.0.0.25"
SSH_PORT=2223
SSH_KEY="/root/.ssh/id_rsa"
RSYNC_OPTS="-az --delete"

LOGFILE="/var/log/nginx-sync-simple.log"
echo "===== nginx-sync-simple started at $(date) =====" >> "$LOGFILE"

while inotifywait -r -e modify,create,delete,move "${WATCH_DIRS[@]}"; do
    echo "[$(date '+%F %T')] Change detected. Starting rsync..." | tee -a "$LOGFILE"

    rsync $RSYNC_OPTS -e "ssh -i $SSH_KEY -p $SSH_PORT -o StrictHostKeyChecking=yes" /etc/nginx/ $REMOTE_USER@$REMOTE_HOST:/etc/nginx/ 2>&1 | tee -a "$LOGFILE"

    rsync $RSYNC_OPTS -e "ssh -i $SSH_KEY -p $SSH_PORT -o StrictHostKeyChecking=yes" /etc/letsencrypt/ $REMOTE_USER@$REMOTE_HOST:/etc/letsencrypt/ 2>&1 | tee -a "$LOGFILE"

    RC=${PIPESTATUS[0]:-1}
    if [ $RC -eq 0 ]; then
        echo "[$(date '+%F %T')] Rsync succeeded." | tee -a "$LOGFILE"
    else
        echo "[$(date '+%F %T')] Rsync failed with code $RC." | tee -a "$LOGFILE"
    fi
    sleep 1
done