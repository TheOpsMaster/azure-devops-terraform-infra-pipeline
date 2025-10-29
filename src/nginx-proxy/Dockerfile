FROM nginx:stable-alpine
# Overwrite the default Nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf
# The external port for the ingress
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]