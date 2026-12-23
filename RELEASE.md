# Releasing the iOS SDK

Integrators install the SDK with Swift Package Manager, which takes versions from
git tags. A version is released as soon as its tag (for example `1.2.0`) is pushed
to GitHub.

There is no automated release workflow yet, so you create the tag and the GitHub
release yourself. The examples below use `1.2.0`: replace it with your version.

## Release a new version

### 1. Open the release PR

Run the `bump-version` Claude Code skill
([`.claude/commands/bump-version.md`](.claude/commands/bump-version.md)). It:

- sets the new version in [`VERSION`](VERSION) and
  [`Sources/MeshLink/Version.swift`](Sources/MeshLink/Version.swift). CI fails if
  the two differ.
- adds a `## 1.2.0` section to [`CHANGELOG.md`](CHANGELOG.md).
- opens the release PR.

### 2. Merge it

Someone from `oss-team` approves the PR. Then merge it to `main`.

### 3. Push the tag

Only `oss-team` members can push tags.

Get the merged `main`:

```bash
git checkout main
git pull
```

Check that both files show the new version:

```bash
cat VERSION
grep current Sources/MeshLink/Version.swift
```

Tag it and push the tag. Use the version exactly as it is in `VERSION`, with no
`v` in front:

```bash
git tag 1.2.0
git push origin 1.2.0
```

The new version is now available to integrators.

### 4. Create the GitHub release

1. On GitHub, open **Releases** and click **Draft a new release**.
2. Choose the tag `1.2.0` and use `1.2.0` as the title.
3. For the notes, paste the `## 1.2.0` section from `CHANGELOG.md` (without the
   heading).
4. Click **Publish release**.

## If something goes wrong

| What happened | What to do |
| --- | --- |
| A problem before you pushed the tag | Nothing was released. Fix it in a new PR and start again. |
| A problem after you pushed the tag | A tag can't be changed or deleted, and integrators may already use it. Fix the problem and release a new patch version, for example `1.2.1`. |
| The tag is pushed, but there is no GitHub release | Do step 4 again. |

## Repository settings

- Only `oss-team` can create tags (the **Restrict release tag creation** ruleset).
- No one can change or delete a tag (the **Protect release tags** ruleset).
- No secrets or package registry are involved: the git tag is the release.
