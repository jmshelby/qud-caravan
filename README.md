# Qud Caravan

Fan-made guides and tools for [Caves of Qud](https://www.cavesofqud.com/).

**Site:** https://qud.scoringly.app/

| Tool | What it does |
|---|---|
| [Tinkerbench](https://qud.scoringly.app/tinkerbench/) | Teaches how fights work in twelve short steps, starting from what a die is for, then opens an advanced lab with the full combat math. |

This is an unofficial fan project. Caves of Qud, its name, art and text belong to Freehold Games, who have not endorsed it.

## Where the rules come from

The Tinkerbench follows QudZoo's [Parsing the UI](https://www.qudzoo.com/advice/novice/ui) and [Advanced Mechanics](https://www.qudzoo.com/advice/advanced) pages and the [official wiki](https://wiki.cavesofqud.com/). It has not been checked against the game's own files.

These parts are stand-ins or simplifications:

- The giant beetle's bite damage (1d4) is a guess, and the snapjaw is given an iron long sword.
- The slug and the fly in step 4 are made up for practice.
- QudZoo and the wiki disagree on whether a hit roll that ties the target's dodge is a hit. The default is the wiki's rule, a miss, and there is a switch for it.
- How long stuns and dazes last is simplified.
- Sunder Mind's damage comes from 2020 patch notes and may have changed.
- Guns, bows, fire and ice are not covered yet.

## Working on it

Everything in `site/` is published as it is. There is no build step, and each tool has its own folder.

```
python3 -m http.server -d site    # then open http://localhost:8000
node .github/scripts/check.mjs    # the check every PR runs
```

- **Publishing:** a push to `main` runs the check, then puts `site/` live.
- **Address:** `site/CNAME` holds the domain. The `qud` record for scoringly.app points to `jmshelby.github.io`.
- **PR previews:** a PR from a branch in this repo gets a preview at `/pr-preview/pr-N/`, linked in a comment.
- **PRs from forks:** these get a preview only when a maintainer runs the [Preview workflow](https://github.com/jmshelby/qud-caravan/actions/workflows/preview.yml) with the PR's number, because it puts someone else's page on this site's address. Look through the changes first, and run it again after new commits.

## License

All rights reserved. The code is public so people can send changes, and any other use needs permission from [Jacob M Shelby](https://jakeshelby.com). See [LICENSE](LICENSE), and [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.
