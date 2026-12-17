#!/bin/sh
echo "Updating Alpine packages..."
apk update && apk upgrade || {
    status=$?
    echo "Alpine package update or upgrade failed; refusing to start the webserver." >&2
    exit "$status"
}

umask 002
# Create httpd.conf if it doesn't exist, so user can edit it later
if [ ! -f "/var/config/httpd.conf" ]; then
    echo "Creating example httpd.conf..."
    cat <<EOL > /var/config/httpd.conf
ServerTokens OS
ServerRoot /var/www
Listen 80
LoadModule mpm_event_module modules/mod_mpm_event.so
#LoadModule mpm_prefork_module modules/mod_mpm_prefork.so
#LoadModule mpm_worker_module modules/mod_mpm_worker.so
LoadModule authn_file_module modules/mod_authn_file.so
#LoadModule authn_dbm_module modules/mod_authn_dbm.so
#LoadModule authn_anon_module modules/mod_authn_anon.so
#LoadModule authn_dbd_module modules/mod_authn_dbd.so
#LoadModule authn_socache_module modules/mod_authn_socache.so
LoadModule authn_core_module modules/mod_authn_core.so
LoadModule authz_host_module modules/mod_authz_host.so
LoadModule authz_groupfile_module modules/mod_authz_groupfile.so
LoadModule authz_user_module modules/mod_authz_user.so
#LoadModule authz_dbm_module modules/mod_authz_dbm.so
#LoadModule authz_owner_module modules/mod_authz_owner.so
#LoadModule authz_dbd_module modules/mod_authz_dbd.so
LoadModule authz_core_module modules/mod_authz_core.so
LoadModule access_compat_module modules/mod_access_compat.so
LoadModule auth_basic_module modules/mod_auth_basic.so
#LoadModule auth_form_module modules/mod_auth_form.so
#LoadModule auth_digest_module modules/mod_auth_digest.so
#LoadModule allowmethods_module modules/mod_allowmethods.so
#LoadModule file_cache_module modules/mod_file_cache.so
#LoadModule cache_module modules/mod_cache.so
#LoadModule cache_disk_module modules/mod_cache_disk.so
#LoadModule cache_socache_module modules/mod_cache_socache.so
#LoadModule socache_shmcb_module modules/mod_socache_shmcb.so
#LoadModule socache_dbm_module modules/mod_socache_dbm.so
#LoadModule socache_memcache_module modules/mod_socache_memcache.so
#LoadModule socache_redis_module modules/mod_socache_redis.so
#LoadModule watchdog_module modules/mod_watchdog.so
#LoadModule macro_module modules/mod_macro.so
#LoadModule dbd_module modules/mod_dbd.so
#LoadModule dumpio_module modules/mod_dumpio.so
#LoadModule echo_module modules/mod_echo.so
#LoadModule buffer_module modules/mod_buffer.so
#LoadModule data_module modules/mod_data.so
#LoadModule ratelimit_module modules/mod_ratelimit.so
LoadModule reqtimeout_module modules/mod_reqtimeout.so
#LoadModule ext_filter_module modules/mod_ext_filter.so
#LoadModule request_module modules/mod_request.so
#LoadModule include_module modules/mod_include.so
LoadModule filter_module modules/mod_filter.so
#LoadModule reflector_module modules/mod_reflector.so
#LoadModule substitute_module modules/mod_substitute.so
#LoadModule sed_module modules/mod_sed.so
#LoadModule charset_lite_module modules/mod_charset_lite.so
#LoadModule deflate_module modules/mod_deflate.so
#LoadModule brotli_module modules/mod_brotli.so
LoadModule mime_module modules/mod_mime.so
LoadModule log_config_module modules/mod_log_config.so
#LoadModule log_debug_module modules/mod_log_debug.so
#LoadModule log_forensic_module modules/mod_log_forensic.so
#LoadModule logio_module modules/mod_logio.so
LoadModule env_module modules/mod_env.so
#LoadModule mime_magic_module modules/mod_mime_magic.so
#LoadModule expires_module modules/mod_expires.so
LoadModule headers_module modules/mod_headers.so
#LoadModule usertrack_module modules/mod_usertrack.so
#LoadModule unique_id_module modules/mod_unique_id.so
LoadModule setenvif_module modules/mod_setenvif.so
LoadModule version_module modules/mod_version.so
LoadModule remoteip_module modules/mod_remoteip.so
#LoadModule session_module modules/mod_session.so
#LoadModule session_cookie_module modules/mod_session_cookie.so
#LoadModule session_crypto_module modules/mod_session_crypto.so
#LoadModule session_dbd_module modules/mod_session_dbd.so
#LoadModule slotmem_shm_module modules/mod_slotmem_shm.so
#LoadModule slotmem_plain_module modules/mod_slotmem_plain.so
#LoadModule dialup_module modules/mod_dialup.so
LoadModule http2_module modules/mod_http2.so
Protocols h2 http/1.1
LoadModule unixd_module modules/mod_unixd.so
#LoadModule heartbeat_module modules/mod_heartbeat.so
#LoadModule heartmonitor_module modules/mod_heartmonitor.so
LoadModule status_module modules/mod_status.so
LoadModule autoindex_module modules/mod_autoindex.so
#LoadModule asis_module modules/mod_asis.so
#LoadModule info_module modules/mod_info.so
#LoadModule suexec_module modules/mod_suexec.so
<IfModule !mpm_prefork_module>
	#LoadModule cgid_module modules/mod_cgid.so
</IfModule>
<IfModule mpm_prefork_module>
	#LoadModule cgi_module modules/mod_cgi.so
</IfModule>
#LoadModule vhost_alias_module modules/mod_vhost_alias.so
#LoadModule negotiation_module modules/mod_negotiation.so
LoadModule dir_module modules/mod_dir.so
#LoadModule actions_module modules/mod_actions.so
#LoadModule speling_module modules/mod_speling.so
#LoadModule userdir_module modules/mod_userdir.so
LoadModule alias_module modules/mod_alias.so
LoadModule rewrite_module modules/mod_rewrite.so
LoadModule negotiation_module modules/mod_negotiation.so
<IfModule unixd_module>
User webserver
Group users
</IfModule>

ServerAdmin webmaster@localhost
ServerSignature On
ServerName localhost
<Directory />
    AllowOverride none
    Require all denied
</Directory>

DocumentRoot "/www"
<Directory "/www">
    Options Indexes FollowSymLinks MultiViews
    AllowOverride None
    Require all granted
</Directory>

<DirectoryMatch "^/.*/">
    IndexOptions FancyIndexing HTMLTable FoldersFirst NameWidth=*
</DirectoryMatch>

<IfModule dir_module>
    DirectoryIndex index.php index.html
</IfModule>

<Files ".ht*">
    Require all denied
</Files>

<Files ".env">
    Require all denied
</Files>

<Directorymatch "^/.*/\.git/">
	Require all denied
</Directorymatch>

<DirectoryMatch "^/.*/cgi-bin/">
    Require all denied
</DirectoryMatch>

ErrorLog /var/log/apache2/error.log

LogLevel warn

<IfModule log_config_module>
    LogFormat "%h %l %u %t \"%r\" %>s %b \"%{Referer}i\" \"%{User-Agent}i\"" combined
    LogFormat "%h %l %u %t \"%r\" %>s %b" common

    <IfModule logio_module>
      LogFormat "%h %l %u %t \"%r\" %>s %b \"%{Referer}i\" \"%{User-Agent}i\" %I %O" combinedio
    </IfModule>

    CustomLog /var/log/apache2/access.log combined
</IfModule>

<IfModule headers_module>
    RequestHeader unset Proxy early
</IfModule>

<IfModule mime_module>
    TypesConfig /etc/apache2/mime.types
    AddType application/x-compress .Z
    AddType application/x-gzip .gz .tgz
</IfModule>

<IfModule mime_magic_module>
    MIMEMagicFile /etc/apache2/magic
</IfModule>

Include /etc/apache2/conf.d/*.conf

# # # # # # # # # # # # # # # # # # # # # # # # #
# Add extra configs and virtualhosts after this #
# # # # # # # # # # # # # # # # # # # # # # # # #

# <VirtualHost *:80>
# 	DocumentRoot /www
# 	<Directory /www>
# 		Options Indexes FollowSymLinks MultiViews
# 		AllowOverride All
# 		Require all granted
# 	</Directory>
# </VirtualHost>

# <VirtualHost *:80>
# 	ServerName example.com
# 	ServerAdmin example@example.com
# 	DocumentRoot /www/example.com
# 	<Directory /www/example.com>
# 		Options Indexes FollowSymLinks MultiViews
# 		AllowOverride All
# 		Require all granted
# 	</Directory>
# </VirtualHost>
EOL
fi

# Create crontab if it doesn't exist, so user can edit it later
if [ ! -f "/var/config/crontab" ]; then
    echo "Creating example crontab..."
    cat <<EOL > /var/config/crontab
# System crontab file
# Edit this file to add your cron jobs
# Format: minute hour day month weekday user command
# Example: run Laravel scheduler every day at 2 AM as apache user
# 0 2 * * * php /www/artisan schedule:run

# Uncomment the line below to run a test command every minute as apache
# * * * * * echo "Cron is working" >> /var/log/cron.log
EOL
    chmod 777 /var/config/crontab
fi

# If php.ini doesn't exist, copy the default php one so user can edit it later
if [ ! -f "/var/config/php.ini" ]; then
    echo "Copy the default php.ini..."
    cp /etc/php85/php.ini /var/config/php.ini
    chmod 777 /var/config/php.ini
fi

# PHP is served by PHP-FPM through mod_proxy_fcgi (works with event/worker/prefork MPMs)
cat <<EOL > /etc/apache2/conf.d/php-fpm.conf
<FilesMatch "\.(php|phar)\$">
    SetHandler "proxy:unix:/run/php-fpm.sock|fcgi://localhost"
</FilesMatch>
EOL

# Create the PHP-FPM pool config if it doesn't exist, so user can edit it later
if [ ! -f "/var/config/php-fpm.conf" ]; then
    echo "Creating example php-fpm.conf..."
    cat <<EOL > /var/config/php-fpm.conf
[www]
user = webserver
group = users
listen = /run/php-fpm.sock
listen.owner = webserver
listen.group = users
listen.mode = 0660
pm = dynamic
pm.max_children = 20
pm.start_servers = 4
pm.min_spare_servers = 2
pm.max_spare_servers = 6
pm.max_requests = 500
catch_workers_output = yes
php_value[upload_max_filesize] = 100M
php_value[post_max_size] = 200M
php_admin_value[session.save_handler] = redis
php_admin_value[session.save_path] = "tcp://127.0.0.1:6379"
clear_env = no
EOL
    chmod 777 /var/config/php-fpm.conf
fi

# Look for config files in /var/config and copy them to the appropriate locations
if [ -d "/var/config" ]; then
    cp /var/config/httpd.conf /etc/apache2/httpd.conf
    cp /var/config/php.ini /etc/php85/php.ini
    cp /var/config/php-fpm.conf /etc/php85/php-fpm.d/www.conf
    cp /var/config/crontab /etc/crontabs/webserver
    chmod 600 /etc/crontabs/webserver
fi

mkdir -p /var/log/apache2 /var/log/php85
chmod 777 /var/log/apache2 /var/log/php85

for file in \
    /var/log/apache2/error.log \
    /var/log/apache2/access.log \
    /var/log/php85/error.log \
    /var/log/cron.log
do
    [ -f "$file" ] || touch "$file"
done

chown webserver:users /var/log/apache2
chown webserver:users /www

chmod 777 /www
chmod 777 /var/log/apache2/error.log
chmod 777 /var/log/apache2/access.log
chmod 777 /var/log/php85/error.log
chmod 777 /var/log/cron.log

# Look for startup.sh in /var/config and execute it if it exists
if [ -f "/var/config/startup.sh" ]; then
    echo "Executing startup.sh..."
    chmod 777 /var/config/startup.sh
    chmod +x /var/config/startup.sh
    /var/config/startup.sh
fi

echo "Validating httpd configuration..."
httpd -t || {
    status=$?
    echo "httpd configuration validation failed; refusing to start httpd." >&2
    exit "$status"
}

echo "Starting Redis (in-memory sessions, no disk persistence)..."
redis-server --bind 127.0.0.1 --port 6379 --save "" --appendonly no --maxmemory 128mb --maxmemory-policy volatile-lru --daemonize yes --logfile "" > /dev/null

echo "Validating PHP-FPM configuration..."
php-fpm85 -t || exit $?

echo "Starting PHP-FPM..."
php-fpm85 -D

echo "Starting cron..."
crond -f -L /var/log/cron.log &

echo "Starting httpd..."
exec httpd -D FOREGROUND
