# Configuration checklist

## AI proxy contract
Set a build setting `JUNO_AI_ENDPOINT` to your HTTPS endpoint. It must accept:
```json
{"message":"Find coordinates of Berlin","product":"Juno GPS"}
```
and return:
```json
{"reply":"Berlin is approximately 52.5200° N, 13.4050° E."}
```
The endpoint must keep provider credentials server-side. Add authentication, abuse prevention, usage quotas and privacy disclosures before shipping.

## StoreKit
Create an auto-renewable subscription with product identifier:
`com.juno.gps.pro.monthly`
Set the price in App Store Connect (including the intended €4.99 tier), configure subscription group metadata, localization, review information and server notifications if needed. The app reads the verified current entitlement; a missing product is treated as unconfigured rather than a successful purchase.

## Location
The app requests When In Use authorization only. It does not request Always authorization or background tracking. The iOS permission string is generated from `project.yml`.

## Device integrations
No hardware vendor, protocol, accessory entitlement or device SDK was supplied. Implement a vendor-specific adapter only after documenting the supported hardware, pairing, transport, authentication and disconnect semantics. Never infer a connected state without a successful handshake.
