read_arg_or_stdin() {
	echo "${1:-$(cat)}"
}
wild-dbltime () { 
	in_name=$(read_arg_or_stdin "$1")
	outname="${in_name}_dbl.mp4"
	ffmpeg -hide_banner -loglevel error -i "$in_name" -filter:v "setpts=0.5*PTS" -filter:a "atempo=2.0" "$outname" 
	echo "$outname"
}

wild-teneighty () {
in_name=$(read_arg_or_stdin "$1")
outname="${in_name}_1080.mp4"
	
$(ffmpeg -hide_banner -loglevel error  -i "$in_name" -vf scale=1920:-2 -c:a copy "$outname"  )

# rm $in_name
echo "$outname"
} 


wild-shink_down () {

in_name=$(read_arg_or_stdin "$1")
outname="${in_name}_shrnk.mp4"

$(ffmpeg -hide_banner -loglevel error  -i "$in_name" -c:v libx264 -preset slow -crf 28 -r 15 -c:a aac -b:a 128k  "$outname"  )

echo "$outname"
}
