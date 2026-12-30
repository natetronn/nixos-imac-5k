-- A Bluetooth audio output that appears (headphones or a speaker connecting) becomes the chosen default output,
-- as if picked in an audio switcher. Picking another output afterwards wins as usual. When the Bluetooth device
-- disconnects, WirePlumber falls back to the output chosen before it (its stored history of choices).

log = Log.open_topic ("s-custom")

SimpleEventHook {
  name = "custom/bluetooth-output-default",
  interests = {
    EventInterest {
      Constraint { "event.type", "=", "node-added" },
      Constraint { "media.class", "=", "Audio/Sink" },
      Constraint { "device.api", "=", "bluez5" },
    },
  },
  execute = function (event)
    local node = event:get_subject ()
    local name = node.properties ["node.name"]
    local metadata = event:get_source ():call ("get-object-manager", "metadata"):lookup {
      Constraint { "metadata.name", "=", "default" },
    }
    if not name or not metadata then
      return
    end
    log:info (node, "Bluetooth output " .. name .. " connected: making it the default output")
    metadata:set (0, "default.configured.audio.sink", "Spa:String:JSON",
        Json.Object { ["name"] = name }:to_string ())
  end
}:register ()
