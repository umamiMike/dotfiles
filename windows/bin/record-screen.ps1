<#
.SYNOPSIS
  Records the whole desktop to an mp4 until you press q.

.DESCRIPTION
  Uses ffmpeg's gdigrab to capture the desktop and mouse cursor, encoded as
  H.264 (libx264, veryfast, CRF 23) at 30 fps with the mp4 index at the front.
  No audio (gdigrab does not capture sound).

  Press q in this window to stop. Closing the window mid-recording can leave a
  damaged file.

  Output: <OutDir>\Screen Recording YYYY-MM-DD HHMMSS.mp4

.PARAMETER OutDir
  Folder for the recording. Default: Videos\Screen Recordings in the user's profile.

.PARAMETER Fps
  Frame rate. Default 30.

.PARAMETER Seconds
  Stop automatically after this many seconds. Default 0 (run until q).
#>
param(
    [string]$OutDir = (Join-Path ([Environment]::GetFolderPath('MyVideos')) 'Screen Recordings'),
    [int]$Fps = 30,
    [int]$Seconds = 0
)

$ErrorActionPreference = 'Stop'

$ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue
if (-not $ffmpeg) {
    Write-Error 'ffmpeg was not found on PATH. Install ffmpeg or add it to PATH, then run this again.'
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$out = Join-Path $OutDir ('Screen Recording {0}.mp4' -f (Get-Date -Format 'yyyy-MM-dd HHmmss'))

$ffArgs = @('-hide_banner', '-loglevel', 'error', '-stats', '-y',
            '-f', 'gdigrab', '-framerate', $Fps, '-draw_mouse', '1', '-i', 'desktop')
if ($Seconds -gt 0) { $ffArgs += @('-t', $Seconds) }
$ffArgs += @(
    # even width/height and yuv420p so the file plays everywhere
    '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2',
    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '23', '-pix_fmt', 'yuv420p',
    '-movflags', '+faststart',
    $out)

if ($Seconds -gt 0) { Write-Host "Recording for $Seconds seconds..." }
else { Write-Host 'Recording. Press q to stop.' }

& $ffmpeg.Source @ffArgs

if (Test-Path $out) { Write-Host "Saved: $out" }
else { Write-Error 'No file was written.' }
