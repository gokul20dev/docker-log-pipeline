#!/bin/bash
set -e

TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
LOG_DIR="logs-$TIMESTAMP"
mkdir -p $LOG_DIR

#COLLECT LOGS FROM ALL RUNNING STACK SERVICES

SERVICES=$(docker service ls --format "{{.Name}}")

for svc in $SERVICES; do
	echo "collecting logs for service: $svc"
        docker service logs --timestamps $svc > "$LOG_DIR/$svc.log" 2>&1
done


#create tar file

TAR_FILE="logs-$TIMESTAMP.tar.gz"
tar -czf $TAR_FILE $LOG_DIR

echo "log archive created: $TAR_FILE"

aws s3 cp $TAR_FILE s3://gokul-log-bucket-12122025/logs/

echo "uploaded to s3"
