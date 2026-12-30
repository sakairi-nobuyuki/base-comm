.PHONY: set-target build flash monitor flash-monitor pi-image pi-test
set-target:
	./scripts/idf-docker.sh set-target
build:
	./scripts/idf-docker.sh build
flash:
	./scripts/idf-docker.sh flash
monitor:
	./scripts/idf-docker.sh monitor
flash-monitor:
	./scripts/idf-docker.sh flash-monitor
pi-image:
	docker build -f Dockerfile.pi -t rover-spi-pi .
pi-test:
	docker run --rm --device /dev/spidev0.0:/dev/spidev0.0 rover-spi-pi
