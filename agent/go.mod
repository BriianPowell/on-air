module github.com/brianpowell/on-air

go 1.26.3

require (
	github.com/brianpowell/on-air/protocol v0.0.0-00010101000000-000000000000
	github.com/eclipse/paho.mqtt.golang v1.5.2
	github.com/go-ole/go-ole v1.3.0
	github.com/moutend/go-wca v0.3.0
	golang.org/x/sys v0.51.0
	gopkg.in/yaml.v3 v3.0.1
)

require (
	codeberg.org/chavacava/garif v0.2.1 // indirect
	github.com/BurntSushi/toml v1.6.0 // indirect
	github.com/fatih/color v1.19.0 // indirect
	github.com/fatih/structtag v1.2.0 // indirect
	github.com/gorilla/websocket v1.5.3 // indirect
	github.com/hashicorp/go-version v1.9.0 // indirect
	github.com/mattn/go-colorable v0.1.14 // indirect
	github.com/mattn/go-isatty v0.0.22 // indirect
	github.com/mgechev/revive v1.17.1 // indirect
	github.com/revive-lint/dots v1.1.0 // indirect
	github.com/spf13/afero v1.15.0 // indirect
	golang.org/x/mod v0.41.0 // indirect
	golang.org/x/net v0.59.0 // indirect
	golang.org/x/sync v0.23.0 // indirect
	golang.org/x/text v0.42.0 // indirect
	golang.org/x/tools v0.50.0 // indirect
)

tool github.com/mgechev/revive

replace github.com/brianpowell/on-air/protocol => ../protocol
