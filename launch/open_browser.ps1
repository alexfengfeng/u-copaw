param(
    [string]$Url = "http://127.0.0.1:8088/"
)

Start-Process $Url | Out-Null
