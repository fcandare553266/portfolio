$port = 8080
$directory = "c:\Users\Admin\Documents\IT9A"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")

try {
    $listener.Start()
    Write-Host "Server started at http://localhost:$port" -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop"
    
    while ($true) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $path = $request.RawUrl
        if ($path -eq "/") { $path = "/portfolio.html" }
        
        $filePath = Join-Path $directory $path
        
        if (Test-Path $filePath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentLength64 = $bytes.Length
            
            if ($filePath -match "\.css$") {
                $response.ContentType = "text/css"
            } elseif ($filePath -match "\.html$") {
                $response.ContentType = "text/html"
            } else {
                $response.ContentType = "text/plain"
            }
            
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $response.ContentType = "text/plain"
            $bytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        }
        
        $response.OutputStream.Close()
    }
} finally {
    $listener.Close()
    Write-Host "Server stopped"
}
