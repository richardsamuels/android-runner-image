IMAGE ?= android-runner-image:local
DOCKER ?= docker
CACHE_IMAGE ?=
CACHE_FLAGS = $(if $(CACHE_IMAGE),--cache-from $(CACHE_IMAGE) --build-arg BUILDKIT_INLINE_CACHE=1)

.PHONY: build test
build:
	$(DOCKER) buildx build --platform linux/amd64 --load $(CACHE_FLAGS) --tag $(IMAGE) .

test: build
	$(DOCKER) run --platform linux/amd64 --rm --network none --cap-drop ALL --security-opt no-new-privileges -i --entrypoint bash $(IMAGE) -s < tools/check.sh
