# Security policy

The plugin adds a script from giscus.app to pages with comments. We treat a setting that injects other HTML or scripts, or a request to giscus.app or GitHub before the reader asks for comments when `load` is `click`, as a vulnerability.

## Reporting a vulnerability

Please report it privately through [GitHub's private vulnerability reporting](https://github.com/ornadoc/ornadoc/security/advisories/new), which all Ornadoc projects share. Do not open a public issue.

Say that the report is about `plugin-comments`, and include the plugin version (in `plugin.yaml`), the Ornadoc version (`orna version`), the steps or a minimal document that shows the problem, and what you expected to happen. We will reply as soon as we can and credit you in the release notes unless you prefer otherwise.

## Supported versions

Only the latest release gets security fixes.
