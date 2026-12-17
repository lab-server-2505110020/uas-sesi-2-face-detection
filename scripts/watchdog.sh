#!/bin/sh
# docker kill dianggap stop manual, jadi worker dinyalakan lagi dari sini
docker events --filter event=die --filter container=edge-ai-1 --filter container=edge-ai-2 \
  --format '{{.Actor.Attributes.name}}' |
while read -r name; do
  sleep 3
  docker start "$name"
done
