# Need a base image with Jekyll and Ruby installed
# The official Jekyll image is a good choice as it comes pre-configured with everything needed to build and serve Jekyll sites.

# Pin the exact patch version and digest. A floating tag (e.g. ruby:4) moves to new Ruby releases
# that native gems may not compile against yet, and even an exact tag can be rebuilt.
# Dependabot proposes upgrades.
FROM ruby:4.0.10-slim-trixie@sha256:a8dbaa17068941812c9eeee3cfccf8ee4e46ca862eb70edf12659bc261b49f57

ARG TARGETARCH=amd64
# Version of yq to install. I wish we could get dependabot to tell us about this dependency as well.
ARG YQ_VERSION=4.55.1

# Native gems (e.g., bigdecimal) require a compiler toolchain on slim images.
RUN apt-get update \
	&& apt-get install -y --no-install-recommends curl build-essential rsync openssl libssl-dev \
	&& rm -rf /var/lib/apt/lists/* \
	&& curl --fail --location --retry 3 \
		"https://github.com/mikefarah/yq/releases/download/v${YQ_VERSION}/yq_linux_${TARGETARCH}" \
		--output /tmp/yq \
	&& chmod +x /tmp/yq \
	&& /tmp/yq --version \
	&& mv /tmp/yq /usr/local/bin/yq

# Use the Bundler shipped with the base image; never download another one to match a lockfile.
ENV BUNDLE_VERSION=system

# copy the jekyll base files to the container
WORKDIR /app

COPY drjekyll/. /app/docs/
COPY entrypoint.sh /entrypoint.sh

# Install dependencies
RUN bundle config set path /app/docs/vendor/bundle && BUNDLE_FROZEN=true bundle install --gemfile=/app/docs/Gemfile

RUN chmod +x /entrypoint.sh

CMD [ "/entrypoint.sh" ]
