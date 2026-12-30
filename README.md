<p><a href="https://ornadoc.com"><img src="https://ornadoc.com/logo.svg" alt="Ornadoc" height="40"></a></p>

# comments

An [Ornadoc](https://ornadoc.com) plugin that adds reader comments to your pages with `::: comments`. They are stored in the GitHub Discussions of your repository by [giscus](https://giscus.app): no database, no ads, no tracking.

```markdown
# We launched

Three months of work, one big day.

::: comments
```

## Installation

You need the `orna` CLI, see [installing Ornadoc](https://github.com/ornadoc/ornadoc#install), plus `bash`. On Windows, run `orna` from Git Bash or WSL. Then:

```sh
orna plugin add https://github.com/ornadoc/plugin-comments   # or a local folder: orna plugin add ./plugin-comments
orna plugin list   # comments should be listed
```

`orna plugin add` copies the plugin into your plugins folder:

| System | Folder |
|--------|--------|
| Linux | `~/.config/orna/plugins/comments` |
| macOS | `~/Library/Application Support/orna/plugins/comments` |
| Windows | `%AppData%\orna\plugins\comments` |

Set `ORNA_PLUGINS=/path/to/folder` to use another folder, for example one in your project so CI uses the same plugins. Update with `orna plugin update comments`, remove with `orna plugin remove comments`.

## Setup

1. Use a public GitHub repository with [Discussions turned on](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/enabling-or-disabling-github-discussions-for-a-repository) and the [giscus app](https://github.com/apps/giscus) installed.
2. Enter the repository on [giscus.app](https://giscus.app) and pick a category. The page then shows the two ids you need.
3. Put them in the `.ornarc` at the top of your site:

```yaml
plugins:
  comments:
    repo: acme/blog
    repo-id: R_kgDOxxxxxx
    category: Announcements
    category-id: DIC_kwDOxxxxxxxxxx
```

| Setting | Meaning |
|---------|---------|
| `repo`, `repo-id` | The repository, and its id from giscus.app |
| `category`, `category-id` | The Discussions category, and its id from giscus.app |
| `load` | `click` (default): a "Show comments" button loads them. `auto`: they load with the page |
| `lang` | The language of the comment box, such as `de` (default `en`). It must be one giscus has |

## Good to know

- With `load: click`, nothing is sent to giscus.app or GitHub until the reader asks for the comments. With `auto`, every visit is, which your privacy policy may have to mention.
- Readers need a GitHub account to write a comment, not to read them.
- Each page has its own discussion, found by the page's address. If you move a page, rename its discussion on GitHub to the new path.
- Comments follow the page's light or dark theme, and its `::: theme-toggle` button.
- Use one `::: comments` per page. It works in websites, not in single documents, and is hidden in print.

## Documentation

- [comments plugin page](https://ornadoc.com/plugins/comments/)
- [All Ornadoc plugins](https://ornadoc.com/plugins/) and [how to write your own](https://ornadoc.com/dev/plugins/)

## Development

The self-test installs the plugin in a temporary folder and builds a small site. If it finds Chrome, or the one in `ORNA_CHROME`, it also clicks the button, without loading anything from the internet. It uses `orna` from your `PATH`, or the one in `ORNA`:

```sh
ORNA=/path/to/orna ./test.sh
```

## Security

Please report vulnerabilities privately through [GitHub's private vulnerability reporting](https://github.com/ornadoc/ornadoc/security/advisories/new), not in a public issue.

## License

MIT - see [LICENSE](LICENSE).
