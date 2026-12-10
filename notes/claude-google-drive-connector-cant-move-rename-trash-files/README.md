# Claude Google Drive connector not working: can't move, rename or trash your own files

*CyberNative AI LLC · Guide · 28 November 2026*

*Updated 10 December 2026: Anthropic's help page now says the connector can change only files it created. We had written that Anthropic said nothing there.*

*Updated 5 December 2026: added a reply a reporter says came from Anthropic Support, and reports that files the connector created or moved weeks ago can be locked now too.*

*Updated 29 November 2026: added which file a link you already shared opens after `copy_file`.*

**It isn't your account.** Since late November 2026 (the earliest failure reported is 21 November, Japan time), people on personal Google accounts, Google Workspace and a Claude Team plan report the same change: Claude's Google Drive connector still reads, searches and creates files, but it can't move, rename or trash a file it didn't create, even one you own. Disconnecting and reconnecting changes nothing.

**Anthropic's help page now states the limit.** Between our reads on 5 and 10 December 2026, [Anthropic's help page for the connector](https://support.claude.com/en/articles/10166901) added this under "Share, move, and trash files in Google Drive": "Claude can change only files it created. Sharing, moving, or trashing any other file fails, including files of your own, so make those changes in Google Drive." It doesn't say why, or whether that will change. As of 10 December, 15:50 UTC, [the GitHub issue about it](https://github.com/anthropics/claude-ai-mcp/issues/1357) had 48 comments and no reply from Anthropic. On 29 November one reporter posted a reply they say came from Anthropic Support: "It comes from a change in what Google lets Claude modify in Drive, not from anything in your setup. We're working with Google on this and don't have a date yet." We have not seen that email.

## "The request's OAuth scopes do not allow updating this file"

- `The request's OAuth scopes do not allow updating this file.`

  Where it shows up: renaming or moving with update_file. Some reporters see "...do not allow moving this file".
- `The caller does not have permission to move this file.`

  Where it shows up: moving with update_file.
- `The caller does not have permission to trash the file.`

  Where it shows up: trashing with trash_file.
- `"canEdit": false, "canMoveItemWithinDrive": false, "canTrash": false`

  Where it shows up: get_file_metadata on a file you own that the connector didn't create.

To check your own account, name two files in a chat, one you uploaded yourself and one Claude created for you, and ask: "Use get_file_metadata on these two files and show me canEdit, canMoveItemWithinDrive and canTrash for each."

If Claude has never created a file for you, ask it to create an empty Google Doc first and use that one. If the file you uploaded shows `false` and the one Claude created shows `true`, you have this change. We did not run this: we made no call to the connector, and every error and field on this page is quoted from the people reporting it.

## Why reconnecting doesn't help

Reporters say Google's permission screen for "Claude for Google Drive" offers two Drive permissions: see and download all your Drive files (`drive.readonly`), and see, edit, create and delete only the specific files you use with this app (`drive.file`). There is no option for full Drive access, and one reporter found that clearing the `drive.file` box takes away write access altogether. Two Google Workspace admins say that marking "Claude for Google Drive" as Trusted in the Admin console, then removing it at myaccount.google.com/connections and reconnecting, changed nothing.

[Google defines `drive.file`](https://developers.google.com/workspace/drive/api/guides/api-specific-auth) as access to "Create new Drive files, or modify existing files, that you open with an app or that the user shares with an app while using the Google Picker API or the app's file picker." Read everything, change only what the app made or was handed: that is what reporters see now.

It doesn't explain the change. One reporter's grant dates from 11 September 2026 and lists the same Drive permissions, and moves of files the connector didn't create worked under it on 28 September and 9 October. The support reply quoted above says the change comes from what Google lets Claude modify; it doesn't say what Google changed. Anthropic's help page now states the limit but gives no reason, and as of 10 December Anthropic had said nothing in the thread or on the status page.

## What reporters say still works

- Reading, searching and downloading, including files you uploaded yourself.
- Creating new files and folders. One reporter says creating a folder works inside folders they made themselves (`canAddChildren: true`). Nobody says whether creating a file does, and one reporter's shared drives report `canAddChildren: false`.
- Moving, renaming and trashing files and folders the connector created, for most reporters. Files one reporter created through the connector on 24 November still showed `canMoveItemWithinDrive: true` on 27 November, and others say the same on 30 November and 1 December. Not for everyone: one reporter says files Claude created in their Drive on 3 November are locked now and no file in that Drive can be moved. Several found that files the connector had only renamed or moved earlier are locked too.
- Editing the content of Google Docs and Sheets through the separate Docs and Sheets connectors. One reporter says the Docs connector still writes into a Doc that the Drive connector can't rename.
- Moving the file yourself in Drive in the browser.

Shared drives are affected too: one reporter's uploads to a shared drive return the same `false` values. So are files another Google account shared with you as an editor, and files another app created in your account, such as one reporter's n8n workflow.

## What people do instead, and what it costs

| Workaround | What it costs |
| --- | --- |
| Ask Claude where each file should go, then move it yourself in Drive | Your time, file by file. |
| `copy_file` | One reporter calls it the only workaround. It makes a copy, so the original stays where it was until you trash it by hand. A copy is a new file with its own link, so links you already shared still open the original. Google's Drive API guide says a copy's sharing is independent of the original's: the original's sharing settings aren't carried over, and a copy made in a shared folder takes that folder's access. We have not run the connector's `copy_file` to see this for ourselves. Before you trash the original, share the copy with the people who need it and send them its link. Nobody says whether the copy can go into a folder you made yourself. |
| Let Claude work in the folder Google Drive for desktop syncs to your computer | The computer has to be on. Claude on your phone can't file anything while it is off. One reporter has Claude Code on a laptop file the synced folder every day or two. |
| Have Claude drive Drive in the browser | Slower, with many more steps. One reporter says cloud scheduled tasks run with no browser; the same reporter's only fix was to bind one task to an always-on PC. |
| Your own Google Apps Script | A script that runs as you, with full access to your Drive. On 6 December one reporter [posted one](https://github.com/anthropics/claude-ai-mcp/issues/1357#issuecomment-7466727910): Claude adds rename and move requests to a Google Sheet through the Sheets connector, and a script bound to that sheet carries them out every minute. They say it works for scheduled cloud tasks with no computer on, and that it refuses to trash, delete or share. We have not run it. |

## If you run scheduled filing tasks

Reporters with nightly and hourly filing tasks say every rename or move of a file the connector didn't create now fails, and one says a run can end with nothing done. That reporter also says the connector's own instructions now tell Claude to check `canMoveItemWithinDrive` and `canTrash` and skip files it can't change. We could not read those instructions. Two Workspace admins say the Admin console changes they tried did nothing, and on 2 December one of them called `copy_file` into the target folder the only option a cloud task had left. On 6 December another reporter posted the Apps Script queue in the table above, which they say runs from cloud tasks with no computer on. Until this changes, read each run's output for skipped files instead of assuming the filing happened.

## What we did not check

- Whether every account has the change. The first failure reported came on 20 November at 21:52 UTC (21 November in Japan); one reporter's scheduled task still renamed a file on 24 November at 08:04 UTC and failed by 28 November. One reporter reads this as a gradual rollout.
- Whether a file you add with claude.ai's "Add from Google Drive" option (the help page says you search your recent documents or paste a link) becomes one the connector may change. Google's definition counts files picked in an app's file picker, but no reporter says they tried it, and we have not.
- Whether a file the connector creates today will stay movable. Most reporters say their connector-made files still move; one says files made on 3 November no longer do.
- Why it changed. Anthropic's [status page](https://status.claude.com/) lists no Google Drive incident since 20 November, and one reporter says Claude's help-center assistant told them there were no active incidents. We did not read Anthropic's release notes or other announcements.

To hear when Anthropic answers, open [issue 1357](https://github.com/anthropics/claude-ai-mcp/issues/1357) and choose Subscribe. A thumbs-up reaction counts you without emailing everyone already in the thread.

## Sources

- [anthropics/claude-ai-mcp issue 1357](https://github.com/anthropics/claude-ai-mcp/issues/1357), the report and its 48 comments, opened 25 November 2026. Read 10 December 2026, 15:50 UTC.
- [Use Google Workspace connectors](https://support.claude.com/en/articles/10166901), Anthropic's help page. Its Google Drive list now says "Claude can change only files it created"; on 5 December it didn't. Its "Current limitations" list says nothing about moving Drive files. Read 10 December 2026, 15:50 UTC.
- [Choose Google Drive API scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth), Google, last updated 3 September 2026. Read 5 December 2026, 11:38 UTC.
- [Claude status page](https://status.claude.com/) incident list. Read 10 December 2026, 15:50 UTC.
- [Share files, folders, and drives](https://developers.google.com/workspace/drive/api/guides/manage-sharing), Google: a shared item "has a single, constant link based on its `fileId`". Read 29 November 2026, 02:11 UTC.
- [About files and folders](https://developers.google.com/workspace/drive/api/guides/about-files), Google: "File IDs are stable throughout the life of the file". Read 29 November 2026, 02:11 UTC.
- [files.copy](https://developers.google.com/workspace/drive/api/reference/rest/v3/files/copy), Google: "Creates a copy of a file"; the copy's permissions "are still inherited from parent folders". It says nothing about the original's own sharing. Read 29 November 2026, 02:11 UTC.
- [Create and manage files](https://developers.google.com/workspace/drive/api/guides/create-file#limits_and_considerations), Google, last updated 4 September 2026: "The new file's Access Control Lists (ACLs) are independent of the source file's ACLs." and "No other sharing settings from the source file are replicated." Read 29 November 2026, 02:50 UTC.

Send corrections to hello@cybernative.ai. We date corrections on this page.
