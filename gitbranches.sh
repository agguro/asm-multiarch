#!/bin/bash

# Loop door alle submappen in de huidige directorie
for dir in */; do
    if [ -d "$dir/.git" ]; then
        cd "$dir" || continue
        echo -e "\n⚙️  Branches voor: \033[1;32m$(basename "$(pwd)")\033[0m"
        git branch -a -v --color=always | sed 's/^/  /'
        cd ..
    fi
done
