FROM gcc:bookworm AS shim
COPY shim.c /shim.c
RUN gcc -shared -fPIC -o /prctl-shim.so /shim.c
FROM ghcr.io/copilotkit/openbot@sha256:7b8c0a224d416a25b04b3848284d41bd033aff355d91e2522187bf6201959653
ENV PATH="/command:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin"
COPY --from=shim /prctl-shim.so /usr/local/lib/prctl-shim.so
ENV LD_PRELOAD="/usr/local/lib/prctl-shim.so"
COPY start.sh /usr/local/bin/openbot-altare-start
RUN chmod +x /usr/local/bin/openbot-altare-start && sed -i "s/kill -KILL -1/true/; s/s6-setuidgid pwuser /env LD_PRELOAD=\/usr\/local\/lib\/prctl-shim.so /" /etc/s6-overlay/s6-rc.d/computer/run
ENTRYPOINT []
CMD ["/usr/local/bin/openbot-altare-start"]
