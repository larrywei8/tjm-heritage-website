FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
COPY fonts /usr/share/nginx/html/fonts
RUN chmod 644 /usr/share/nginx/html/index.html && chmod -R a+rX /usr/share/nginx/html/fonts
