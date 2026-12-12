FROM nginxinc/nginx-unprivileged:1.29.5-alpine-slim

ARG WEB_ROOT_LOCATION=www/platform
ARG NGINX_CONF=nginx.docker.conf

USER root
RUN apk upgrade --no-cache && apk add --no-cache gettext
USER nginx

COPY --chown=nginx:nginx ${NGINX_CONF} /etc/nginx/conf.d/default.conf
COPY --chown=nginx:nginx ${WEB_ROOT_LOCATION}/ /usr/share/nginx/html
COPY --chown=nginx --chmod=0755 variable_replacement.sh /variable_replacement.sh
COPY --chown=nginx --chmod=0755 entrypoint.sh /entrypoint.sh

ENV IDM_REST_URL="/openidm"

CMD ["/entrypoint.sh"]
