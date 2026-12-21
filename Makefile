IMAGE ?= android-runner-image:local
DOCKER ?= docker

.PHONY: build test
build:
	$(DOCKER) buildx build --platform linux/amd64 --load --tag $(IMAGE) .

test: build
	$(DOCKER) run --platform linux/amd64 --rm --network none --cap-drop ALL --security-opt no-new-privileges -i --entrypoint bash $(IMAGE) -s < tools/check.sh
