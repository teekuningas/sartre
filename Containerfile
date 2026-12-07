FROM emscripten/emsdk:3.1.74 AS build

WORKDIR /app

COPY src ./src
COPY src_wasm ./src_wasm
COPY data ./data
COPY Makefile.release.wasm .

RUN make -f Makefile.release.wasm

FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/web/ /usr/share/nginx/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
