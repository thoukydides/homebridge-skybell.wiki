# `config.json`

The following values can be specified in the `"platforms"` section of Homebridge's `config.json` file:

Value      | Example                | Required | Description
---------- | ---------------------- | -------- | -----------
`platform` | `"SkyBell"`            | Required | Indicate that this configuration is for the `homebridge-skybell` plugin. Do not change.
`username` | `"skybell@gmail.com"`  | Required | The email address used to log into the SkyBell HD app.
`password` | `"Passw0rd!"`          | Required | The password used to log into the SkyBell HD app.
`port`     | `47569`                | Optional | The port number on which the webhooks server should listen for request. If this is omitted then webhooks are disabled.
`secret`   | `"My webhooks secret"` | Optional | An optional secret phrase used to authenticate webhook requests. If this is included then the same phrase must be included in all webhook requests.

An example is included in the [README](../blob/master/README.md) file.