pacman -Qe | awk '{print $1}' > ~/pkglist.txt
git add .config/hypr/
git add .config/kitty/
git add .config/rofi/
git add .config/waybar/
git add .config/wlogout/
git add .config/fastfetch/
git add .zshrc
git add pkglist.txt
git add install.sh

git commit -m "message"
git push