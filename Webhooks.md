# Webhooks

This plugin supports webhooks that can be used to supplement polling of the SkyBell cloud to detect button press and motion events. Use of the webhooks is entirely optional.

Webhooks are enabled by adding a `port` value in the `config.json` file to specify the port number on which the web server should listen for requests. An optional `secret` phrase may also be specified to authenticate webhook requests.

Two URLs are supported corresponding to button press and motion events:
* `/homebridge-skybell/trigger/button`
* `/homebridge-skybell/trigger/motion`

To trigger an event issue a `PUT` request to one of these URLs with the following data:
```JSON
{
    "name":         "Front Door",
    "secret":       "My webhooks secret"
}
```
The `name` should be the name of the doorbell as configured in the SkyBell HD app, and the `secret` should match the value in the `config.json` file.

## Command Line Trigger

For example, to trigger a button press on the same machine that is running the Homebridge server:
```Shell
curl -d '{"name":"Front Door","secret":"My webhooks secret"}' http://localhost:47569/homebridge-skybell/trigger/button
```

Obviously the name, port number, and secret should be replaced by appropriate values.

## Duplicate Event Suppression

Enabling webhooks does not prevent this plugin from polling the SkyBell cloud API. Events can be triggered from either source.

In order to prevent duplicate HomeKit triggers, if a webhook event is received then this plugin suppresses events from the SkyBell cloud for a period of 10 minutes afterwards (or vice versa if the SkyBell cloud event occurred first). This behaviour is implemented independently for each combination of doorbell and event type (button press or motion).

In practice this means that the event notification will be used from the quickest source.

### IFTTT Integration

*(This particular example is of dubious benefit because the SkyBell IFTTT channel is typically slower than this plugin polling the SkyBell cloud directly.)*

This plugin's webhooks can be invoked from an [IFTTT](https://ifttt.com/) applet. For example to trigger from [SkyBell IFTTT](https://ifttt.com/skybell) channel events an applet should be created as follows:
* **If this**
  * *SkyBell HD*
    * *Your SkyBell HD's button was pressed*
* **then that:**
  * *Webhooks*
     * *Make a web request*
       * URL: `http://myserver.duckdns.org:47569/homebridge-skybell/trigger/button`
       * Method: `POST`
       * Content Type: `application/json`
       * Body: `{"name":"{{DeviceName}}","secret":"My webhooks secret"}`

Again, the host name, port number and secret should be replaced by appropriate values. IFTTT will substitute `{{DeviceName}}` automatically with the correct name; it is does not need to be set manually.

A suitable port forwarding rule may need to be configured so that IFTTT can access the webhooks server if it behind NAT (network address translation). It may also be necessary to use a dynamic DNS host such as [Duck DNS](http://www.duckdns.org/) to obtain a static host name.

Separate applets will need to be created for each doorbell. For motion detection events the *Your SkyBell HD detected motion* trigger should be used instead.
