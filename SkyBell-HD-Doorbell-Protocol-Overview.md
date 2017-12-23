Welcome to the homebridge-skybell wiki!
# SkyBell HD Doorbell Protocol Overview

:warning: *The following description is based on sniffing the (encrypted) packets sent and received by a SkyBell HD doorbell and its companion iPhone app. There may be significant errors and omissions.*

SkyBell HD uses three main protocols between the doorbell, its cloud services hosted on AWS (Amazon Web Services), and the SkyBell HD phone app:
* **CoAP (Constrained Application Protocol)**, presumably over DTLS (Datagram Transport Layer Security):
  * This is the primary protocol used between the doorbell and cloud to exchange status and configuration information.
* **HTTPS (HTTP Secure)**:
  * This is used by the doorbell to send avatar images and recorded video to the cloud.
  * It is also used by the app to communicate with the cloud, including to download previously recorded videos.
* **SRTP (Secure Real-time Protocol)**:
  * This is used to transfer the video and audio for *Watch Live* calls between the doorbell and app (proxied via the cloud) only. The cloud does not record this stream.

(Other protocols such as ARP, DHCP and NTP are also used for their usual purposes.)

All communication between the doorbell and app is routed via the cloud services. The app never connects directly to the doorbell.

## Idle

When the doorbell is idle it periodically:
* Sends messages over CoAP to SkyBell's cloud services, approximately every 30 seconds. These are presumably to indicate the IP address at which the doorbell is reachable. Additional CoAP exchanges of unknown purpose occur occasionally, typically every one or two hours.
* Queries an NTP server to update its clock, approximately every 340 seconds. Each request is to a different server.
* Uploads a new avatar image via HTTPS once per hour. Each upload involves a short request followed by a longer request to a different server. Presumably the first is asking where the image should be pushed.

## Button Press or Motion Event

When the doorbell button is pressed (or motion is detected):
1. The doorbell sends a notifcation over CoAP to SkyBell's cloud services, which forwards the notification via Apple Push Notification service (APNs) or Google Cloud Messaging (GCM) as appropriate. Meanwhile the doorbell begins to record a video locally.
1. When the recording ends the doorbell pushes it to the cloud for storage via an HTTPS request.
1. The app can subsequently poll the list of recordings and download videos for playback, all over HTTPS.
```
    ┌────────────┐        ┌─────┐          ┌──────────┐     ┌─────────────┐
    │ SkyBell HD │        │ AWS │          │ APNs/GCM │     │ iOS/Android │
    └─────┬──────┘        └──┬──┘          └────┬─────┘     └──────┬──────┘
          │                  │                  │                  │
1. <Button pressed>          │                  │                  │
          │                  │                  │                  │
        ┌─┴─┐Notification    │                  │                  │
        │ R │(CoAP)          │Notification      │                  │
        │ e ├───────────────►│(HTTPS)           │Notification      │
        │ c │                ├─────────────────►│(APNS/GCM)        │
        │ o │                │                  ├─────────────────►│
        │ r │                │                  │                  │
        │ d │                │                  │                  │
        │   │                │                  │                  │
        │ v │                │                  │                  │
        │ i │                │                  │                  │
        │ d │                │                  │                  │
        │ e │                │                  │                  │
        │ o │                │                  │                  │
        └─┬─┘                │                  │                  │
2.        │Push video        │                  │                  │
          │(HTTPS)           │                  │                  │
          ├─────────────────►│                  │                  │
          │                  │                  │                  │
3.        │                  │                  │           <App launched>
          │                  │                  │                  │
          │                  │                  │   Poll activities│
          │                  │                  │           (HTTPS)│
          │                  │◄────────────────────────────────────┤
          │                  │                  │    Download video│
          │                  │                  │           (HTTPS)│
          │                  │◄────────────────────────────────────┤
          │                  │                  │                  │
```

## Watch Live

If *Watch Live* is requested from the app then:
1. The app requests a call by sending an HTTPS request to the SkyBell cloud. The cloud selects SRTP parameters and provides them to the app via the HTTPS response and to the doorbell via CoAP.
1. The doorbell and app then start the SRTP streams which are transparently proxied via the cloud services. The doorbell also begins to record a video locally.
1. Either the doorbell or app can terminate the call, via CoAP or HTTPS respectively. The doorbell then pushes the recorded video to the cloud via HTTPS.
```
    ┌────────────┐                  ┌─────┐                  ┌─────────────┐
    │ SkyBell HD │                  │ AWS │                  │ iOS/Android │
    └─────┬──────┘                  └──┬──┘                  └──────┬──────┘
          │                            │                            │
1.        │                            │                       <Watch Live>
          │                            │                            │
          │                            │                Request call│
          │              Request call  │                     (HTTPS)│
          │                    (CoAP)┌─┴─┐◄─────────────────────────┤
          │◄─────────────────────────┤   │                          │
          │                          │   │                          │
2.      ┌─┴─┐Video & audio           │ S │             Video & audio│
        │ R │(SRTP)                  │ R │                    (SRTP)│
        │ e ├───────────────────────►│ T ├─────────────────────────►│
        │ c │───────────────────────►│ P ├─────────────────────────►│
        │ o │◄───────────────────────┤   │◄─────────────────────────┤
        │ r │                        │ p │                          │
        │ d │                        │ r │                          │
        │   │                        │ o │                          │
3.      │ v │                        │ x │            Terminate call│
        │ i │          Terminate call│ y │                   (HTTPS)│
        │ d │                  (CoAP)│   │◄─────────────────────────┤
        │ e │◄───────────────────────┤   │                          │
        │ o │                        └─┬─┘                          │
        └─┬─┘                          │                            │
          │Push video                  │                            │
          │(HTTPS)                     │                            │
          ├───────────────────────────►│                            │
```

A similar sequence occurs if a call is initiated following a button press, except that the doorbell continues its existing video recording.

Six SRTP streams are used:

SkyBell    | Payload type | Codec                       | Cloud port | Stream direction | Cloud port | Stream direction    |
---------- | ------------ | --------------------------- | ---------- | ---------------- | ---------- | ------------------- |
Camera     | `96`         | Video (H.264)               | *X*        | SkyBell → Cloud  | *X* + 4    | Cloud → iOS/Android |
Microphone | `97`         | Audio (8ksps 16-bit linear) | *X* + 2    | SkyBell → Cloud  | *X* + 6    | Cloud → iOS/Android |
Speaker    | `97`         | Audio (8ksps 16-bit linear) | *X* + 2    | Cloud →  SkyBell | *X* + 6    | iOS/Android → Cloud |

RTCP sender and receiver reports are transmitted on the next higher port number.

The cloud services select the SSRC (Synchronisation Source identifier) and encryption key/salt values for each stream. Different SSRC values are used for the camera, microphone and speaker streams. However, all six streams use the same `AES_CM_128_HMAC_SHA1_80` key/salt. This enables the cloud servers to simply forward the SRTP packets without decrypting and reencrypting them (although it has the information required to do so).