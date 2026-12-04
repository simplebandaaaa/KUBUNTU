FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# 1. Base packages, xrdp, XFCE, aur Firefox ESR ek hi saath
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
    firefox-esr \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 2. Ubuntu user banayein aur usko sudo (root) permission dein
RUN useradd -m -s /bin/bash -G sudo ubuntu && \
    echo "ubuntu:ubuntu" | chpasswd && \
    echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu && \
    chmod 0440 /etc/sudoers.d/ubuntu

# 3. XFCE session setup
RUN echo "startxfce4" > /home/ubuntu/.xsession && \
    chmod +x /home/ubuntu/.xsession && \
    chown -R ubuntu:ubuntu /home/ubuntu

# 4. xrdp startwm.sh fix (taake dbus aur xfce sahi se chalein)
RUN printf '#!/bin/sh\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
unset XDG_RUNTIME_DIR\n\
export XDG_CURRENT_DESKTOP=XFCE\n\
exec startxfce4\n' > /etc/xrdp/startwm.sh && \
    chmod +x /etc/xrdp/startwm.sh

# 5. xrdp permissions aur runtime directory
RUN adduser xrdp ssl-cert && \
    mkdir -p /var/run/xrdp && \
    chown xrdp:xrdp /var/run/xrdp

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 3389
CMD ["/start.sh"]
