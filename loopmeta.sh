#!/usr/bin/env bash

# folder_path=$1
# output_file="video_meta.txt"
# # Check for correct number of arguments
# if [ "$#" -ne 1 ]; then
#     arg_err="Usage: $0 <folder_path>"
#     echo "$arg_err"
#     log_message "$arg_err"
#     exit 1
# fi  

# if command -v mediainfo >/dev/null 2>&1; then
#     echo "Starting loopmeta..."
# else
#     echo "mediainfo not found. Please install it."
# fi

# echo "counting number of video files"

# vid_num=$(find $folder_path -type f | wc -l)

# while [$vid_num -ge 0]; do
#     for video_name in $folder_path; do
#         if [ -f "$video_name" ]; then
#         mediainfo --inform="General;File: %FileName%.%FileExtension%\nSize: %FileSize/String%\nDuration: %Duration/String3%\nDate: %Encoded_Date%\nVideo;Resolution: %Width%x%Height%\nFPS: %FrameRate% fps" "$video_name" >> $video_meta
#     fi
#     done

#     ((vid_num--))
# done

folder_path="$1"
output_file="video_meta.txt"

# Check for correct number of arguments
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <folder_path>"
    exit 1
fi

# Check if mediainfo exists
if ! command -v mediainfo >/dev/null 2>&1; then
    echo "mediainfo not found. Please install it."
    exit 1
fi

echo "Starting loopmeta..."

# Video extensions to scan
video_exts=(-iname "*.mp4" -o -iname "*.mkv" -o -iname "*.avi" -o -iname "*.mov" -o -iname "*.webm")

# Count video files
vid_num=$(find "$folder_path" -type f \( "${video_exts[@]}" \) | wc -l)

if [ "$vid_num" -eq 0 ]; then
    echo "No video files found."
    exit 0
fi

echo "Found $vid_num video files"
echo "Writing output to $output_file"

# Clear output file
: > "$output_file"

count=1

# Process videos
find "$folder_path" -type f \( "${video_exts[@]}" \) | while IFS= read -r video_name; do
    echo "[$count/$vid_num] Processing: $(basename "$video_name")"

    mediainfo --inform="General;File: %FileName%.%FileExtension%\nSize: %FileSize/String%\nDuration: %Duration/String3%\nDate: %Encoded_Date%\nVideo;Resolution: %Width%x%Height%\nFPS: %FrameRate% fps\n\n" \
    "$video_name" >> "$output_file"

    ((count++))
done

echo "Done."
