#!/usr/bin/env bash
set -euo pipefail

TOMCAT_VERSION="9.0.125"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
WAR_FILE="${WORKSPACE_DIR}/CakeShop/target/CakeShop.war"
TOMCAT_DIR="/tmp/apache-tomcat-${TOMCAT_VERSION}"
ARCHIVE="/tmp/apache-tomcat-${TOMCAT_VERSION}.tar.gz"

if [[ ! -f "${WAR_FILE}" ]]; then
    echo "WAR file not found: ${WAR_FILE}" >&2
    echo "Build it only when the project is ready: mvn -f CakeShop/pom.xml package" >&2
    exit 1
fi

if [[ ! -x "${TOMCAT_DIR}/bin/catalina.sh" ]]; then
    curl --fail --location --silent --show-error \
        "https://dlcdn.apache.org/tomcat/tomcat-9/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" \
        --output "${ARCHIVE}"
    tar -xzf "${ARCHIVE}" -C /tmp
    rm -f "${ARCHIVE}"
fi

rm -rf "${TOMCAT_DIR}/webapps"
mkdir -p "${TOMCAT_DIR}/webapps"
cp "${WAR_FILE}" "${TOMCAT_DIR}/webapps/ROOT.war"

export CATALINA_HOME="${TOMCAT_DIR}"
export CATALINA_BASE="${TOMCAT_DIR}"
exec "${TOMCAT_DIR}/bin/catalina.sh" run
