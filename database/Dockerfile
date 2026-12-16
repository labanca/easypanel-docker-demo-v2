FROM postgres:16-alpine
COPY database/monitor.sh /usr/local/bin/demo-monitor.sh
RUN chmod +x /usr/local/bin/demo-monitor.sh
COPY database/init.sql /docker-entrypoint-initdb.d/01-init.sql
CMD ["sh", "-c", "/usr/local/bin/demo-monitor.sh & exec docker-entrypoint.sh postgres"]
