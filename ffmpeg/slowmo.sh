ffmpeg \
  -i "$1" \
  -crf 10 \
  -vf "minterpolate=fps=60:mi_mode=mci:mc_mode=aobmc:me_mode=bidir:vsbmc=1" \
  "$1"_intermediate.mp4

ffmpeg -i "$1"_intermediate.mp4 -filter:v "setpts=2.0*PTS" "$1"_stretch.mp4
