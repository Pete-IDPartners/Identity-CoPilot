#
# Copyright 2020-2025 Ping Identity Corporation. All Rights Reserved
#

# Build custom IDM Docker image:
# 1. Extract OpenIDM ZIP archive
# 2. cd /path/to/openidm
# 3. docker build -f bin/Custom.Dockerfile -t idm:latest .

FROM local-idm/java-21:latest

# fonts-dejavu font needed by Flowable workflow engine
RUN apt-get update && \
    apt-get install -y fonts-dejavu

COPY --chown=forgerock:root . /opt/openidm

WORKDIR /opt/openidm

RUN chmod +x /opt/openidm/bin/*.sh

# Trust the DS demo CA so IDM can StartTLS to ping-ds. The cert is generated
# on the host by certs/ds/generate.ps1 and copied into openidm/certs/.
RUN keytool -importcert -noprompt -trustcacerts \
        -alias ds-ca \
        -file /opt/openidm/certs/ds-ca.pem \
        -keystore /opt/openidm/security/truststore \
        -storepass:file /opt/openidm/security/storepass

EXPOSE 8080

USER 11111

ENTRYPOINT ["/opt/openidm/bin/docker-entrypoint.sh", "openidm"]
