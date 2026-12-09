
FROM nginx:1.28-alpine

# Remove default configuration
RUN rm -f /etc/nginx/conf.d/default.conf

# Add our reverse proxy configuration
COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
