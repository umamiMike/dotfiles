
ffmpeg -i "$1" -map 0:v -c:v copy -an -bsf:v h264_mp4toannexb raw.h264
ffmpeg -fflags +genpts -r "$2" -i raw.h264 -c:v copy "$1.x$2.mp4" 
rm raw.h264

