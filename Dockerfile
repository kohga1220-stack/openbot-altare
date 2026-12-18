FROM ghcr.io/copilotkit/openbot:latest
ENTRYPOINT []
CMD ["sh","-c","mkdir -p /run/s6/container_environment; sh /etc/s6-overlay/scripts/postgres-init.sh; export DATABASE_URL=$(cat /run/s6/container_environment/DATABASE_URL); sh /etc/s6-overlay/s6-rc.d/postgres/run & sh /etc/s6-overlay/s6-rc.d/computer/run & sh /etc/s6-overlay/s6-rc.d/engine/run & exec sh /etc/s6-overlay/s6-rc.d/api/run"]
