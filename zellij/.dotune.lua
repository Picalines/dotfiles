if not Path.which 'zellij' then
	return
end

local src = Path.here
local dst = OS.match {
	windows = Windows.roaming_app_data / 'Zellij/config',
	unix = XDG.config / 'zellij',
}

Dot.link((src / 'config.kdl'):to(dst))

for _, layout in ipairs { 'default.kdl', 'home.kdl' } do
	Dot.link((src / 'layouts' / layout):to(dst / 'layouts'))
end
