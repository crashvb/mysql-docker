FROM crashvb/supervisord:202612221604@sha256:c34c3308e38aeea845695ff009b75200fa7d03b8adb0697c09f08971f34ae560
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:c34c3308e38aeea845695ff009b75200fa7d03b8adb0697c09f08971f34ae560" \
	org.opencontainers.image.base.name="crashvb/supervisord:202612221604" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Image containing mysql." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/mysql-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/mysql" \
	org.opencontainers.image.url="https://github.com/crashvb/mysql-docker"

# Install packages, download files ...
ENV MYSQL_DATA=/var/lib/mysql
RUN APT_ALL_REPOS=1 docker-apt mysql-server ssl-cert && \
	rm --force --recursive ${MYSQL_DATA:?}/*

# Configure: mysql
COPY mysql-* /usr/local/bin/
RUN usermod --append --groups ssl-cert mysql && \
	install --directory --group=mysql --mode=0750 --owner=mysql /var/run/mysqld && \
	sed --expression="/^bind-address/s/127.0.0.1/0.0.0.0/" \
		--expression="\$assl-ca = /etc/ssl/certs/mysqlca.crt" \
		--expression="\$assl-cert = /etc/ssl/certs/mysql.crt" \
		--expression="\$assl-key = /etc/ssl/private/mysql.key" \
		--in-place=.dist /etc/mysql/mysql.conf.d/mysql.cnf && \
	sed --expression="/^bind-address/s/127.0.0.1/0.0.0.0/" \
		--expression="\$aauto_generate_certs = off" \
		--expression="\$assl-ca = /etc/ssl/certs/mysqlca.crt" \
		--expression="\$assl-cert = /etc/ssl/certs/mysql.crt" \
		--expression="\$assl-key = /etc/ssl/private/mysql.key" \
		--expression="\$arequire_secure_transport = on" \
		--in-place=.dist /etc/mysql/mysql.conf.d/mysqld.cnf

# Configure: supervisor
COPY supervisord.mysql.conf /etc/supervisor/conf.d/mysql.conf

# Configure: entrypoint
COPY entrypoint.mysql /etc/entrypoint.d/mysql

# Configure: healthcheck
COPY healthcheck.mysql /etc/healthcheck.d/mysql

EXPOSE 3306/tcp

VOLUME ${MYSQL_DATA}
