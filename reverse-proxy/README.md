# Reverse SSH tunnel

Run a native OpenSSH reverse TCP forward as a systemd user service. The remote server listens on `127.0.0.1` and forwards connections to a port on the machine running the service. SSH keepalives detect an unresponsive peer, and systemd restarts the tunnel after a disconnect or startup failure.

## Install

Use a Linux machine with OpenSSH and a running systemd user manager. Set up noninteractive SSH login and record the verified server host key in `~/.ssh/known_hosts` or `${XDG_CONFIG_HOME:-$HOME/.config}/reverse-proxy/known_hosts`. The remote SSH server must permit remote TCP forwarding and use `GatewayPorts no` or `GatewayPorts clientspecified` for this connection. `GatewayPorts yes` would make the listener reachable on all interfaces.

```sh
./install.sh tunnel-host 2222 22
```

`tunnel-host` is an SSH config alias or `user@hostname`. The last argument is the local port and defaults to `22`. Run the installer again to update the same service. To start it at boot and keep it running after logout, run `loginctl enable-linger "$USER"`.

On the remote server, connect through the example tunnel with `ssh -p 2222 local-user@127.0.0.1`. Check the service on the machine running it with `systemctl --user status reverse-proxy.service` or follow its logs with `journalctl --user -fu reverse-proxy.service`.
