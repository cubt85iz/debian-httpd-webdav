# Use official Debian image
FROM debian:stable-slim

# Install Apache and WebDAV modules
RUN apt-get update && \
    apt-get install -y apache2 apache2-utils && \
    a2enmod dav dav_fs dav_lock && \
    rm -rf /var/lib/apt/lists/*

# Create WebDAV directory
RUN mkdir -p /var/webdav && \
    chown www-data:www-data /var/webdav

# Create lock database directory
RUN mkdir -p /var/lib/dav && \
    chown www-data:www-data /var/lib/dav

# Configure Apache for WebDAV
RUN echo '<VirtualHost *:80>\n\
    ServerAdmin webmaster@localhost\n\
    DocumentRoot /var/webdav\n\
    DavLockDB /var/lib/dav/lockdb\n\
    <Directory /var/webdav>\n\
        DAV On\n\
        LimitRequestBody 0\n\
        Options Indexes FollowSymLinks\n\
        AllowOverride None\n\
        AuthType Basic\n\
        AuthName "WebDAV"\n\
        AuthUserFile /etc/apache2/webdav.password\n\
        Require valid-user\n\
    </Directory>\n\
    ErrorLog ${APACHE_LOG_DIR}/error.log\n\
    CustomLog ${APACHE_LOG_DIR}/access.log combined\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

# Expose port 80
EXPOSE 80

# Start Apache in foreground
CMD ["apachectl", "-D", "FOREGROUND"]
