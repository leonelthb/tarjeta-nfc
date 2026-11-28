param([switch]$Forzar)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$origen = Join-Path $PSScriptRoot 'img/Portfolio'
$destino = Join-Path $PSScriptRoot 'img/portfolio-web'
$encoder = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$opciones = [Drawing.Imaging.EncoderParameters]::new(1)
$opciones.Param[0] = [Drawing.Imaging.EncoderParameter]::new([Drawing.Imaging.Encoder]::Quality, [long] 82)

try {
    $categorias = @(foreach ($carpeta in Get-ChildItem -LiteralPath $origen -Directory | Sort-Object Name) {
        $fotos = @(Get-ChildItem -LiteralPath $carpeta.FullName -File |
            Where-Object Extension -Match '^\.(jpe?g|png)$' | Sort-Object Name)
        if (!$fotos.Count) { continue }

        $salida = New-Item -ItemType Directory -Force (Join-Path $destino $carpeta.Name)
        $rutas = @(foreach ($archivo in $fotos) {
            $nombre = $archivo.Name + '.jpg'
            $ruta = Join-Path $salida.FullName $nombre
            if ($Forzar -or !(Test-Path -LiteralPath $ruta) -or (Get-Item -LiteralPath $ruta).LastWriteTimeUtc -lt $archivo.LastWriteTimeUtc) {
                $imagen = [Drawing.Image]::FromFile($archivo.FullName)
                try {
                    if ($imagen.PropertyIdList -contains 274) {
                        $orientacion = [BitConverter]::ToUInt16($imagen.GetPropertyItem(274).Value, 0)
                        $rotaciones = @('RotateNoneFlipNone','RotateNoneFlipNone','RotateNoneFlipX','Rotate180FlipNone','Rotate180FlipX','Rotate90FlipX','Rotate90FlipNone','Rotate270FlipX','Rotate270FlipNone')
                        if ($orientacion -ge 2 -and $orientacion -le 8) { $imagen.RotateFlip([Drawing.RotateFlipType]$rotaciones[$orientacion]) }
                    }

                    $escala = [Math]::Min(1.0, 1440.0 / [Math]::Max($imagen.Width, $imagen.Height))
                    $ancho = [Math]::Max(1, [int]($imagen.Width * $escala))
                    $alto = [Math]::Max(1, [int]($imagen.Height * $escala))
                    $copia = [Drawing.Bitmap]::new($ancho, $alto)
                    try {
                        $grafico = [Drawing.Graphics]::FromImage($copia)
                        try {
                            $grafico.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                            $grafico.DrawImage($imagen, 0, 0, $ancho, $alto)
                        } finally { $grafico.Dispose() }
                        $copia.Save($ruta, $encoder, $opciones)
                    } finally { $copia.Dispose() }
                } finally { $imagen.Dispose() }
            }
            'img/portfolio-web/' + [uri]::EscapeDataString($carpeta.Name) + '/' + [uri]::EscapeDataString($nombre)
        })
        $titulo = if ($carpeta.Name -eq 'Fotos Calle') {
            'Fotografía callejera'
        } else {
            $carpeta.Name.Substring(0,1).ToUpperInvariant() + $carpeta.Name.Substring(1)
        }
        @{ nombre = $titulo; fotos = $rutas }
    })
    $json = ConvertTo-Json -InputObject $categorias -Depth 4 -Compress
    [IO.File]::WriteAllText((Join-Path $destino 'catalogo.js'), "const categoriasPortfolio = $json;")
} finally { $opciones.Dispose() }
