# totem-java-parent

Totem Java **parent / super POM** for product services (Ident, Accounts, …).

| Pin | Value |
|-----|-------|
| Coordinates | `tech.rsqn.totem:totem-java-parent:0.0.1-SNAPSHOT` |
| Spring Boot | **3.4.13** (`spring-boot-starter-parent`) |
| Java | **21** |
| useful-things | **1.0.103-SNAPSHOT** via CodeArtifact `totem` / `java` (**us-east-1**) |
| Deploy | CDK at the service layer (not this repo); no Serverless Framework |
| Style | No Lombok; field injection + plain getters/setters (service code) |

## Why a new repo

| Existing | Role | Why not the Totem app parent |
|----------|------|------------------------------|
| `rsqn/rsqn-oss-super-pom` | OSS lib publish (Sonatype / GPL) | Inventory: **skip** as app parent |
| `rsqn/useful-things` | Shared libraries | Library reactor; inherits OSS super-pom |
| `rsqn/totem-service-base` | Empty 2021 stub | No POM DNA to revive |

This repo mirrors the OSS super-pom pattern for **product** services: Boot + Java + useful-things pins + CodeArtifact.

## Consume

```xml
<parent>
  <groupId>tech.rsqn.totem</groupId>
  <artifactId>totem-java-parent</artifactId>
  <version>0.0.1-SNAPSHOT</version>
</parent>
```

Then declare dependencies **without versions** for managed coords (`lambda-utilities`, `authz-utilities`, AWS SDK v2 modules, `nimbus-jose-jwt`, Lambda Java runtime).

## Make / Maven

```bash
make login
set -a && source .codeartifact.env && set +a
make install    # local ~/.m2
make deploy     # publish SNAPSHOT to CodeArtifact
```

`make login` writes `~/.m2/totem-codeartifact-settings.xml` (token ~12h) and `.codeartifact.env`.

## Inventory (use / skip)

From Project `java-libs-inventory`:

- **use:** `useful-things` `lambda-utilities`, `authz-utilities`
- **maybe:** `application-utilities`, `cache-service`, `simple-utilities` (managed here; pull only when needed)
- **skip:** CDSL, clustering, `spring-openid-client`, Forge-as-Maven-dep

## Out of scope

Authz product layer, Angular UI, Serverless Framework, Lombok.

## Consumer PRs (TOT-10)

- Ident: https://github.com/rsqn/totem-ident-service/pull/15
- Accounts: https://github.com/rsqn/totem-accounts/pull/6
