# Reflection - introduction-to-builds

## What did I do?

I created an app folder in the playground, wrote main.go with the given source and ran go build. The first build failed with "go: command not found" because Go was installed in /usr/local/go/bin but not on my PATH, so I exported it and built again. That produced a ./main binary, which I started in one terminal. It printed "Server started on port 4444" and stayed in the foreground. From the App tab and from curl localhost:4444 I got back the JSON with Name, Description and Url. Then I created a Git repository, committed main.go and pushed it to GitHub as the base for the rest of the course. For the stretch tasks I cross-compiled for arm64 with GOOS and GOARCH, built a stripped binary with -ldflags='-s -w', and wrote a Sinatra version of the same app in app.rb. For the debug task I wrote DEBUG.md about the GLIBC_2.34 error on an old Ubuntu VM.

## What was most surprising?

The output of file ./main surprised me most. I expected one self-contained executable, but main is dynamically linked and asks for /lib64/ld-linux-x86-64.so.2, while the arm64 build from the same source is statically linked. Cross-compiling turns cgo off by default, so the two builds differ in how they depend on the machine, not only in CPU architecture. The binary is also about 9.8 MB for a tiny program, and the stripped one is about 6.6 MB, so the Go runtime and debug information make up most of the size. There is nothing like node_modules to install, but the libc dependency is still hidden there.

## What's still unclear?

I do not fully understand when Go decides to use cgo. I know net/http can pull it in for DNS resolution, but I cannot yet predict which imports do that without running file or ldd. I am also unsure what exactly -s and -w remove and how that affects debugging a crash in production, for example whether stack traces still show function names. Finally, I want to understand what the version tag on a glibc symbol means, and why objdump shows a minimum GLIBC version for the binary even though I never chose one.
