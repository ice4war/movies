FROM guergeiro/pnpm:26-10-alpine as builder
WORKDIR /app
COPY . .
RUN rm astro.config.mjs && mv astro.config.prod.mjs astro.config.mjs && \
  pnpm i && \
  pnpm run astro build

FROM nginx:mainline-alpine3.24-slim as runner
COPY --from=builder /app/dist /usr/share/nginx/html
COPY ./nginx.conf /etc/nginx/nginx.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
