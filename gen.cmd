@echo off
setlocal

set "GOBIN=%CD%\bin"
set "PATH=%GOBIN%;%PATH%"
if /i "%~1"=="install" (
    go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.36.10
    go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.5.1
    curl -L https://github.com/protocolbuffers/protobuf/releases/download/v33.0/protoc-33.0-win64.zip -o bin\protoc-33.0-win64.zip
    7z e -aoa -tzip bin\protoc-33.0-win64.zip "bin/protoc.exe" -obin
    del bin\protoc-33.0-win64.zip
)

rem Define array elements
set "PROTO_NAMES=auth conversation errinfo relation group jssdk msg msggateway push rtc sdkws third user statistics wrapperspb"

rem Loop through each element in the array
for %%i in (%PROTO_NAMES%) do (
    protoc --go_out=./%%i --go_opt=module=github.com/openimsdk/protocol/%%i %%i/%%i.proto
    if ERRORLEVEL 1 (
        echo error processing %%i.proto
        exit /b %ERRORLEVEL%
    )
)

rem Generate Go-grpc code

for %%i in (%PROTO_NAMES%) do (
    protoc --go-grpc_out=./%%i --go-grpc_opt=module=github.com/openimsdk/protocol/%%i %%i/%%i.proto
    if ERRORLEVEL 1 (
        echo error processing %%i.proto
        exit /b %ERRORLEVEL%
    )
 )


rem Replace "omitempty" in *.pb.go files with UTF-8 encoding
for /r %%f in (*.pb.go) do (
    powershell -NoProfile -NoLogo -Command "$c = [System.IO.File]::ReadAllText('%%f'); $c = $c -replace ',omitempty', ''; [System.IO.File]::WriteAllText('%%f', $c, [System.Text.UTF8Encoding]::new($false))"
)

endlocal
