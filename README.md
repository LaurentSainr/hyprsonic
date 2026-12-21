grep -m1 '^deb .*trixie ' /etc/apt/sources.list | sed 's/trixie /trixie-backports /' | sudo tee /etc/apt/sources.list.d/backports.list && sudo apt update
