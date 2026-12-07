#Because of the domino rule, you should order your Dockerfile from least frequently changed (top) to most frequently changed (bottom).

FROM debian:bookworm

RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y mariadb-server && \
    rm -rf /var/lib/apt/lists/*

# Do not install "mariadb-install-db" at build time
# The database would get stored inside /var/lib/mysql in the container image
# But that folder will be mounted to  the volume /home/jpaselt/data/mariadb on the VM, when container is started
# All files that were in /var/lib/mysql will overriden and it wil be empty, no database initialized

#should i copy config or not
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY tools/entrypoint_db.sh /usr/local/bin/entrypoint_db.sh

#RUN waits for a command to exit before saving the image layer.
RUN chmod +x /usr/local/bin/entrypoint_db.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/entrypoint_db.sh"]