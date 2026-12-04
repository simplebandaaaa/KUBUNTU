FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# 1. Base packages, Desktop, xrdp aur Firefox ESR
RUN apt-get update && apt-get install -y --no-install-recommends \
    xrdp \
    xorgxrdp \
    xserver-xorg-core \
    xfce4 \
    xfce4-terminal \
    xfce4-panel-profiles \
    dbus-x11 \
    sudo \
    curl \
    wget \
    git \
    ca-certificates \
    firefox-esr \
    plank \
    gnome-themes-extra \
    adwaita-icon-theme \
    fonts-inter \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 2. User 'ubuntu' banayein (sudo ke saath)
RUN useradd -m -s /bin/bash -G sudo ubuntu && \
    echo "ubuntu:ubuntu" | chpasswd && \
    echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu && \
    chmod 0440 /etc/sudoers.d/ubuntu

# 3. macOS Themes (WhiteSur) install karein
USER ubuntu
WORKDIR /home/ubuntu

# GTK Theme (--depth=1 added for speed & reliability)
RUN git clone --depth=1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git /tmp/WhiteSur-gtk-theme && \
    cd /tmp/WhiteSur-gtk-theme && \
    ./install.sh -d ~/.themes -c light -t default && \
    rm -rf /tmp/WhiteSur-gtk-theme

# Icon Theme (--depth=1 added)
RUN git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/WhiteSur-icon-theme && \
    cd /tmp/WhiteSur-icon-theme && \
    ./install.sh -d ~/.icons && \
    rm -rf /tmp/WhiteSur-icon-theme

# Cursor Theme (--depth=1 added)
RUN git clone --depth=1 https://github.com/vinceliuice/WhiteSur-cursors.git /tmp/WhiteSur-cursors && \
    cd /tmp/WhiteSur-cursors && \
    mkdir -p ~/.icons && cp -r dist ~/.icons/WhiteSur-cursors && \
    rm -rf /tmp/WhiteSur-cursors

# 4. XFCE ko macOS jaisa set karein (Panel + Dock)
# Cupertino profile load karein (macOS jaisa Top Bar)
RUN xfce4-panel-profiles load /usr/share/xfce4-panel-profiles/Cupertino.tar.bz2 || true

# Themes ko default apply karein (XFCE settings mein)
RUN mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml/ && \
    printf '<?xml version="1.0" encoding="UTF-8"?>\n<channel name="xsettings" version="1.0">\n  <property name="Net" type="empty">\n    <property name="ThemeName" type="string" value="WhiteSur-Light"/>\n    <property name="IconThemeName" type="string" value="WhiteSur"/>\n  </property>\n</channel>' > ~/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml

# Plank Dock ko autostart mein daalein
RUN mkdir -p ~/.config/autostart && \
    cp /usr/share/applications/plank.desktop ~/.config/autostart/

# 5. XFCE session setup
RUN echo "startxfce4" > /home/ubuntu/.xsession && \
    chmod +x /home/ubuntu/.xsession

USER root

# 6. xrdp startwm.sh fix (dbus aur xfce sahi se chalne ke liye)
RUN printf '#!/bin/sh\n\
unset DBUS_SESSION_BUS_ADDRESS\n\
unset XDG_RUNTIME_DIR\n\
export XDG_CURRENT_DESKTOP=XFCE\n\
exec startxfce4\n' > /etc/xrdp/startwm.sh && \
    chmod +x /etc/xrdp/startwm.sh

# 7. xrdp permissions
RUN adduser xrdp ssl-cert && \
    mkdir -p /var/run/xrdp && \
    chown xrdp:xrdp /var/run/xrdp && \
    chown -R ubuntu:ubuntu /home/ubuntu

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 3389
CMD ["/start.sh"]
