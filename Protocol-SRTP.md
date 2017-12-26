# Doorbell ↔ Cloud ↔ SkyBell HD App SRTP Usage

:warning: *The following description is based on sniffing the (encrypted) packets sent and received by a SkyBell HD doorbell and its companion iPhone app. There may be significant errors and omissions.*

*Watch Live* calls are carried over six SRTP as described below.

Refer to the [[overview|Protocol Overview]] and [[HTTPS requests|Protocol HTTPS]] for details of how these streams are established.

## SRTP Streams

Six SRTP streams are used to send live video and audio between the doorbell and the SkyBell HD, proxied via the cloud services. All parameters are selected by the cloud services:

SkyBell    | Payload type | Codec                       | Cloud port | Stream direction | Cloud port | Stream direction    |
---------- | ------------ | --------------------------- | ---------- | ---------------- | ---------- | ------------------- |
Camera     | `96`         | Video (H.264)               | *X*        | SkyBell → Cloud  | *X* + 4    | Cloud → iOS/Android |
Microphone | `97`         | Audio (8ksps 16-bit linear) | *X* + 2    | SkyBell → Cloud  | *X* + 6    | Cloud → iOS/Android |
Speaker    | `97`         | Audio (8ksps 16-bit linear) | *X* + 2    | Cloud →  SkyBell | *X* + 6    | iOS/Android → Cloud |

Note that the same port numbers are used for the audio streams in both directions.

## RTCP (RTP Control Protocol)

RTCP sender and receiver reports are transmitted on the next higher port number (*X* + 1, *X* + 3, *X* + 5, and *X* + 7).

## SSRC (Synchronisation Source identifier)

Different SSRC values are used for the camera, microphone and speaker streams. The same SSRC values are used for the same stream between the doorbell and cloud, and between the cloud and app.

## Cryptographic Attributes

The same `AES_CM_128_HMAC_SHA1_80` crypto-suite and key/salt values are used for all six streams.

This enables the cloud servers to simply forward the SRTP packets without decrypting and re-encrypting them. However, since the cloud services know the key/salt values this cannot be considered end-to-end encryption.