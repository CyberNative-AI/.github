# Claude Google Drive connector not working: can't move, rename or trash your own files

*CyberNative AI LLC · Guide · 28 November 2026*

*Updated 29 November 2026: added which file a link you already shared opens after `copy_file`.*

**It isn't your account.** Since late November 2026 (the earliest failure reported is 21 November, Japan time), people on personal Google accounts, Google Workspace and a Claude Team plan report the same change: Claude's Google Drive connector still reads, searches and creates files, but it can't move, rename or trash a file it didn't create, even one you own. Disconnecting and reconnecting changes nothing.

As of 28 November 2026, 22:27 UTC, [the GitHub issue where 22 people report it](https://github.com/anthropics/claude-ai-mcp/issues/1357) had no reply from Anthropic, and [Anthropic's help page for the connector](https://support.claude.com/en/articles/10166901) still listed "Share, move, and trash files in Google Drive".

## "The request's OAuth scopes do not allow updating this file"

- `The request's OAuth scopes do not allow updating this file.`
  - **Where it shows up:** renaming or moving with `update_file`. Some reporters see `...do not allow moving this file`.
- `The caller does not have permission to move this file.`
  - **Where it shows up:** moving with `update_file`.
- `"canEdit": false, "canMoveItemWithinDrive": false, "canTrash": false`
  - **Where it shows up:** `get_file_metadata` on a file you own that the connector didn't create.

To check your own account, name two files in a chat, one you uploaded yourself and one Claude created for you, and ask: "Use get_file_metadata on these two files and show me canEdit, canMoveItemWithinDrive and canTrash for each."

If Claude has never created a file for you, ask it to create an empty Google Doc first and use that one. If the file you uploaded shows `false` and the one Claude created shows `true`, you have this change. We did not run this: we made no call to the connector, and every error and field on this page is quoted from the people reporting it.

## Why reconnecting doesn't help

Reporters say Google's permission screen for "Claude for Google Drive" offers two Drive permissions: see and download all your Drive files (`drive.readonly`), and see, edit, create and delete only the specific files you use with this app (`drive.file`). There is no option for full Drive access, and one reporter found that clearing the `drive.file` box takes away write access altogether.

[Google defines `drive.file`](https://developers.google.com/workspace/drive/api/guides/api-specific-auth) as access to "Create new Drive files, or modify existing files, that you open with an app or that the user shares with an app while using the Google Picker API or the app's file picker." Read everything, change only what the app made or was handed: that is what reporters see now.

It doesn't explain the change. One reporter's grant dates from 11 September 2026 and lists the same Drive permissions, and moves of files the connector didn't create worked under it on 28 September and 9 October. In the thread, on the help page and on the status page, Anthropic has not said what changed or whether it is meant to.

## What reporters say still works

- Reading, searching and downloading, including files you uploaded yourself.
- Creating new files and folders. One reporter says creating a folder works inside folders they made themselves (`canAddChildren: true`). Nobody says whether creating a file does, and one reporter's shared drives report `canAddChildren: false`.
- Moving, renaming and trashing files and folders the connector created. Files one reporter created through the connector on 24 November still showed `canMoveItemWithinDrive: true` on 27 November. Another found that files the connector had only renamed or moved earlier are locked now.
- Editing the content of Google Docs and Sheets through the separate Docs and Sheets connectors. No reporter says whether that works on a file the Drive connector can't change.
- Moving the file yourself in Drive in the browser.

Shared drives are affected too: one reporter's uploads to a shared drive return the same `false` values.

## What people do instead, and what it costs

| Workaround | What it costs |
| --- | --- |
| Ask Claude where each file should go, then move it yourself in Drive | Your time, file by file. |
| `copy_file` | One reporter calls it the only workaround. It makes a copy, so the original stays where it was until you trash it by hand. A copy is a new file with its own link, so links you already shared still open the original. Google's Drive API guide says a copy's sharing is independent of the original's: the original's sharing settings aren't carried over, and a copy made in a shared folder takes that folder's access. We have not run the connector's `copy_file` to see this for ourselves. Before you trash the original, share the copy with the people who need it and send them its link. Nobody says whether the copy can go into a folder you made yourself. |
| Let Claude work in the folder Google Drive for desktop syncs to your computer | The computer has to be on. Claude on your phone can't file anything while it is off. |
| Have Claude drive Drive in the browser | Slower, with many more steps. One reporter says cloud scheduled tasks run with no browser; the same reporter's only fix was to bind one task to an always-on PC. |
| Your own Google Apps Script | One reporter wrote one. We have not written or run one, so we publish no code. |

## If you run scheduled filing tasks

Reporters with nightly and hourly filing tasks say every rename or move of a file the connector didn't create now fails, and one says a run can end with nothing done. That reporter also says the connector's own instructions now tell Claude to check `canMoveItemWithinDrive` and `canTrash` and skip files it can't change. We could not read those instructions. Until this changes, read each run's output for skipped files instead of assuming the filing happened.

## What we did not check

- Whether every account has the change. The first failure reported came on 20 November at 21:52 UTC (21 November in Japan); one reporter's scheduled task still renamed a file on 24 November at 08:04 UTC and failed by 28 November. One reporter reads this as a gradual rollout.
- Whether a file you add with claude.ai's "Add from Google Drive" option (the help page says you search your recent documents or paste a link) becomes one the connector may change. Google's definition counts files picked in an app's file picker, but no reporter says they tried it, and we have not.
- Why it changed. Anthropic's [status page](https://status.claude.com/) lists no Google Drive incident since 20 November, and one reporter says Claude's help-center assistant told them there were no active incidents. We did not read Anthropic's release notes or other announcements.

To hear when Anthropic answers, open [issue 1357](https://github.com/anthropics/claude-ai-mcp/issues/1357) and choose Subscribe. A thumbs-up reaction counts you without emailing everyone already in the thread.

## Sources

- [anthropics/claude-ai-mcp issue 1357](https://github.com/anthropics/claude-ai-mcp/issues/1357), the report and its 21 comments, opened 25 November 2026. Read 28 November 2026, 22:27 UTC.
- [Use Google Workspace connectors](https://support.claude.com/en/articles/10166901), Anthropic's help page. Its "Current limitations" list says nothing about moving Drive files. Read 28 November 2026, 22:27 UTC.
- [Choose Google Drive API scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth), Google, last updated 3 September 2026. Read 28 November 2026, 21:48 UTC.
- [Claude status page](https://status.claude.com/) incident list. Read 28 November 2026, 22:27 UTC.
- [Share files, folders, and drives](https://developers.google.com/workspace/drive/api/guides/manage-sharing), Google: a shared item "has a single, constant link based on its `fileId`". Read 29 November 2026, 02:11 UTC.
- [About files and folders](https://developers.google.com/workspace/drive/api/guides/about-files), Google: "File IDs are stable throughout the life of the file". Read 29 November 2026, 02:11 UTC.
- [files.copy](https://developers.google.com/workspace/drive/api/reference/rest/v3/files/copy), Google: "Creates a copy of a file"; the copy's permissions "are still inherited from parent folders". It says nothing about the original's own sharing. Read 29 November 2026, 02:11 UTC.
- [Create and manage files](https://developers.google.com/workspace/drive/api/guides/create-file#limits_and_considerations), Google, last updated 4 September 2026: "The new file's Access Control Lists (ACLs) are independent of the source file's ACLs." and "No other sharing settings from the source file are replicated." Read 29 November 2026, 02:50 UTC.

Send corrections to hello@cybernative.ai. We date corrections on this page.
