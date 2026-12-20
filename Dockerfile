FROM php:8.3-apache
RUN apt-get update && apt-get install -y --no-install-recommends python3 openssl \
    && rm -rf /var/lib/apt/lists/* \
    && a2enmod rewrite headers
COPY . /var/www/html/
RUN rm -rf /var/www/html/.git \
    && python3 - <<'PY'
import pathlib
p = pathlib.Path('/var/www/html/app/Core/bootstrap.php')
b = p.read_text()
b = b.replace("if (!localAddress($_SERVER['REMOTE_ADDR'] ?? ''))", "if (false)")
b = b.replace("return !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off';",
              "return (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') || (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https');")
p.write_text(b)
h = pathlib.Path('/var/www/html/app/Core/Hls.php')
hb = h.read_text()
hb = hb.replace("if ($kind === 'segment' && !setting('proxy') && !$context['sony'])",
                "if (!setting('proxy') && !$context['sony'])")
h.write_text(hb)
print('patched bootstrap+hls')
PY
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh && mkdir -p /var/www/html/storage && chown -R www-data:www-data /var/www/html
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
