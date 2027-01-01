#!/bin/bash

function url_checker() {
    echo $url;
    if [[ $url == *"youtube.com"* || $url == *"youtu.be"* ]]; then
        echo "Valid YouTube URL"
        if [[ $url == *"playlist"* ]]; then
            echo "Playlist detected."
            url_type="playlist"
        fi
    else
        echo "Invalid URL. Please enter a valid YouTube URL."
        read url
        url_checker $url
    fi
}

function playlist_lister() {
    read -p "Enter playlist start index (default is 1): " start_index
    read -p "Enter playlist end index (default is last video): " end_index
    if [[ -z "$start_index" ]]; then
        start_index=1
    fi
    if [[ -z "$end_index" ]]; then
        end_index=""
    fi
    yt-dlp -F --playlist-items "$start_index-$end_index" $url &> formatlist.txt
    grep -oE "https?://[^ ]+" formatlist.txt > links.txt
    grep "watch" links.txt > links.filtered.txt
    mv links.filtered.txt links.txt
    playlist_video_count=$(wc -l < links.txt)
    echo $playlist_video_count 
}

function playlist_download() {
    echo "This msg from playlist link"
    for link in $(cat links.txt); do
        echo "Downloading video: $link"
        yt-dlp -F $link
        echo "Enter the format code you want to download for this video"
        read format_code
        echo "$format_code" >> formatcode.txt
    done
    for link in $(cat links.txt); do
        echo "Downloading video: $link"
        format_code=$(sed -n "${i}p" formatcode.txt)
        echo "Downloading with format code: $format_code"
        yt-dlp -f "$format_code" --downloader aria2c $link
        i=$((i + 1))
    done
    rm formatlist.txt links.txt formatcode.txt
}

function video_download() {
    echo "This msg from single video link"
    yt-dlp -F $url
    echo "Enter the format code you want to download"
    read format_code
    yt-dlp -f "$format_code" --downloader aria2c $url
}

echo ""
echo "YT-DLP Automation Script"
echo ""
echo "Enter the URL of the video or playlist"
read url
url_checker $url 
echo $url_type
if [[ $url_type == "playlist" ]]; then
    echo "This msg from playlist link"
    playlist_lister
    playlist_download
else
    video_download
fi
