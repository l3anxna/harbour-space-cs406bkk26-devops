FROM golang:1.27.3 AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o main .

FROM gcr.io/distroless/static-debian12
COPY --from=build /src/main /main
EXPOSE 4444
ENTRYPOINT ["/main"]
