 # Note that this method will drop frames to achieve the desired speed. You can
 # avoid dropped frames by specifying a higher output frame rate than the
 # input. For example, to go from an input of 4 FPS to one that is sped up to
 # 4x that (16 FPS):

# ffmpeg -i input.mkv -r 16 -filter:v "setpts=0.25*PTS" output.mkv


#  This method is lossless and apart from changing the timestamps, copies the
#  video stream as-is. Use this if you require no other changes to your input
#  video.

# Note that in the following examples, the audio stream is not changed, so it
# should ideally be disabled with -an.

# First, copy the video to a raw bitstream format.

# For H.264:

    # ffmpeg -i input.mp4 -map 0:v -c:v copy -bsf:v h264_mp4toannexb raw.h264

# For H.265:

    # ffmpeg -i input.mp4 -map 0:v -c:v copy -bsf:v hevc_mp4toannexb raw.h265

# Then generate new timestamps while muxing to a container:

    # ffmpeg -fflags +genpts -r 30 -i raw.h264 -c:v copy output.mp4

# Change the value of -r to the desired playback frame rate.


ffmpeg -i "$1" -filter:v "setpts=0.5*PTS" -filter:a "atempo=2.0" "$1-dbltime.mp4"
