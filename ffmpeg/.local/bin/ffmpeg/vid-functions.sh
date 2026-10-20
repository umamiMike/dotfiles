vid_read_arg_or_stdin() {
	echo "${1:-$(cat)}"
}
vid_double_speed () { 
	in_name=$(vid_read_arg_or_stdin "$1")
	outname="${in_name}_dbl.mp4"
	ffmpeg -hide_banner -loglevel error -i "$in_name" -filter:v "setpts=0.5*PTS" -filter:a "atempo=2.0" "$outname" 
	echo "$outname"
}

vid_scale_1080 () {
in_name=$(vid_read_arg_or_stdin "$1")
outname="${in_name}_1080.mp4"
	
$(ffmpeg -hide_banner -loglevel error  -i "$in_name" -vf scale=1920:-2 -c:a copy "$outname"  )

# rm $in_name
echo "$outname"
} 


vid_shrink () {

in_name=$(vid_read_arg_or_stdin "$1")
outname="${in_name}_shrink.mp4"

$(ffmpeg -hide_banner -loglevel error  -i "$in_name" -c:v libx264 -preset slow -crf 28 -r 15 -c:a aac -b:a 128k  "$outname"  )

echo "$outname"
}
