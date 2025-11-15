FROM debian:bookworm-slim AS build_stage
ARG PUID=1000

ENV USER=steam
ENV HOMEDIR="/home/${USER}"
ENV STEAMCMDDIR="${HOMEDIR}/steamcmd"

RUN set -x \
	# Install, update & upgrade packages
	&& apt-get update \
	&& apt-get install -y --no-install-recommends --no-install-suggests \
		lib32stdc++6=12.2.0-14+deb12u1 \
		lib32gcc-s1=12.2.0-14+deb12u1 \
		ca-certificates=20230311+deb12u1 \
		nano=7.2-1+deb12u1 \
		curl=7.88.1-10+deb12u14 \
		locales=2.36-9+deb12u13 \
	&& sed -i -e 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
	&& dpkg-reconfigure --frontend=noninteractive locales \
	# Create unprivileged user
	&& useradd -u "${PUID}" -m "${USER}" \
	# Download SteamCMD, execute as user
	&& su "${USER}" -c \
		"mkdir -p \"${STEAMCMDDIR}\" \
                && curl -fsSL 'https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz' | tar xvzf - -C \"${STEAMCMDDIR}\" \
                && \"./${STEAMCMDDIR}/steamcmd.sh\" +quit \
                && ln -s \"${STEAMCMDDIR}/linux32/steamclient.so\" \"${STEAMCMDDIR}/steamservice.so\" \
                && mkdir -p \"${HOMEDIR}/.steam/sdk32\" \
                && ln -s \"${STEAMCMDDIR}/linux32/steamclient.so\" \"${HOMEDIR}/.steam/sdk32/steamclient.so\" \
                && ln -s \"${STEAMCMDDIR}/linux32/steamcmd\" \"${STEAMCMDDIR}/linux32/steam\" \
                && mkdir -p \"${HOMEDIR}/.steam/sdk64\" \
                && ln -s \"${STEAMCMDDIR}/linux64/steamclient.so\" \"${HOMEDIR}/.steam/sdk64/steamclient.so\" \
                && ln -s \"${STEAMCMDDIR}/linux64/steamcmd\" \"${STEAMCMDDIR}/linux64/steam\" \
                && ln -s \"${STEAMCMDDIR}/steamcmd.sh\" \"${STEAMCMDDIR}/steam.sh\"" \
	# Symlink steamclient.so; So misconfigured dedicated servers can find it
 	&& ln -s "${STEAMCMDDIR}/linux64/steamclient.so" "/usr/lib/x86_64-linux-gnu/steamclient.so" \
	&& rm -rf /var/lib/apt/lists/*

FROM build_stage AS bookworm-root
WORKDIR ${STEAMCMDDIR}

FROM bookworm-root AS bookworm

# Switch to root user for installation and configuration
USER root

# Set environment variables for SteamCMD and Enshrouded Server
ENV STEAMAPPDIR="/home/steam/enshrouded"

# App installation
RUN dpkg --add-architecture i386 && apt-get update && \
    apt-get install -y \
    wine32:i386 \
    wine64 \
    gettext \
    dos2unix

# Switch back to the steam user for game installation and running
USER ${USER}

# Prepare Server Directory
RUN mkdir -p $STEAMAPPDIR
WORKDIR $STEAMAPPDIR

# Copy server configuration template
COPY enshrouded_server.json.template $STEAMAPPDIR/enshrouded_server.json.template

# Copy and use a start script to manage updates and start the server
# Copy the entrypoint and make sure it has correct line endings and execute bits
COPY --chmod=755 entrypoint.sh $STEAMAPPDIR/entrypoint.sh

# Ensure the script uses LF line endings and is executable (convert if needed)
USER root
RUN if command -v dos2unix >/dev/null 2>&1; then dos2unix /home/steam/enshrouded/entrypoint.sh || true; fi && \
    chmod +x /home/steam/enshrouded/entrypoint.sh
USER ${USER}

# Expose Necessary Ports
EXPOSE 15636/tcp 15636/udp 15637/tcp 15637/udp

# Set the entry point to the start script (exec form: runs the script directly)
ENTRYPOINT ["/bin/bash", "/home/steam/enshrouded/entrypoint.sh"]
