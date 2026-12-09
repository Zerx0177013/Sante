module qrgen

go 1.26.8

require github.com/skip2/go-qrcode v0.0.0-20200617195104-da1b6568686e // indirect

require (
	github.com/rabbitmq/amqp091-go v1.17.0
	qrcommun v0.0.0
)

replace qrcommun => ../qrcommun
