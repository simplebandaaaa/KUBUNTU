FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# 1. Base packages (Xorg, XFCE, xrdp)
RUN apt-get update && apt-get install -y --no-install-recommends \
    xrdp \
    xorgxrdp \
    xserver-xorg-core \
    xfce4 \
    xfce4-terminal \
    dbus-x11 \
    sudo \
    curl \
    wget \
    ca-certificates \
    bzip2 \
    libgtk-3-0 \
    libdbus-glib-1-2 \
    libxt6 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 2. Ubuntu user nahi hai, naya user banayein
RUN useradd -m -s /bin/bash -G sudo ubuntu && \
    echo "ubuntu:ubuntu" | chpasswd && \
    echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu

# 3. Firefox ESR 38.5.0 (2015) download aur install
# Mozilla archive se direct tar.bz2 le rahe hain [citation:16][citation:20]
RUN wget -q https://archive.mozilla.org/pub/firefox/releases/38.5.0esr/linux-x86_64/en-US/firefox-38.5.0esr.tar.bz2 -O /tmp/firefox.tar.bz2 && \
    mkdir -p /opt/firefox && \
    tar -xjf /tmp/firefox.tar.bz2 -C /opt/ && \
    ln -s /opt/firefox/firefox /usr/local/bin/firefox && \
    rm /tmp/firefox.tar.bz2

# 4. xrdp ko Xorg use karne ke liye set karein (sesman.ini)
# Debian par default Xorg path /usr/lib/xorg/Xorg hota hai 
RUN sed -i 's|^param=Xorg|param=/usr/lib/xorg/Xorg|' /etc/xrdp/sesman.ini || true

# 5. XFCE session setup
RUN echo "startxfce4" > /home/ubuntu/.xsession && \
    chmod +x /home/ubuntu/.xsession && \
    chown -R ubuntu:ubuntu /home/ubuntu

# 6. startwm.sh mein XFCE launch aur dbus fix
RUN printf '#!/bin/sh\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
unset XDG_RUNTIME_DIR\n\
export XDG_CURRENT_DESKTOP=XFCE\n\
exec startxfce4\n' > /etc/xrdp/startwm.sh && \
    chmod +x /etc/xrdp/startwm.sh

# 7. xrdp permissions
RUN adduser xrdp ssl-cert && \
    mkdir -p /var/run/xrdp && \
    chown xrdp:xrdp /var/run/xrdp

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 3389
CMD ["/start.sh"]
