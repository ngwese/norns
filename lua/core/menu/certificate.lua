-- SYSTEM > SETTINGS > CERTIFICATE
-- shows the leaf sha256 fingerprint maiden writes beside its tls material so
-- a person at the device can compare it to the browser certificate warning.

-- FIXME: this is fragile, default path used in maiden when not overridden
local fingerprint_path = "/home/we/.local/share/maiden/tls/leaf.sha256"

local m = {
  lines = {},
}

local function load_fingerprint()
  m.lines = {}
  local fd = io.open(fingerprint_path, "r")
  if not fd then
    m.lines = { "(no fingerprint found)" }
    return
  end
  local raw = fd:read("*l") or ""
  fd:close()
  local hex = raw:gsub(":", ""):gsub("%s", ""):upper()
  if #hex ~= 64 then
    m.lines = { "(bad fingerprint file)" }
    return
  end
  -- 16 hex chars per line
  for i = 1, 4 do
    local chunk = hex:sub((i - 1) * 16 + 1, i * 16)
    table.insert(m.lines, chunk:sub(1, 8) .. " " .. chunk:sub(9, 16))
  end
end

m.key = function(n, z)
  if n == 2 and z == 1 then
    _menu.set_page("SETTINGS")
  end
end

m.enc = norns.none

m.redraw = function()
  screen.clear()
  screen.level(4)
  screen.move(0, 10)
  screen.text("MAIDEN LEAF SHA-256")
  screen.level(15)
  for i, line in ipairs(m.lines) do
    screen.move(0, 20 + 10 * i)
    screen.text(line)
  end
  screen.update()
end

m.init = function()
  load_fingerprint()
end

m.deinit = norns.none

return m
