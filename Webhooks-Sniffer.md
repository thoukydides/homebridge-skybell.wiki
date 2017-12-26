# Quicker Events by Sniffing Doorbell CoAP Packets

If the [[length of CoAP packets|Protocol CoAP]] transmitted and received by the SkyBell HD doorbell can be observed then it is possible to detect button press and motion events far quicker than is possible by polling the cloud services.

An example of how to do this by running `tcpdump` on the gateway through which the doorbell traffic is routed can be found in this [gist](https://gist.github.com/thoukydides/27eb6abd1bb84c78f2f9a4f0d9d111a2).

Unfortunately it is not possible to distinguish between button press and motion using this technique. Hence, this example always triggers the HomeKit motion sensor event regardless of the actual cause.

## Prerequisites

The following are required to use this technique:
* [homebridge-skybell](https://github.com/thoukydides/homebridge-skybell) should be installed with webhooks configured (i.e. `port` and `secret` specified in `config.json`).
* A gateway/router with `ssh` access enabled and able to run `tcpdump`.

## Installation

Start by [[configuring the webhooks server|Webhooks]].

Then save the [files from this gist](https://gist.github.com/thoukydides/27eb6abd1bb84c78f2f9a4f0d9d111a2) to appropriate locations. On a recent Ubuntu distribution (e.g. Ubuntu 16.04.3 LTS *Xenial*) using `systemd` they should be placed as follows:

File | Location
---- | --------
[`skybell-sniff-pl`](https://gist.github.com/thoukydides/27eb6abd1bb84c78f2f9a4f0d9d111a2#file-skybell-sniff-pl) | `/usr/local/bin/skybell-sniff.pl` (or an alternative location of your choice)
[`skybell-sniff.service`](https://gist.github.com/thoukydides/27eb6abd1bb84c78f2f9a4f0d9d111a2#file-skybell-sniff-service) | `/etc/systemd/system/skybell-sniff.service`
[`skybell-sniff`](https://gist.github.com/thoukydides/27eb6abd1bb84c78f2f9a4f0d9d111a2#file-skybell-sniff) | `/etc/default/skybell-sniff`

### Configure `/etc/systemd/system/skybell-sniff.service`

The following configuration options may need to be tweaked:

Option      | Description
----------- | -----------
`ExecStart` | If the Perl script has been saved to an alternative location then update the path to match.
`User`      | Optionally change this to a suitable non-privileged account. This is recommended but not essential.

### Configure `/etc/default/skybell-sniff`

Modify the following environment variables as appropriate:

Variable                    | Examples                    | Description
--------------------------- | --------------------------- | ----------
`SKYBELL_HOST`              | `skybell` or `192.168.0.42` | The hostname or IP address of the doorbell.
`SKYBELL_NAME`              | `'Doorbell'`                | The name of the doorbell within the SkyBell HD app.
`HOMEBRIDGE_SKYBELL_PORT`   | `47569`                     | The port on which the webhooks server is listening (`port` in `config.json`).
`HOMEBRIDGE_SKYBELL_SECRET` | `'My webhooks secret'`      | The webhooks authentication string (`secret` in `config.json`).
`ROUTER_HOST`               | `192.168.0.1`               | The hostname or IP address of the gateway/router.
`ROUTER_USER`               | `root`                      | The `ssh` username for connecting to the gateway/router to run `tcpdump`.

`SKYBELL_CMD_TCPDUMP` and `SKYBELL_CMD_MOTION` may also be modified to execute different commands to launch `tcpdump` on the router and when a button press or motion is detected.

## Starting and Stopping

Use the following commands to start, stop and monitor the process:

Command                               | Description
------------------------------------- | -----------
`sudo systemctl start skybell-sniff`  | Start process
`sudo systemctl stop skybell-sniff`   | Stop process
`sudo systemctl status skybell-sniff` | Check status
`journalctl -u skybell-sniff -f`      | Monitor activity