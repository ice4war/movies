BASE_IMG := movies:latest
BASE_IMG_VER := movies:v1.0
GHCR_IMG := ghcr.io/ice4war
DOCKER_IMG := docker.io/ice4root

build:
	@pnpm build

dev:
	@pnpm dev

image:
	@docker build . -t ${BASE_IMG}
	@docker tag ${BASE_IMG} ${BASE_IMG_VER}

push:
	@docker tag ${BASE_IMG_VER} ${DOCKER_IMG}/${BASE_IMG_VER}
	@docker tag ${BASE_IMG_VER} ${GHCR_IMG}/${BASE_IMG_VER}

	@docker push ${DOCKER_IMG}/${BASE_IMG_VER}
	@docker push ${GHCR_IMG}/${BASE_IMG_VER}
