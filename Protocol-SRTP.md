# Doorbell ↔ Cloud ↔ SkyBell HD App SRTP Usage

:warning: *The following description is based on sniffing the (encrypted) packets sent and received by a SkyBell HD doorbell and its companion iPhone app. There may be significant errors and omissions.*

Six SRTP streams are used to send live video and audio between the doorbell and the SkyBell HD, proxied via the cloud services:

SkyBell    | Payload type | Codec                       | Cloud port | Stream direction | Cloud port | Stream direction    |
---------- | ------------ | --------------------------- | ---------- | ---------------- | ---------- | ------------------- |
Camera     | `96`         | Video (H.264)               | *X*        | SkyBell → Cloud  | *X* + 4    | Cloud → iOS/Android |
Microphone | `97`         | Audio (8ksps 16-bit linear) | *X* + 2    | SkyBell → Cloud  | *X* + 6    | Cloud → iOS/Android |
Speaker    | `97`         | Audio (8ksps 16-bit linear) | *X* + 2    | Cloud →  SkyBell | *X* + 6    | iOS/Android → Cloud |

RTCP sender and receiver reports are transmitted on the next higher port number (*X* + 1, *X* + 3, *X* + 5, and *X* + 7).

The cloud services select the SSRC (Synchronisation Source identifier) and encryption key/salt values for each stream. Different SSRC values are used for the camera, microphone and speaker streams. However, all six streams use the same `AES_CM_128_HMAC_SHA1_80` key/salt. This enables the cloud servers to simply forward the SRTP packets without decrypting and re-encrypting them (although it has the information required to do so).