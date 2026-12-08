# Totem Java parent POM — Make drives Maven (prefs).
# Domain/repo: CodeArtifact totem/java in us-east-1.

.PHONY: help login install verify deploy clean print-version

AWS_REGION ?= us-east-1
CODEARTIFACT_DOMAIN ?= totem
CODEARTIFACT_DOMAIN_OWNER ?= 196955943663
CODEARTIFACT_REPO ?= java
MVN ?= mvn
MVN_SETTINGS ?= $(HOME)/.m2/totem-codeartifact-settings.xml

DEFAULT: help

help: ## Show targets
	@grep -E '^[a-zA-Z0-9_.-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-16s %s\n", $$1, $$2}'
	@echo ""
	@echo "Typical: make login && set -a && source .codeartifact.env && set +a && make deploy"

login: ## Export CODEARTIFACT_REPO_URL + write Maven settings with token (us-east-1)
	@ENDPOINT=$$(aws codeartifact get-repository-endpoint \
		--domain $(CODEARTIFACT_DOMAIN) \
		--domain-owner $(CODEARTIFACT_DOMAIN_OWNER) \
		--repository $(CODEARTIFACT_REPO) \
		--format maven \
		--region $(AWS_REGION) \
		--query repositoryEndpoint --output text) || exit 1; \
	TOKEN=$$(aws codeartifact get-authorization-token \
		--domain $(CODEARTIFACT_DOMAIN) \
		--domain-owner $(CODEARTIFACT_DOMAIN_OWNER) \
		--region $(AWS_REGION) \
		--query authorizationToken --output text) || exit 1; \
	mkdir -p "$$HOME/.m2"; \
	printf '%s\n' \
		'<?xml version="1.0" encoding="UTF-8"?>' \
		'<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"' \
		'          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"' \
		'          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0 https://maven.apache.org/xsd/settings-1.0.0.xsd">' \
		'  <servers>' \
		'    <server>' \
		'      <id>codeartifact</id>' \
		'      <username>aws</username>' \
		"      <password>$$TOKEN</password>" \
		'    </server>' \
		'  </servers>' \
		'</settings>' > "$(MVN_SETTINGS)"; \
	echo "export CODEARTIFACT_REPO_URL=$$ENDPOINT" > .codeartifact.env; \
	echo "CODEARTIFACT_REPO_URL=$$ENDPOINT"; \
	echo "Wrote $(MVN_SETTINGS) (token ~12h) and .codeartifact.env"

install: ## mvn clean install (local ~/.m2; CodeArtifact optional)
	@if [ -n "$${CODEARTIFACT_REPO_URL:-}" ] && [ -f "$(MVN_SETTINGS)" ]; then \
		$(MVN) -s "$(MVN_SETTINGS)" clean install; \
	else \
		$(MVN) clean install; \
	fi

verify: ## mvn clean verify
	@if [ -n "$${CODEARTIFACT_REPO_URL:-}" ] && [ -f "$(MVN_SETTINGS)" ]; then \
		$(MVN) -s "$(MVN_SETTINGS)" clean verify; \
	else \
		$(MVN) clean verify; \
	fi

deploy: ## Deploy SNAPSHOT parent to CodeArtifact totem/java
	@test -n "$${CODEARTIFACT_REPO_URL:-}" || (echo "Run: make login && set -a && source .codeartifact.env && set +a"; exit 1)
	@test -f "$(MVN_SETTINGS)" || (echo "Missing $(MVN_SETTINGS) — run make login"; exit 1)
	$(MVN) -s "$(MVN_SETTINGS)" clean deploy

clean: ## mvn clean
	$(MVN) -q clean

print-version: ## Print project.version
	@$(MVN) -q help:evaluate -Dexpression=project.version -DforceStdout
	@echo
