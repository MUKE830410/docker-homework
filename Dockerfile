FROM nginx:alpine
EXPOSE 123456
COPY index.html /usr/share/nginx/html/index.html
RUN sed -i 's/listen 80;/listen 123456;/' /etc/nginx/conf.d/default.conf
CMD ["nginx","-g","daemon off;"]
