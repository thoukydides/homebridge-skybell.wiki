# homebridge-skybell

SkyBell HD Wi-Fi video doorbell plugin for [Homebridge](https://github.com/nfarina/homebridge).

The [README](https://github.com/thoukydides/homebridge-skybell) file explains how to install this plugin.

## Reducing Button Press and Motion Event Latency

If the [[CoAP|Protocol CoAP]] packets transmitted and received by the SkyBell HD doorbell can be observed then it is possible to detect button press and motion events far quicker than is possible by polling the cloud services:
* [[Low-latency Events by Monitoring CoAP Packets|Low Latency Events]]

## SkyBell HD Protocol

For details of the protocol used between SkyBell HD doorbells, their cloud services, and the SkyBell HD phone app see:
* [[Overview|Protocol Overview]]
* [[App ↔ Cloud (HTTPS)|Protocol HTTPS]]
* [[Doorbell ↔ Cloud (CoAP)|Protocol CoAP]]