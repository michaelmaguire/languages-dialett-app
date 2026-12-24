# The steps of a release: store/README.md, "A new version". Every run is logged to logs/<target>-<time>.log.
.PHONY: update-data release-bundle release-tag

# Refresh dialett.json from ../languages-dialett (or DATA_REPO=path)
update-data:
	@scripts/with-log.sh $@ scripts/update-data.sh

# Test, build and check the signed bundle for Google Play
release-bundle:
	@scripts/with-log.sh $@ scripts/release-bundle.sh

# Tag the release and push it to GitHub
release-tag:
	@scripts/with-log.sh $@ scripts/release-tag.sh
