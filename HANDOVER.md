# Handover

This file carries context from one working session to the next: how the work is done, what has been learnt and on what evidence, what is still open, and the history of the test logs. CLAUDE.md holds the settled design and the rules; this file holds the rest. Read both at the start of a session. Keep this file current: update it in the same commit as any change it describes, and before a session ends.

The repository is public, so this file follows hard constraints 3 and 6 of CLAUDE.md: no real server names, database names other than `_sqldtaTesting`, usernames, email addresses, file-share paths or proxy details, and nothing about a site's tables. Test logs contain the server's name; never copy from a log into this file.

## 1. State

- sqldta 1.0.0, the first public release, was published on 22 Oct 2026 as the release v1.0.0, whose tag is on e9e6046, the first commit of this repository. The code of `src/` is that of archive 37e355f, whose test log showed 212 passed and 0 failed (Stata 19 SE, ODBC Driver 18), with only comments, version lines, the help file's text and the package description changed since (section 5).
- The tests read only the fixtures that `tests/create_fixtures.sql` creates in `_sqldtaTesting` (CLAUDE.md, hard constraint 6). Their log at e9e6046, from a fresh clone of this repository on 22 Oct 2026 (Stata 19 SE, ODBC Driver 18), shows 220 passed and 0 failed, as did the log at ab7e6c9 on the archive's branch (section 5).
- Earlier logs, in the archive, covered Stata 18 SE, and ODBC Driver 13 and SQL Server Native Client 11.0 as the template (section 8).
- Not tried: Stata 16 and 17, which the maintainer does not have; ODBC Driver 17. Not reported: a first installation from GitHub with `net install` (section 5, step 13). The dialog is tried by hand only.
- sqldta 1.1.0 renames the PropertyTypes Format and DataLabel to VariableFormat and DatasetLabel, and reads the old names as well; fixtures version 2. Its log at cc123bb, whose code is that of 27884a5, showed 220 passed and 0 failed, through ODBC Driver 13 as the template; the shorter note of a fallback driver, written after it, is untested. Merged in pull request #2; the tag v1.1.0 is on 63e7f14 (section 9).
- sqldta 1.2.0: backward support for a predecessor's label table, `SQLDTA_LABELFALLBACK`, and `examples/data_properties_view.sql`; fixtures version 3. Its log at 7992273 showed 224 passed and 0 failed, through ODBC Driver 13 as the template, after the log at 600d792 had shown two faults of the tests. Merged in pull request #3; the tag v1.2.0 is on 7ea85f0 (section 10).
- sqldta 1.3.0: DatasetDescription rows, `r(description)` and the dialog's description; fixtures version 4. Its log at 517b842 showed 225 passed and 0 failed, through ODBC Driver 13 as the template. Merged in pull request #4; the tag v1.3.0 is on 32a11bf (section 11).
- sqldta 1.3.1: the third pass over the dialog's layout, approved by the maintainer on 29 Oct 2026. Its log at 7be9f62 showed 225 passed and 0 failed, through ODBC Driver 13 as the template. Merged in pull request #5; the tag v1.3.1 is on 3ad3b3e (section 12).
- sqldta 1.3.2, released with 1.4.0: the dialog closed, or another choice made in it, while a table is described. Covered by the log of 1.4.0, and tried by hand in part (section 13).
- sqldta 1.4.0: an order for linked tables, and which table's label rows apply in a split table; fixtures version 5. Its log at 0c2387c showed 228 passed and 0 failed, through ODBC Driver 13 as the template. Merged with 1.3.2 in pull request #6; the tag v1.4.0 is on c20e901 (section 14).
- sqldta 1.4.1, on the branch `claude/amazing-darwin-ewra6v`: notes, variable labels and value labels set in one pass, and the lists of columns made in Mata, for the wait before a load started from the dialog; and `sqlrand()` on split tables with long rows; fixtures version 8. Its log at e591cfa showed 235 passed and 0 failed, through ODBC Driver 13 as the template, after the logs at 76a8f6f, ef9d92f and 8ffa432 had shown two faults of the tests and three faults older than 1.4.1: a note too long for a characteristic, which was lost, and texts that `label variable` and `st_vlmodify()` do not keep. In pull request #7, opened on 24 Dec 2026 (section 15).

## 2. The archive

Development up to the first release, from 17 to 21 Oct 2026, is in the private repository `w4rhol/sqldta-dev`, which the maintainer archived on 22 Oct 2026, after the release, so that it is read-only; the maintainer can unarchive it. Archived, it can still be read: a session attached it with read access and cloned it on 22 Oct 2026. CLAUDE.md, under The archive, says how to cite it and how a session can read it. Pull request numbers start again at #1 in this repository, so the archive's are written "archive pull request #12".

What it holds:

- `main`, 118 commits, ending at 06c4b92, the merge of its pull request #12; every commit cited as evidence in CLAUDE.md and here is in it.
- Pull requests #1 to #12 and their descriptions.
- Its HANDOVER.md: the discoveries and their evidence (section 3 there), the plans and decisions with their dates, among them the benchmark against the predecessor and the profile of sqldta's load (4.9, 4.12, 4.15), the two passes over the dialog (4.4, 4.13), the layout of the label table (4.14) and the settings file (4.16), the open questions (5), and every test log from 17 to 21 Oct 2026 (7).
- What this repository leaves out: the predecessor's code (`legacy/`), the benchmark against it, and files specific to the site where sqldta was first written.
- The branch `claude/optimistic-edison-kgstwr`, which holds the work of section 5 and ends at 2f7d4be, whose tree, 531b338, is that of this repository's first commit, e9e6046.

Its history also holds details of that site and two commits authored under the maintainer's personal address, which is why it stays private.

The state when it ended: the last full log, 212 passed and 0 failed, at archive 37e355f (Stata 19 SE, ODBC Driver 18); archive 133834e on Stata 18 SE, 211 passed and 0 failed; archive 2880551 through ODBC Driver 13 and through SQL Server Native Client 11.0, 211 passed and 0 failed each; the README's examples, 10 passed and 0 failed, at archive 7bb8ce9.

**Record of the end of the archive.** Archive pull request #12 was merged by the maintainer on 21 Oct 2026 at 22:15 AEDT with a merge commit, 06c4b92, whose parents are 3abd168 and 386f8f1, so all 12 of its commits, 37e355f among them, are in the archive's `main`; its head branch was deleted. The archive's branch `claude/laughing-lamport-bh1yt3` held one commit not in `main`, 6446af4, pushed eight minutes after archive pull request #11 was merged and so never part of it; pull request #12 overtook what it recorded, except the question of columns whose names are not valid Stata names, which is carried to section 6. The branch was deleted before the copy (section 5, step 6).

## 3. How the work is done

### Roles

The maintainer runs Stata and SQL Server Management Studio (SSMS). Claude writes the code and the documentation in a cloud session that has neither Stata nor access to the maintainer's server. The only evidence of how the code behaves is a test log that the maintainer runs and uploads. Code without a passing log is untested, and summaries say so.
### The loop

1. Claude commits and pushes to the session branch, says exactly what changed, and says what to run.
2. The maintainer brings the clone up to date with RStudio's Git pane on a machine that has git: choose the session branch in the branch list, then click Pull. If the Git pane is missing, see below.
3. If `tests/create_fixtures.sql` changed, the maintainer opens it in SSMS and executes it. It works only in `_sqldtaTesting`, drops every object it creates first, and ends by listing the rows of each fixture table: 1,192 in the fixture label table and in `ref.DataProperties`, 1,000 in `sqldta_test_known`, 20,000 in `sqldta_test_adm`, 500 in each of `sqldta_test_longa`, `sqldta_test_longb` and `sqldta_test_longc`, in `sqldta_test` and in `sqldta_alt`, 10,116 in `sqldta_test_notelabels`, 13,828 in `sqldta_test_morelabels` and 123 in `sqldta_test_oldlabels` (fixtures version 8).
4. On the machine with Stata, which has no git, from the root of the clone, in a new Stata window: `do tests/test_sqldta.do`. The installed release is not touched (CLAUDE.md, Working method; docs/development.md). For interactive work, `do dev` switches a session to the clone's `src/`, and `do dev release` switches it back.
5. The maintainer uploads `tests/test_sqldta.log`. Claude checks that its `branch:` and `commit:` lines, near the top, match the pushed head, then reads the result, fixes what failed, says exactly what changed, and waits for the next log.

Reading a log:

- Logs are in Windows-1252, not UTF-8, so file-reading tools may refuse them or show replacement characters; `grep -a` reads them.
- `grep -a -n -E "^FAIL|SQLDTA TESTS|^Failed|^branch:|^commit:" <log>` gives the summary. The output of a failing test is just above its FAIL line.
- Before test 1, the log names the files of the package found in the clone's `src/` and the version of the fixtures; if either check fails, the run stops there with a message. When the version cannot be read, the driver's message is shown above it (since the change after the log at 5e732d3, section 9).
- The type report starts at the lines that begin `TYPE REPORT`.
- A log can hold bytes that Windows-1252 does not define, at which `iconv` stops; Python's `cp1252` with `errors="replace"` reads the whole file.

If RStudio shows no Git pane for a clone that is open as a project, `git status` in RStudio's Terminal gives the reason. Since version 2.55 (June 2026), [Git for Windows](https://groups.google.com/g/git-packagers/c/5dxsvB6qsrc) refuses a repository on a network path, a mapped drive included, with `detected dubious ownership`, until git's setting `safe.directory` lists it. RStudio then shows no Git pane, and offers to create a repository when Git is chosen in the project's options; the answer to that is No. The message gives the command that lists the repository, and the pane comes back when the project is opened again (the maintainer, 23 Dec 2026). A path that ends in `/*` lists every repository under a folder: tried with git 2.55 on Linux, where 2.43 did not accept it, and not on Windows. The setting is kept on each machine.

### Branches, pull requests and releases

- Each session works on its own branch from `main` and opens a pull request into `main`, which is merged with a merge commit, only after a passing log on its head. With a merge commit the branch's commits stay in `main`'s history, so the commits cited as evidence can be found in any clone.
- Work after a merge belongs in a new session, which starts a new branch.
- Releases are tags on `main` (v1.0.0 and so on). The `*! version` lines and the Distribution-Date of `sqldta.pkg` are brought up to date in the release commit, so that `adoupdate` sees the change; other pull requests leave the Distribution-Date alone.
- Pull request descriptions give test results as counts and the commit, never names from a log.

### Commit identities

Sessions commit as `Claude <noreply@anthropic.com>`; the maintainer commits as `Warren Holroyd <4807208+w4rhol@users.noreply.github.com>` (CLAUDE.md, hard constraint 5). Two commits in the archive, made from RStudio's Git pane on 20 Oct 2026, carried the maintainer's personal address, because RStudio's Git pane runs git, which takes the author from its configuration (the clone's `.git/config`, then the user's `.gitconfig`, then the system's), and the machine's configuration held that address; GitHub's web pages used the noreply address, because the account keeps its address private there. The remedy, given to the maintainer on 21 Oct 2026, is the noreply address in each clone (`git config user.email ...`) and on the machine (`git config --global user.email ...`), checked with `git var GIT_AUTHOR_IDENT`, and GitHub's settings "Keep my email addresses private" and "Block command line pushes that expose my email" (section 5, step 1).

On 21 Oct 2026 the maintainer asked whether session commits could be made under the maintainer's noreply address. They can: a start-up hook in `.claude/settings.json` would set git's identity in each session's clone and turn off signing, since GitHub marks a commit "Unverified" when it is signed by a key that is not on the account of its committer's address. The maintainer chose to keep the Claude identity for sessions, so that the history shows which commits a session made, and those commits stay signed (CLAUDE.md, hard constraint 5). The maintainer set the noreply address in the machine's git configuration the same day, and confirmed it in each clone, with GitHub's two settings, before the copy (section 5, step 1).

### Rules for writing

- Australian English, in plain factual prose, with no em dashes and no rhetorical flourishes. This applies to documentation, comments, commit messages and pull request descriptions.
- Commit messages are one line in the present tense.
- Placeholders: MYSERVER, MyDatabase, MyTable, user.one, C:/path/to/sqldta and proxy.example.org.
- Give the maintainer instructions in terms of RStudio's Git pane and GitHub's web pages wherever they can do the job, and exact commands for RStudio's Terminal where a git command is needed; the maintainer prefers not to use the git command line.
- The help file changes in the same commit as any change to options or behaviour, and CLAUDE.md in the same commit as any change to a design decision.
- Before writing a large new part, present the plan and the tests and wait for the maintainer's approval.

### The cloud environment

- There is no Stata, and none will be added.
- `curl` through the session's proxy reaches www.stata.com, so Stata's manuals and its help files (`https://www.stata.com/help.cgi?<topic>`) are fetched with it into the scratchpad; the WebFetch tool does not resolve that host. The maintainer can also paste the output of `help` or `viewsource` from Stata.
- GitHub is reached through the GitHub tools of the session, not through `gh`.

## 4. Discoveries

Each item gives its evidence. "Log" means a test log run by the maintainer; a commit cited with the word archive is in the archive.

### 4.1 Stata

1. `syntax [if]` checks the variables of the expression against the data in memory, which for sqldta are columns on the server, so it stops with "variable not found" (log of archive 2636cee: "num not found"). sqldta splits the `if` expression from the options with a Mata function before `syntax` runs.
2. Mata functions defined in an ado-file are private to it. `mata which` does not see them (log of archive a97cbc8); the ado-file's own programs can call them; `clear mata` does not remove them (log of archive dfbc490). sqldta checks for them by calling a no-op function, `_sqldta_present()`.
3. The `notes` command turns a standalone `TS` into a time stamp and fails on a note that contains a lone backquote (first log, 17 Oct 2026). sqldta writes the characteristics `[note0]`, `[note1]` and so on directly, through Mata `st_global()`.
4. A local macro loses its leading spaces when it is defined. `local from ... AS m`joins'` produced `AS mLEFT JOIN` (log of archive 2636cee).
5. `local ++x` fails when `x` is not defined (first log).
6. `local x "a" "b"` strips the outer quotes; a list of quoted strings needs compound quotes.
7. Locals defined inside a `frame name { }` block are still defined after it; sqldta relies on this throughout.
8. Limits, from Stata's help: data labels and variable labels 80 characters; a value label 32,000 bytes, of a longer text `label define` keeping the first 32,000 without an error (test 233 in the log of e591cfa); one note 67,784 bytes, although `c(charlen)` is one less (item 15); 9,999 notes on `_dta` or on one variable; 100 frames; 135,600 bytes in a program; 264,392 characters in a macro in Stata/BE and 15,480,200 in Stata/MP.
9. In `frame name: command`, macros in the command, extended macro functions included, are expanded in the current frame before the prefix switches to `name` (log of archive fc0440b). `frame name: local t : type v` works, because there the extended macro function is part of the `local` command that runs in `name`. In a `frame name { }` block, each line is expanded inside the frame.
10. Dialogs, from the dialog programming manual, the source of `dynamic_list_control.class` (version 1.0.2, in Stata 19's `ado/base/d`) and StataCorp's posts on Statalist (Linhart, 25 Mar 2003; Hassell, 14 Nov 2006; Crow, 15 Mar 2007):
    - COMBOBOX and LISTBOX have no documented member that replaces their items. A dialog's LIST is a class array that belongs to the dialog object, `.dlgname_dlg.listname`; before the controls exist, in PREINIT, a helper can fill it with `.Arrdropall` and `.Arrpush "item"`, and the controls are then created from it.
    - After the controls exist, `dynamic_list_control` keeps the control and its LIST in step through the undocumented control members `clearlist` and `additem`.
    - `.setList` splits `newlist()` with `foreach ... of local`, so an item with spaces must be in double quotes, and passes each item through macro expansion. It ends with `.setvalue` of the items of `value()`, which is empty when `value()` is not given; `setvalue ""` on a LISTBOX stops with error 111 (trace at archive c244cb4), so `setList` always fails on a LISTBOX after it has added the items.
    - From an ado-file, `.dlgname_dlg.tab.control.member` calls a control's member, for example `setlabel` with the text in compound quotes; the current value of a control is `.dlgname_dlg.tab.control.value`, which must not be changed directly.
    - `stata hidden` runs a command at once during initialisation only with `SYNCHRONOUS_ONLY`; `stata hidden queue` runs it when Stata is idle. In a SCRIPT, `control.withvalue other.member "@"` calls a member of another control with the first control's value in place of `@`.
    - A LISTBOX's default selection is its `default()` item, or the first item; within a session a dialog remembers the item chosen in a list box, unless `nomemory` is given, so a list box with items always has one selected. In a PROGRAM, `control.iseq("text")` and `control.isdefault()` test a control's value; Stata 16's manual lists both. A LISTBOX's `ondblclick()` selects the item before its action runs.
    - A text in the .dlg file that begins with literal, char, global or class, or with c(, r(, e( or s(, is read as the source of a value, in `tooltip()` too (CLAUDE.md, Dialog).
    - A dialog's LISTs are gone once it is closed: ``display "[`.sqldta_dlg.ls_column.objtype']"`` showed `[array]` with the dialog open and `[]` after it was closed, and changing a LIST after that stops with "not an array", r(4020) (the maintainer's checks, 23 Dec 2026). OK and Cancel close a dialog, and Submit does not. A command that the dialog runs waits until a command queued before it has ended.
    - A quoted class reference that causes an error, such as `` `.sqldta_dlg.ls_column.objtype' `` with no dialog, substitutes nothing and shows no message; `.arrnels` of an object that is not an array is such an error (class programming manual, Stata 16).
11. Value-label codes (logs of archive 717d9c3 and 0898c5a): `label define` accepts -2,147,483,647 and 2,147,483,620, the ends of the range of a long, and refuses 2,147,483,647 with r(198) and 99,999,999,999. Mata's `st_vlmodify()` took 2,147,483,647 without an error, but the label was not found under that code afterwards. sqldta sets with `st_vlmodify()` only codes from `c(minlong)` to `c(maxlong)` and leaves others to `label define`.
12. `dir "folder/s"` lists the entry of the folder `s` itself, and not the files in it; `dir "folder/s/*"` lists them.
13. `net install` with an `F` line puts the file in the letter subfolder of its first letter, and a name that begins with an underscore goes to `_`; `findfile` searches the letter subfolders of each folder on the ado-path; `ado update` leaves a renamed copy of an installed file alone and puts the original back; `ado uninstall` removes the package's files, says nothing about one that is missing, and leaves a renamed copy (local runs at archive 37e355f).
14. Release history, checked on 21 Oct 2026 from the help files whatsnew16, whatsnew16to17, whatsnew17to18 and whatsnew18to19 at www.stata.com: nothing that `src/` uses (237 function names, 210 command words, the frame commands, `odbc load` and its options, and the dialog's controls and options) is listed as new in Stata 17, 18 or 19 or in any update to Stata 16; the newest are the frame commands and `st_framecurrent()`, of Stata 16.0. Stata 17 lists no change to frames; Stata 18 added alias variables and sets of frames saved in one file, and Stata 19 `frames modify`; sqldta uses none. Updates to Stata 16 fixed faults that touch sqldta: on 02 Jul 2019, `odbc load` failing with r(682) when the ODBC driver was set to Unicode; on 30 Sep 2019, temporary frames staying in memory, and variables lost when an ado-file ended in another frame; on 01 Sep 2020, variables lost when a current frame with a temporary name was dropped as a program ended; on 17 Sep 2020, `odbc load` storing NaN. Hence the floor of an updated Stata 16 (CLAUDE.md, hard constraint 2). Release notes do not list every change in behaviour, and no test has run on Stata 16 or 17.
15. Mata's `st_global()`, given a text longer than a characteristic holds, stores nothing, shows "characteristic contents too long" and does not stop (log of 76a8f6f), although its manual entry says that it truncates the text. sqldta cuts such a text itself, to `c(charlen)` bytes. That is 67,783 in the maintainer's Stata 19, against 67,784 in the manual's table of limits; of a text one byte longer nothing was kept (test 230 in the log of 8ffa432).
16. `profiler clear` stops with r(4012), "__profile: name not found", while nothing has been profiled in the session (log of 76a8f6f). `profiler on`, `profiler off` and `profiler report` do not need it first.
17. `label values` widens a variable's display format to the longest label, unless `nofix` is given (its manual entry); the manual says nothing of the kind about Mata's `st_varvaluelabel()`, so sqldta uses the command. Mata's `tokens()` splits at blanks alone, not at tabs, so a list that a do-file continues on a second line, indented with tabs, has its tabs made blanks first.
18. A loop in Stata's own language over the columns of a table, which adds a word to a macro, or looks for one in it, for each column, is slow for a wide table: describing the table of 1,001 columns took 2.15 s, of which the data query took 0.11 (log of 76a8f6f). sqldta has no such loop over all the columns since 1.4.1 (section 15), and the same table took 1.22 s in the log of ef9d92f and 0.72 s in that of 8ffa432.
19. The command `label variable` cuts its text at 80 characters, ends it at a binary zero, and keeps blanks at both ends, tabs, line breaks, `$`, `//`, `/*` and a backquote inside the text. A text in which compound double quotes do not pair goes wrong: one that held `"'` was refused, and one that ended in a backquote got `"'` added to it (test 231 in the log of ef9d92f). Since 1.4.1 sqldta sets variable labels with `st_varlabel()`, which kept all 27 of test 231 as they are stored (log of 8ffa432), and value labels with `st_vlmodify()` (item 21). A data label with such a text still goes through `label data`, because the manual lists no Mata function that sets one; it is known, rare and not fixed.
20. `ustrregexm()` compiles its pattern each time it is called, and classes such as `\p{L}` make that slow. Timed outside Stata with ICU, the Unicode library that Stata's manual names (its entry on locales), the pattern of a variable name took 0.33 to 0.63 ms in versions 52 to 63 and about 0.1 ms in versions 67 to 74, and the same pattern with ASCII ranges under 0.01 ms in each. In the log of ef9d92f, reading the columns took 0.5 ms a column on the tables of 103, 1,001 and 2,001 columns alike. Which version Stata has is not known. `_sqldta_isvarname` uses the pattern only for a name with characters outside ASCII; in the log of 8ffa432, reading the columns of the same three tables took 0.05 to 0.06 ms a column.
21. Mata's `st_vlmodify()` does not keep a text that is a single blank, and reports nothing. Of the 26 texts that test 233 gives it, the blank was the only one not there afterwards, by `st_vlmap()`, by `st_vlload()` and by the count of `label list` (log of e591cfa); it is also the one that failed test 231 in the log of 8ffa432, which gave it the same 26 texts and a plain one. The command `label define` keeps the blank, and failed on three others, in which compound double quotes do not pair, two of them texts that end in a backquote. sqldta uses `st_vlmodify()`, reads each value label back with `st_vlmap()`, and leaves a row whose text is not there as it was given to `label define`; all 26 were then as they are stored. By their source, releases 1.0.0 to 1.4.0 gave such a text to `st_vlmodify()` without reading it back, so they lost a value label of one blank without a message.

### 4.2 odbc load and the drivers

Found by the type report of 18 Oct 2026 (archive 945af0d and f5e50c4), through the connection template with ODBC Driver 18 and through a DSN on the legacy "SQL Server" driver alike unless stated. This is what `odbc load` does on its own; sqldta sends most of these types as expressions (CLAUDE.md, Data types), so later type reports show what sqldta delivers instead:

| SQL type | Arrives in Stata as |
|---|---|
| bit | byte |
| tinyint | int |
| smallint | long |
| int | long; `odbc load` promotes it to double, with a message, when a value exceeds Stata's long range |
| bigint | a string, through both drivers |
| decimal, numeric, money, smallmoney, float, real | double. Values beyond 2^53 lose precision: numeric(18,0) 123456789012345678 became 123456789012345680. The format is %10.0g, so decimal(9,2) 9999999.99 shows as 10000000 |
| date | double with %td through Driver 18; a string through the legacy driver, which sqldta converts |
| datetime, smalldatetime | double with %tc through both, but `odbc load` drops fractions of a second: 13:45:30.123 arrived as 13:45:30.000 |
| datetime2 | double with %tc through Driver 18, fractions dropped and 0001-01-01 missing; str27 `yyyy-mm-dd hh:mm:ss.fffffff` through the legacy driver |
| time | skipped by `odbc load`, with a note, through Driver 18; str16 through the legacy driver |
| datetimeoffset | skipped, with a note, through Driver 18; str34 `yyyy-mm-dd hh:mm:ss.fffffff +hh:mm` through the legacy driver |
| uniqueidentifier, sql_variant | skipped through both |
| xml | skipped through Driver 18; text through the legacy driver |
| hierarchyid, geography, geometry | skipped through Driver 18; raw bytes through the legacy driver |
| binary, varbinary, image, rowversion | strL of raw bytes through both |
| char, nchar | strings with their trailing spaces |
| varchar | a string; a character outside ASCII (an e with an acute accent, in a Latin1 code page) arrives as a single byte that is not valid UTF-8 |
| nvarchar, nchar | correct UTF-8, including macrons and CJK characters |
| varchar(max), nvarchar(max), text, ntext | strL, in full (10,000 characters tested) |

Other findings:

- `odbc load` notes a skipped column as "x is of a type not supported in Stata; skipped". sqldta does not see the skip, so label rows for such a column are passed over without being counted as skipped.
- In a whole-table load through Driver 18, the date-time columns that came after a skipped `time` column got %10.0g instead of %tc, although each got %tc when loaded alone; `odbc load` seems to misplace formats after a skipped column.
- `odbc load`'s `bigintasdouble` option stops with an error if a value is too large to be held exactly; sqldta converts `bigint` itself instead.
- Driver 18 encrypts by default and rejects a server certificate that the client does not trust unless the template has `TrustServerCertificate=yes`; Driver 13, Native Client 11.0 and the legacy "SQL Server" driver connect without it (the maintainer's tests, 17 Oct 2026). Driver 17 has not been tried.
- With Driver 18, a column loaded through `sqlselect()` keeps the case of the name as typed (log of 17 Oct 2026).
- The legacy driver rounds decimal and numeric values of precision over 15 to about 15 significant digits: decimal(16,2) 99999999999999.99 arrived as 100000000000000, where Driver 18 gave 99999999999999.984375, the nearest double (log of archive fc0440b). sqldta sends the wider ones as text.
- varchar(max) and nvarchar(max) values arrive as strL through the legacy driver, and through Driver 18 as str# when short and strL when long; the values are the same.
- Stata accepts `tc()` with a time of day alone: `display %tcHH:MM:SS.sss tc(13:45:30.123)` shows 13:45:30.123 (log of archive fc0440b).
- An attempt through a driver that is not installed fails at once, a successful one takes about 0.1 s, and one to an address that does not answer waits for the login time-out, 15 s by default (logs and runs of 21 Oct 2026). ODBC Driver 18.7 and later accept `ConnectTimeout=n;`.

### 4.3 SQL Server

- `[database].sys.all_columns`, joined to `OBJECT_ID()` of each table, lists the columns of tables, views and system views such as INFORMATION_SCHEMA.TABLES. `TYPE_NAME(system_type_id)` gives the base type.
- `datetime` and `smalldatetime` read text of the form `yyyy-mm-dd hh:mm:ss` according to the login's language and DATEFORMAT, which under British English reads the day first. The form with a `T`, `yyyy-mm-ddThh:mm:ss`, and `'YYYYMMDD'` are read the same way everywhere. `date`, `datetime2` and `datetimeoffset` read `yyyy-mm-dd` the same way everywhere.
- SSMS may assume a file's encoding wrongly, so `tests/create_fixtures.sql` is kept in ASCII and writes other characters with `NCHAR()` and `CHAR()`.
- SQL Server compiles a batch as a whole. A statement that names a column that an existing table does not have fails when the batch is compiled, before any statement of the batch runs, so a DROP earlier in the same batch does not help; a table that does not exist yet is resolved when the statement runs. So a script that recreates its objects drops them in a batch of their own first (CLAUDE.md, Coding conventions).
- `ORDER BY` of text follows the database's collation, under which a full stop and an underscore may sort either way round; Link rows without a number are followed in the order of their PropertyText, so the fixtures keep two linked tables in `ref`, whose name sorts before `sqldta_` under any collation (section 5).
- One SELECT can have at most 4,096 columns, and an ordinary table 1,024 ([Maximum capacity specifications for SQL Server](https://learn.microsoft.com/en-us/sql/sql-server/maximum-capacity-specifications-for-sql-server), searched on 23 Dec 2026).
- A sort keeps its rows in a work table, and a hash join can, and a row of a work table can have at most 8,060 bytes, or 8,094 in the words of the message. If the columns of fixed length, counted in full, pass that, no plan is found and the query stops with error 8618; if only some rows turn out too long, it stops while it runs, with error 511, "Cannot create a row of size ..." ([Maximum Row Size and Query Hints](https://learn.microsoft.com/en-us/archive/blogs/craigfr/maximum-row-size-and-query-hints) and [Troubleshooting error 511 using XEvents](https://learn.microsoft.com/en-us/archive/blogs/sqlserverfaq/troubleshooting-error-511-using-xevents), read through searches on 23 Dec 2026). `sqlrand(2)` on the generated table split in two, which sorted the joined rows, stopped the second way, with a row of 9,221 bytes, r(682) (test 232 in the logs of ef9d92f and 8ffa432). Since the change after those logs, the sample of a split table is drawn before the join (CLAUDE.md, Split tables), and the same command loads its two rows (log of e591cfa).
- Columns of variable length can be moved out of a row that would be too long, with a pointer of 24 bytes left in the row ([Row-Overflow Data Exceeding 8 KB](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2008-r2/ms186981(v=sql.105)), read through a search on 23 Dec 2026), so a fixture that is to pass the limit needs many short columns or columns of fixed length. `sqldta_test_longa` and the two tables linked to it have one char(3700) and forty varchar(10) columns each.
- `OUTER APPLY (SELECT TOP (1) ...)` most likely gives nested loops, because the optimiser has no rule that turns this form into another kind of join ([an answer on Microsoft's question site](https://learn.microsoft.com/en-us/answers/a/477921), read through a search on 23 Dec 2026). sqldta uses it for a random sample of a table with two or more linked tables. With it, samples of a generated table of long rows split in three loaded, without an index and with primary keys (tests 235 and 236 in the log of e591cfa).
- `ROW_NUMBER() OVER (PARTITION BY ...)` takes an `nvarchar(max)` column: the label query of a split table partitions by PropertyText cast to that type, and tests 36 to 39, 228 and 229 passed (log of 0c2387c).
- Trailing spaces: `char(n)` and `nchar(n)` are padded with spaces to `n`, and ODBC returns the padding. Comparisons with `=` ignore trailing spaces, and `LEN()` counts characters without them, whereas `DATALENGTH()` counts bytes with them. With the default ANSI_PADDING ON, a `varchar` value keeps any trailing spaces it was stored with.
- sqldta is specific to SQL Server (`TOP`, `NEWID()`, brackets, `N'...'`, `OBJECT_ID()`, collations), and its column query reads `sys.all_columns`; SQL Server's documentation advises against INFORMATION_SCHEMA for finding the schema of an object.
- Whether names compare with regard to case depends on the database collation; under a case-sensitive collation a table can have both `var1` and `Var1`. Stata names are case-sensitive.
- A table with a clustered columnstore index reads only the columns that a query names, and a whole-row read of such a table can be slow on the server itself, more so when it has a single row group, which one thread reads; loading fewer columns with `sqlselect()` is expected to help there. Not measured by a log (archive HANDOVER.md, section 3.3).

## 5. The move to the public repository

Decided by the maintainer on 21 Oct 2026, and planned and approved the same day: sqldta is published from a new public repository, `w4rhol/sqldta`, whose first commit holds the release tree prepared on the branch `claude/optimistic-edison-kgstwr`; the private repository is renamed `w4rhol/sqldta-dev` and archived.

### Decisions

- The public repository's first commit is authored and committed by the maintainer's noreply address, with neither of the two Claude lines in its message, and unsigned.
- Before the copy, the release tree is tested from a branch of the private repository (step 4), and the new repository is created private and made public only after its check (steps 8 to 12).
- Left out of the public tree: `legacy/`, the predecessor's code; the benchmark against the predecessor; and files specific to the site where sqldta was first written; kept: `examples/site_setup_example.ado`, which worked when the maintainer tried it by hand on 21 Oct 2026, and `images/`.
- The tests and the benchmark have a database of their own, `_sqldtaTesting` (CLAUDE.md, hard constraint 6), with the fixtures in the schemas `sqldta_test` and `sqldta_alt`, and in `dbo` and `ref` for the defaults; the benchmark, after the release, in `sqldta_bench`. Size is not a concern.
- "ICD-10-AM" stays in the README. The copyright is the maintainer's, under MIT. The floor stays at Stata 16, updated to 1 Sep 2020 or later (section 4.1, item 14).

### What was built, on the branch `claude/optimistic-edison-kgstwr`

- An orphan branch made from the archive's `main` at 06c4b92, so that it shares no history.
- `tests/create_fixtures.sql`, replacing the earlier fixture script, as approved: everything in `_sqldtaTesting`, with a check that stops it in any other database; the generated known table `sqldta_test_known` (1,000 rows, 11 columns, `Category` with value labels and `Score` with notes) and table of admissions `sqldta_test_adm` (20,000 rows); the view `ref.DataProperties` of the fixture label table; `sqldta_test_otherlayout` for test 202; `dbo.sqldta_test_dflt` for test 158; and `sqldta_test_version`, version 1. Two changes from the approved design:
  - The generator squares its value between two of Park and Miller's steps. With the multiplier alone, which is linear, each column would be a shifted copy of the others, so that, for example, the category of `diag2` would follow from that of `diag1`.
  - `sqldta_test_part` and `sqldta_test_samex` stay in `ref`, because Link rows are followed in the order of their PropertyText under the database's collation (section 4.3), and `ref.` sorts before `sqldta_` under any collation, where `sqldta_test.` against `sqldta_test_` would not.
- A reproduction of the generator in Python, run on 21 Oct 2026 before the push, gave for January 2023 554 admissions, of which each README example selects some: 31 with LIKE 'I21%', 30 with the `if` qualifier's `substr()`, 17 with `= 'I21.4'`, 77 in C00 to C97, 102 with E10 to E14 in any column, 168 with a stay over 30 days, 30 admitted on 15 Jan 2023, 10 aged 65 or more with J10 to J18, and 99 by the subquery; with 36 codes in lower case or with a trailing space, and near misses (C98 and C99, J19, E15 to E19). In the known table, every code of `Category` occurs, and `Total` stays below 2^53.
- `tests/test_sqldta.do`: the settings fixed but four (section 3, The loop); the two checks before test 1; the generated known table for tests 1 to 35; the fixture schema in `TEST_FIXSCHEMA`; tests 158, 160, 162, 163, 164, 197, 201 and 202 changed; tests 203 and 210 removed; the README's examples as tests 212 to 221, with a sample of 10 rather than 100, so that it samples; `clear mata` moved to 222. 220 tests in all.
- `dev.do`: `do dev release`, and a line that says which copy is in use.
- `src/`: version 1.0.0 in every `*! version` line, Distribution-Date 20261021; commit citations marked archive; one comment made general; the help file's Requirements with the floor, its paragraph on the site's view replaced by a pointer to the setup guide, and two mentions of unreleased versions reworded; the same rewording in the example settings file; the Requires line of `sqldta.pkg`.
- README, `docs/setup.md` and `docs/development.md` updated; CLAUDE.md and this file rewritten.

### The log at ab7e6c9

The maintainer created `_sqldtaTesting`, ran `tests/create_fixtures.sql` in SSMS, trimmed `tests/test_config_local.do` to `TEST_SERVER` and `TEST_SERVER2`, and ran the tests on 21 Oct 2026 (Stata 19 SE, through the default template, ODBC Driver 18). The log's branch and commit lines read `claude/optimistic-edison-kgstwr` and ab7e6c9, the pushed head. It shows:

- 220 passed and 0 failed; both checks before test 1 passed (every file of the package found in the clone's `src/`; fixtures version 1).
- The README's examples, tests 212 to 221, selected exactly the rows that the Python reproduction of the generator gave: 554 admissions in January 2023, and 31, 30, 17, 77, 102, 168, 30 and 10 rows for the eight examples compared with their Stata equivalents. So the generator in SQL and its reproduction agree.
- Tests 162 and 163 found the schemas `dbo`, `ref`, `sqldta_alt` and `sqldta_test`, and the linked tables in `ref`; tests 160 and 197 showed only the number of databases on each server.
- The log shows nothing from outside `_sqldtaTesting` beyond what CLAUDE.md, hard constraint 6, allows: the second server's name does not appear, and the first appears where the tests name the server. The clone's folder appears, in the output of `which` and of the first check before test 1, as in every earlier log, which is one more reason that logs stay out of the repository and off GitHub.
- Two notes from Mata, that `txt` and `vals` may be used before they are set, come from the test file's helper `t_labeldump()`, unchanged from the archive, and are harmless.

### The copy, and the log at e9e6046

- Step 9 was not needed. After the rename, the session that had prepared the branch could reach the new, empty `w4rhol/sqldta`, because a session's access to a repository goes by its name, and it did step 10.
- Step 10, on 22 Oct 2026: the tree of 2f7d4be was extracted with `git archive` into a new, empty repository, where `git write-tree` gave 531b3386244edd55ad95582a273b561708bed418, the tree the maintainer approved. One commit, e9e6046, with no parent, unsigned, with the maintainer's noreply address as author and committer and the message "sqldta 1.0.0", was pushed to `main` alone.
- Step 11: GitHub showed one branch, `main`, at e9e6046, credited to the maintainer's account. A fresh clone held one commit, of tree 531b338, and no email address but the two of CLAUDE.md, hard constraint 5. The maintainer cloned the repository afresh, copied `tests/test_config_local.do` into it, and ran the tests on 22 Oct 2026 (Stata 19 SE, ODBC Driver 18). The log's branch and commit lines read `main` and e9e6046; both checks before test 1 passed; 220 passed and 0 failed.
- Step 12: the repository was made public, with a ruleset on `main`, a description and topics.
- Step 13, in part: `stata.toc`, `sqldta.pkg` and the seven files that it lists, downloaded from the install URL by the session without signing in, were each the same, byte for byte, as in tree 531b338; and the maintainer installed the package from a clone with `net install`, and it worked. Installing from GitHub in Stata, and `adoupdate`, are still to be tried (section 6).
- Step 14: the release v1.0.0, "sqldta 1.0.0", was published on 22 Oct 2026, with its tag on e9e6046, as the latest release.
- Step 15: `w4rhol/sqldta-dev` was archived on 22 Oct 2026, and this record was made in the first pull request of this repository.

### The steps

| # | Step | Who | State |
|---|---|---|---|
| 0 | Merge archive pull request #12 | maintainer | done (section 2) |
| 1 | Commit identity: the noreply address in each clone and on the machine; GitHub's two email settings | maintainer | done |
| 2 | Create `_sqldtaTesting` | maintainer | done, 21 Oct 2026 |
| 3 | Design of the fixtures and tests, approved on 21 Oct 2026; the release tree on the branch | Claude | done |
| 4 | Test and review round: run `tests/create_fixtures.sql` and the tests; try `examples/site_setup_example.ado` by hand; review the help file; read CLAUDE.md and this file in full; search for terms only the maintainer knows | maintainer, with Claude's fixes | done, 21 Oct 2026: the log passed at ab7e6c9 (220 passed, 0 failed); the example worked; the help file, CLAUDE.md and this file read, and wording in them, the development guide and the comments of the test files changed at the maintainer's request; the maintainer's search found no term |
| 5 | Final commit on the branch, with the logs; the maintainer approves its tree hash; the fixtures of the earlier design removed from the databases where they were | Claude; maintainer | done: tree 531b338, at 2f7d4be, approved; fixtures removed, 21 Oct 2026 |
| 6 | Delete the archive's branch `claude/laughing-lamport-bh1yt3` | maintainer | done |
| 7 | Rename the repository to `sqldta-dev`; change the remote of every clone at once (`git remote set-url origin https://github.com/w4rhol/sqldta-dev.git`) | maintainer | done |
| 8 | Create `w4rhol/sqldta`, private and empty | maintainer | done |
| 9 | A new session on `w4rhol/sqldta-dev`, which attaches `w4rhol/sqldta` with push access | maintainer | not needed (above) |
| 10 | Copy: the approved tree alone, in a new empty repository, one commit, pushed to `main` | Claude | done, 22 Oct 2026: e9e6046 |
| 11 | Check, fresh clone and test run, while private | Claude; maintainer | done, 22 Oct 2026: 220 passed, 0 failed at e9e6046 |
| 12 | Make public; a ruleset that blocks deletion and force pushes on `main` | maintainer | done, 22 Oct 2026 |
| 13 | `net install` from GitHub into a temporary folder | maintainer | in part: the files that GitHub serves checked; installed from a clone; an installed copy updated with `adoupdate`, 23 Dec 2026 (section 6); a first installation from GitHub not reported |
| 14 | Release v1.0.0 on GitHub, which makes the tag; the site's copy updated | maintainer; Claude drafts the notes | the release published, 22 Oct 2026; the site's copy to be updated from GitHub |
| 15 | Record in this repository; archive `sqldta-dev` | Claude; maintainer | archived, 22 Oct 2026; this record in the first pull request |
| 16 | The benchmark on generated tables, as the first pull request | Claude; maintainer | to do |

The fixtures of the earlier design were dropped from the databases that held them by the maintainer on 21 Oct 2026 (the databases are not named here).

## 6. Open questions and work after the release

- A first installation from GitHub with `net install` has not been reported (section 5, step 13). Updating has: on 23 Dec 2026, after the release of 1.4.0, the maintainer, who had been given `adoupdate sqldta, update`, wrote that it was merged, updated and working. `ado update` takes a package from where it was installed from, which was not said to be GitHub or a clone.
- The site's view over its label table of another layout still gives the PropertyTypes Format and DataLabel. Its updated definition, which gives VariableFormat and DatasetLabel, is to be run at the site once every copy of sqldta that reads the view is at 1.1.0 or later, since 1.0.0 does not read the new names (section 9).
- The benchmark on generated tables, in `sqldta_bench` of `_sqldtaTesting`: tables of many rows, many columns, character columns, date-time columns, bigint and wide decimal columns, many value-label rows, and a columnstore copy, made by `tests/create_bench_tables.sql` with the generator of the fixtures at a scale set at its top; and `tests/benchmark.do`, which compares the clone's `src/` with the latest release, installed from its tag into a temporary folder, and with `odbc load` alone, in one Stata session, switching by the ado-path and `discard`. Its results can be recorded here and in pull requests, because they are on generated data.
- Whether sqldta should offer to load columns whose names are not valid Stata names under names made valid, such as with `strtoname()`, with the original names in variable labels; the design leaves them out (CLAUDE.md, Column selection). The maintainer is willing to come back to it as an improvement after the first release (archive 6446af4, 21 Oct 2026).
- Databases with a case-sensitive collation: not supported (CLAUDE.md, Collation); the maintainer may look at them again after the first release.
- ODBC Driver 17 has not been tried; Stata 16 and 17 cannot be tested.
- Whether the shim of the site's repository should send calls through sqldta, rather than through the earlier code, in a database that has no label table of sqldta's layout once `SQLDTA_LABELFALLBACK` is set there (section 10). A question for that repository.
- Since 23 Oct 2026 the maintainer's Stata cannot find ODBC Driver 18, does not connect through Driver 17 either, and connects through Driver 13 (section 9). When Driver 18 is available again, run the tests through it, so that 1.1.0 has a log through Driver 18 as well.
- Whether to add a Char type for other characteristics, with the name in PropertyCode and the value in PropertyText.
- Whether `_sqldta_odbc` should also put `clear` and the connection before `exec()`; sqldta's own clearing of the target frame already avoids the error (test 168), so this is not needed for correctness.
- Whether a plain load of a table split in three or more can stop because the joined rows are long. The tables are joined with LEFT JOIN, for which SQL Server may choose a hash join that keeps rows joined already in a work table (section 4.3). Full loads of three generated tables of long rows, of 500 rows each, did not stop, without an index and with primary keys, with and without a filter (tests 235 and 236 in the log of e591cfa). Which kind of join SQL Server chose for them is not known, and it may choose another for larger tables. If a load is ever reported to stop with `Cannot create a row of size ...`, the linked tables could be looked up with OUTER APPLY in a full load as well, which may be slow for linked tables without an index on the key.
- `sqlrand()` still stops on a table or a view that is not split, if a row is longer than 8,094 bytes, as in a view that joins wide tables. The help file and docs/setup.md say what to do: load fewer columns, or describe the tables with Link rows.
- An optional GitHub Actions check on pull requests that fails when a commit's author or committer address is not one of the allowed noreply addresses, or when a file contains a term from a list kept as a repository secret, printing only file names and line numbers.

## 7. Tests

`tests/test_sqldta.do` has 235 tests, each under `capture noisily`, and ends with `SQLDTA TESTS: <n> passed, <m> failed`. Every object it reads is made by `tests/create_fixtures.sql` in `_sqldtaTesting`. Test numbers match those of the archive's logs; 203 and 210 are not used.

| Tests | Cover |
|---|---|
| 1 to 35 | on the generated known table: loading into a new or the current frame, refusal without `clear`, `clear`, a table that does not exist, each label option through the default label table `ref.DataProperties`, no labels, a missing label table, the settings, `sqlselect()` with `lowercase` and in mixed case, `sqlwhere()`, `sqlrand()`, the default and required server, the connection template and `dsn()`, abbreviations, dates through both drivers, no leftover frames, the returned results, exact text from the fixture label table (31 to 34), `%database%` |
| 36 to 48 | Link-row joins with `sqlselect()`, `sqlrand()`, whose rows must be rows of the full load, and labels, a repeated key, `sqlselect()` wildcards, commas, unknown names, case and reserved words, skipped-row counting, VariableFormat and DatasetLabel rows, notes in PropertyCode order |
| 49 to 80 | the `if` qualifier, each expression compared with a full load followed by `keep if`; an unsupported expression; `if` with `sqlwhere()` |
| 81 to 100 | the data-type tables: the `if` qualifier on each supported type, `bigint` conversion, refusal of the types still unsupported, labels on several types, among them a format and a data label from rows under the old names Format and DataLabel (100) |
| 101 to 112 | how sqldta loads each type, and the same values through the template and the DSN |
| 113 to 152 | the `if` qualifier on date-time and time columns, each compared with `keep if`; refusals of comparisons of days with milliseconds |
| 153 to 159 | `labels()`; the options of the earlier syntax and names that are not `table` or `schema.table` refused; the default schemas `dbo` and `ref`, with real objects; a view loads |
| 160 to 167 | the query subcommands of `sqldta_dlg`: databases (checked, not shown) and from `SQLDTA_DATABASES`, schemas, tables and views, the description of a split table and of a view, a missing label table, and queries that fail |
| 168 | `clear` into a frame that holds data, for the wide fixture table and the types table |
| 169 to 179 | bit, and the `if` qualifier on it |
| 180 to 190 | text columns as they are and with `unicode()`; date-times as numbers against the text method, and `SQLDTA_DTTEXT`; the label step on `sqldta_test_lbl` |
| 191 to 199 | the dialog helper: `r(default)` from `SQLDTA_DEFAULTDB`, the text of each column, the time of a description and where it goes (shown, not checked), two servers when `TEST_SERVER2` is set (checked, not shown), Find, a table with no valid column name |
| 200 | the strings of `src/sqldta.dlg` |
| 201 | tables of the same name in `sqldta_test` and `sqldta_alt`, each with its own rows and linked table, and a linked table in `ref` |
| 202 | a label table without the columns of the layout, `sqldta_test_otherlayout` |
| 204 to 209, 211 | the settings file, precedence of option, global and file, `macro drop _all`, connection templates tried in order, the helper's choice of template, the example settings file, and the example where `net install` puts it |
| 212 to 221 | the README's examples of `sqlwhere()` and the `if` qualifier on `sqldta_test_adm`, for January 2023, each compared with its Stata equivalent; a subquery and a sample of 10 |
| 222 to 225 | `SQLDTA_LABELFALLBACK` with `sqldta_test_oldlabels`: the same labels, and linked tables in the same order, as through the fixture label table, read only when the label table is not found, by name in any schema, from the settings file, a fallback not found or of another layout, and the dialog's description |
| 226 | `r(description)` and `r(desctable)` through the fixture label table and the fallback, not counted as skipped, empty with `labels(none)` or without a row of PropertyCode 1; the dialog's text then |
| 227 | the helper's actions with no dialog open end without an error |
| 228 | a table split across five: the linked tables joined in the order of PropertyCode as a number, one without a number last, one given twice joined once; the order of the variables; a column that three of the tables have |
| 229 | the same tables: which table's data label, variable label, value labels and description apply, the order of the notes, and the dialog's text; a view that has only Link rows |
| 230 | the notes of `sqldta_test_notes`, 10,000 generated variable notes and some of awkward text, each compared with what the commands of sqldta 1.4.0 give; three notes longer than a characteristic holds, two of them of characters of two bytes, of which one is cut inside a character; `c(charlen)`, and the time of each way (shown, not checked) |
| 231 | the variable labels of `sqldta_test_varlbl`, of awkward or long text, each compared with the text as it is stored |
| 232 | `sqldta_test_widea`, a generated table of 2,001 columns split in two, with 13,765 label rows: the values, order, types, labels, formats and notes of every column, by the rules of the fixtures; `sqlselect()` on it over two lines with tabs and wildcards; `sqlrand()` on it, alone and with a filter on the second table; the time with and without labels (shown, not checked) |
| 233 | the texts of test 231 as value labels, each compared with the text as it is stored; a text of 40,000 characters, which `label define` decides; which texts `st_vlmodify()` and `label define` do not keep (shown, not checked) |
| 234 | `sqlrand()` on `sqldta_test_rep`, whose key repeats and is missing in some rows, with two linked tables and, through a view, with one |
| 235, 236 | `sqlrand()` on `sqldta_test_longa`, a table of long rows split in three, without an index and with primary keys; what a full load of it gives (shown, not checked) |
| 237 | `clear mata`; it stays last, because it clears the test file's own Mata functions |

Before test 204, the type report shows the server's version, compatibility level and collation and how each column of the data-type tables arrives, and the clear report shows `odbc load` with `clear` after a long query; neither is counted. After test 237, the data-type tables and the known table are loaded into frames and left there for inspection.

## 8. History of test logs

| Date | Commit | Result | What it showed |
|---|---|---|---|
| 17 to 21 Oct 2026 | archive, 35 logs | to 212 passed, 0 failed | archive HANDOVER.md, section 7; the last at archive 37e355f |
| 21 Oct 2026 | ab7e6c9 (branch `claude/optimistic-edison-kgstwr`), Stata 19 SE, template through ODBC Driver 18 | 220 passed, 0 failed | the first run against `_sqldtaTesting`: both checks before test 1; the generated known table in tests 1 to 35; the README's examples (212 to 221) with the row counts that the Python reproduction of the generator gave (section 5) |
| 22 Oct 2026 | e9e6046 (`main`; the first commit of this repository, and the release v1.0.0), Stata 19 SE, template through ODBC Driver 18, from a fresh clone | 220 passed, 0 failed | the release's own commit, from a fresh clone: both checks before test 1 passed (section 5) |
| 23 Oct 2026 | 5e732d3 (branch `claude/eloquent-cannon-xfrjit`, pull request #2), Stata 19 SE, template through ODBC Driver 18 | stopped before test 1 | the files of the package were found; the version of the fixtures could not be read, r(682), the driver's message hidden by `capture` (section 9) |
| 23 Oct 2026 | 27884a5 (branch `claude/eloquent-cannon-xfrjit`, pull request #2), Stata 19 SE, template through ODBC Driver 18 | stopped before test 1 | the driver's message: the ODBC Driver Manager found no driver of the template's name (SQLSTATE IM002); the maintainer's Stata could not use ODBC Driver 18 that day (section 9) |
| 23 Oct 2026 | cc123bb (branch `claude/eloquent-cannon-xfrjit`, pull request #2; sqldta 1.1.0; the code of 27884a5, section 9), Stata 19 SE, template through ODBC Driver 13 | 220 passed, 0 failed | fixtures version 2; the renamed types and the old names Format and DataLabel (tests 47, 100, 111, 153, 154, 159, 164, 165, 201) (section 9) |
| 23 Oct 2026 | 600d792 (branch `claude/quirky-brown-w7d5xx`; sqldta 1.2.0), Stata 19 SE, template through ODBC Driver 13 | 222 passed, 2 failed | fixtures version 3; tests 222 and 225 passed; 223 and 224 failed in the tests themselves (section 10) |
| 23 Oct 2026 | 7992273 (branch `claude/quirky-brown-w7d5xx`; sqldta 1.2.0), Stata 19 SE, template through ODBC Driver 13 | 224 passed, 0 failed | `SQLDTA_LABELFALLBACK`, tests 222 to 225 (section 10) |
| 28 Oct 2026 | 517b842 (branch `claude/quirky-brown-w7d5xx`; sqldta 1.3.0), Stata 19 SE, template through ODBC Driver 13 | 225 passed, 0 failed | fixtures version 4; `r(description)` and the dialog's description (tests 164, 165, 225 and 226) (section 11) |
| 29 Oct 2026 | 7be9f62 (branch `claude/quirky-brown-w7d5xx`, pull request #5; sqldta 1.3.1), Stata 19 SE, template through ODBC Driver 13 | 225 passed, 0 failed | the third pass over the dialog's layout; test 200 on the new dialog file (section 12) |
| 23 Dec 2026 | 0c2387c (branch `claude/amazing-darwin-ewra6v`; sqldta 1.4.0, with 1.3.2), Stata 19 SE, template through ODBC Driver 13 | 228 passed, 0 failed | fixtures version 5; the dialog's helper without a dialog (test 227), the order of linked tables (228) and the first table's label rows (229) (sections 13 and 14) |
| 23 Dec 2026 | 76a8f6f (branch `claude/amazing-darwin-ewra6v`; sqldta 1.4.1, with only the notes moved to Mata), Stata 19 SE, template through ODBC Driver 13 | 227 passed, 2 failed | fixtures version 6; test 196 stopped at `profiler clear`, a fault of the test; test 230 showed that a note longer than 67,784 bytes was lost (section 15) |
| 23 Dec 2026 | ef9d92f (branch `claude/amazing-darwin-ewra6v`; sqldta 1.4.1, with the lists of columns moved to Mata), Stata 19 SE, template through ODBC Driver 13 | 229 passed, 2 failed | fixtures version 7; every value and label of the wide pair right (test 232); test 230 expected a note one byte too long; test 231 found a fault of `label variable`, older than 1.4.1; `sqlrand()` stopped on the wide pair (section 15) |
| 23 Dec 2026 | 8ffa432 (branch `claude/amazing-darwin-ewra6v`; sqldta 1.4.1, with the label rows ordered and set in Mata), Stata 19 SE, template through ODBC Driver 13 | 230 passed, 1 failed | fixtures version 7; every variable label as stored; of the same texts given to `st_vlmodify()` by test 231, one was not read back as it was given; descriptions shorter again; `sqlrand()` stopped on the wide pair again (section 15) |
| 24 Dec 2026 | e591cfa (branch `claude/amazing-darwin-ewra6v`; sqldta 1.4.1, with value labels read back and the sample of a split table drawn before the join), Stata 19 SE, template through ODBC Driver 13 | 235 passed, 0 failed | fixtures version 8; every value label as stored, and the text that `st_vlmodify()` does not keep, a single blank (test 233); random samples of split tables with long rows, and with a key that repeats (38, 232, 234 to 236); full loads of three tables of long rows (section 15) |

## 9. Version 1.1.0: VariableFormat and DatasetLabel

### Decisions

On 22 Oct 2026 the maintainer asked for two PropertyTypes of the label table to be renamed, Format to VariableFormat and DataLabel to DatasetLabel, so that the types about a variable begin with Variable and those about the dataset with Dataset. The plan was approved the same day, with its three recommendations:

1. sqldta reads the old names as well, as the new ones, so that label tables and views made for 1.0.0 keep working. Without this, the label query, which selects only the requested types, would no longer fetch rows under the old names, and their formats and data labels would be lost without a message.
2. The words of `labels()` stay as they are: `formats` and `datalabel`, so that scripts, `r(labels)`, `r(n_formats)` and the dialog do not change. The dialog's box already reads "Dataset label".
3. The change is released as 1.1.0 from this branch, because `net install` installs from `main`: the `*! version` lines of the files that changed, the Distribution-Date of `sqldta.pkg` and the README's status line are brought up to date here, and the maintainer publishes the release v1.1.0 after the merge.

### What changed

- `src/sqldta.ado`: `_sqldta_labeltypes` gives VariableFormat and DatasetLabel in `r(types)`; the label query adds `PropertyType = N'Format'` when VariableFormat is requested and `PropertyType = N'DataLabel'` when DatasetLabel is; `_sqldta_lblprep` reads `format` as `variableformat` and `datalabel` as `datasetlabel`; `_sqldta_apply` compares with the new names.
- `src/sqldta_dlg.ado`: the description's sentence for a table with no DatasetLabel or DatasetNote row; a comment.
- `src/sqldta.dlg`: the tooltips of the boxes for formats and the data label. Both still begin with `labels(`, which test 200 checks.
- `src/sqldta.sthlp`: the new names throughout, and one sentence on the old names under The label table.
- `tests/create_fixtures.sql`: the new names in every row but two, the Format row of `xdate` and the DataLabel row of `sqldta_test_types`, which keep the old names so that test 100, which asserts both, covers them; test 111 covers VariableFormat on the same table, and tests 47, 153, 154, 159, 164, 165 and 201 cover the new names elsewhere. No row was added or removed, so the counts that the script lists and that the tests expect are unchanged. Fixtures version 2, with `TEST_FIXVERSION` in `tests/test_sqldta.do`.
- `tests/test_sqldta.do`: the fixture version and comments; no assertion changed.
- `docs/setup.md`: the layout, the example rows, and one sentence on the old names. The README does not name the types; its status line gives 1.1.0.
- `CLAUDE.md`: the `labels()` paragraph, Labels, Data types, End of run, Dialog, the Metadata contract and Status.

### The site's view

The site where sqldta was first written reads its label table of another layout through a view of the package's layout, which gives Format and DataLabel. Its definition is in the archive, `examples/data_properties_view.sql` (agreed 21 Oct 2026, archive HANDOVER.md, section 4.14), and was left out of this repository because it names that site's label table and its columns (CLAUDE.md, hard constraint 3). In this session the archive was attached with read access and cloned, the file was found, and a copy that gives VariableFormat and DatasetLabel, with nothing else changed but its comments, was given to the maintainer to keep and run at the site. It is not in this repository, and the archive, which is read-only, was not changed.

Order at the site: sqldta 1.1.0 reads both names, but 1.0.0 reads only the old ones. So the site's copy of sqldta, and any copy that users installed themselves, is updated to 1.1.0 first, and the view is changed after; changed before, it would leave copies at 1.0.0 without formats and data labels, without a message.

### The logs

- 5e732d3, 23 Oct 2026: the branch and commit lines matched the pushed head. The run stopped at the second check before test 1: `odbc load` of the version of the fixtures failed with r(682), and the log opened and closed in the same second. The maintainer reported that `tests/create_fixtures.sql` had run in SSMS with the expected counts (1,156 rows in the fixture label table and in `ref.DataProperties`, 1,000, 20,000, 8, 6, 12 and 2). The code of the check is the same as at e9e6046, whose log passed it. Had the script not run at all, the check would have found version 1; r(682) at once means that the table did not exist when the query ran, as while the script is still running, between its drops and the end of its second batch, or that the connection was refused. The check ran `odbc load` under `capture`, which hid the driver's message, so the log cannot tell which. The next commit runs it under `capture noisily` and names both causes in its message; nothing else changed.
- 27884a5, 23 Oct 2026: the branch and commit lines matched the pushed head. The check showed the driver's message: "[Microsoft][ODBC Driver Manager] Data source name not found and no default driver specified", SQLSTATE IM002, which the Driver Manager gives when no driver of the name in the template is registered, before any connection to the server. So the first log failed the same way, and neither log ran any code of 1.1.0. The same day, the maintainer's installed sqldta, through the dialog in a new session, gave the note that it connected through template 3 of the 5 of the example settings file, ODBC Driver 13, because templates 1 and 2, ODBC Driver 18 and 17, did not connect. `_sqldta_settings.ado` and `_sqldta_odbc.ado` are the same as in 1.0.0, and the note is the warning of a fallback driver that the maintainer asked for on 21 Oct 2026, so the package behaved as designed. Driver 18 worked through the same template on 22 Oct 2026 (the log at e9e6046), so something on the machine that runs Stata changed between the two days. Until Driver 18 is back, the tests run through Driver 13, set as `TEST_CONNECTION` in `tests/test_config_local.do`; the whole suite passed through Driver 13 before, with the same results as through Driver 18 (archive logs of 2880551).
- cc123bb, 23 Oct 2026, through ODBC Driver 13 as the template: the branch and commit lines matched the pushed head; fixtures version 2; 220 passed and 0 failed. Among them: test 47, the DatasetLabel and VariableFormat rows of `sqldta_test_main`; test 100, the format of `xdate` and the data label of `sqldta_test_types` from rows under the old names Format and DataLabel; test 111, the VariableFormat row of `xdatetime`, with the counts expected; tests 153 and 154, each word of `labels()`; test 159, the view; tests 164 and 165, the dialog helper's descriptions; test 201, tables of the same name in two schemas. The notes of fallback templates in the log come from test 207, which puts a template that fails first on purpose. cc123bb changed only CLAUDE.md and HANDOVER.md, so the code it tested, `src/` and `tests/`, is that of 27884a5. At the maintainer's request, the branch was rewritten from 27884a5 on the same day, to reword commit messages and records: cc123bb and the commits after it were replaced by one commit, and are no longer in the branch's history; 5e732d3 and 27884a5 are unchanged.

### After the log at cc123bb

On 23 Oct 2026 the maintainer asked for a plainer note when sqldta connects through a template other than the first. The note of `_sqldta_cfg_note` in `_sqldta_settings.ado` (version 1.1.0) now reads, on two lines, `note: connected to <server> via fallback driver <driver>;` and `see sqldta settings`; a template that names no driver is named by its number, and the word `dsn` as the ODBC data source named after the server. The driver's name comes from a new function, `_sqldta_cfg_driver`, which `_sqldta_cfg_what` now uses too, so that `sqldta settings` shows the same as before. The note when no template connects is unchanged. No test checks the wording of either note; the setup guide's table of messages gives the new one. The maintainer chose not to run the tests again for this change, so it is untested.

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The change, in one commit, pushed to `claude/eloquent-cannon-xfrjit` | Claude | done: 5e732d3 |
| 2 | Pull; run `tests/create_fixtures.sql` in SSMS (fixtures version 2); run `tests/test_sqldta.do`; upload the log | maintainer | fixtures run, 23 Oct 2026; the logs at 5e732d3 and 27884a5 stopped before test 1, because the maintainer's Stata could not find ODBC Driver 18 (above); the log at cc123bb, through Driver 13, passed: 220 passed, 0 failed |
| 3 | Fix what fails, until a log passes on the head | Claude; maintainer | done: nothing of 1.1.0 failed |
| 4 | Pull request #2 into `main`, merged with a merge commit | Claude; maintainer | done, 23 Oct 2026: 63e7f14 |
| 5 | Release v1.1.0 on GitHub, with its tag on the merge commit; the site's copy updated | maintainer; Claude drafts the notes | the tag v1.1.0 is on 63e7f14; the site's copy not recorded |
| 6 | The site's view replaced by the updated definition, after step 5 | maintainer | to do |

## 10. Version 1.2.0: backward support for a predecessor's label table

### Decisions

On 23 Oct 2026 the maintainer asked that sqldta read the label table of its predecessor's layout when it finds no label table of its own layout, because moving the site's databases to the new layout will take time; and that this be documented as little as possible. Approved the same day:

- The setting `SQLDTA_LABELFALLBACK` names that table; the package holds no default name for it. Its column names and type codes are in the public repository by the maintainer's exception to CLAUDE.md, hard constraint 3.
- It is read only when the label table is not found, with rows matched by table name alone, as the predecessor matched them. DataType is not read.
- The table may hold the predecessor's types and the current ones together, and each is read as the current type (the maintainer's answer of 23 Oct 2026, in place of a choice between the two sets).
- The fallback adds no query: one query checks both tables (the maintainer's request of 23 Oct 2026, for the dialog above all).
- The maintainer's view over the earlier table goes into the repository as `examples/data_properties_view.sql`, with the site's table name replaced by `ref.MyLabelTable`, its SQL otherwise unchanged.

### What changed

`src/sqldta.ado` (the check and Link query of `_sqldta_meta`, the label query of `_sqldta_labels`, the summary line), `src/_sqldta_settings.ado` (the setting, its display and `r(labelfallback)`), the help file, the example settings file (the setting, commented out), `docs/setup.md` (a row and a pointer to the example), the README's version line, `tests/create_fixtures.sql` (`sqldta_test_oldlabels`, version 3) and `tests/test_sqldta.do` (tests 222 to 225, and an option of `t_samelabels` that compares notes in sorted order, for notes whose order SQL Server does not guarantee).

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The change, pushed to `claude/quirky-brown-w7d5xx` | Claude | done |
| 2 | Pull; run `tests/create_fixtures.sql` in SSMS (fixtures version 3); run `tests/test_sqldta.do`; upload the log | maintainer | done: the log at 600d792 (below) |
| 3 | Fix what fails, until a log passes on the head | Claude; maintainer | done: the log at 7992273 passed |
| 4 | The Distribution-Date of `sqldta.pkg`; pull request into `main`, merged with a merge commit | Claude; maintainer | the Distribution-Date stays 20261023, the date of the merge at the maintainer's instruction of 23 Oct 2026 and also the date of 1.1.0, so `adoupdate` does not offer 1.2.0 to a copy of 1.1.0, which the README's install line with `replace` added updates; merged in pull request #3: 7ea85f0 |
| 5 | Release v1.2.0, with its tag on the merge commit | maintainer | done: the tag v1.2.0 is on 7ea85f0 |

### The logs

- 600d792, 23 Oct 2026, through ODBC Driver 13 as the template: the branch and commit lines matched the pushed head; fixtures version 3; 222 passed and 2 failed. Test 222 passed: the known table, the split table and the types table had the same labels, formats, notes, data labels, linked tables and counts through the fallback as through the fixture label table, and the summary line ended with the fallback's name. Test 225 passed, and `sqldta settings` showed the setting from the file. Tests 223 and 224 failed on a line of the form `frame f: assert` with `: variable label` or `: data label`, which Stata expands in the current frame before the prefix switches (section 4.1, item 9), so the rest of each test did not run; the next commit puts those lines in `frame f { }` blocks, as test 201 does, and changes nothing else. The fixtures are unchanged.
- 7992273, 23 Oct 2026, through ODBC Driver 13 as the template: the branch and commit lines matched the pushed head; fixtures version 3; 224 passed and 0 failed. Tests 223 and 224 ran to the end: `sqldta_test_same` in `sqldta_test` and in `sqldta_alt` each got the fallback's rows filed under that name (value-label sets 1, variable labels 1, dataset notes 1, no linked table), with the type in lower case matched and the value label whose DataType is VARCHAR applied; without the setting the label table was not found; a global replaced the line of the settings file, and with a fallback that does not exist the summary line named both tables as not found; a fallback without the columns of the predecessor's layout gave the note that names them, `r(labelstatus)` failed and no linked tables. The code of 7992273 is that of 600d792 but for the two lines of the tests.

## 11. Version 1.3.0: the dataset description

### Decisions

On 28 Oct 2026 the maintainer reported that the site's label table, now a table rather than a view, has a new PropertyType, DatasetDescription: the paragraphs of a description of a table, numbered by PropertyCode. Faults reported the same day came from the way the table had been loaded, which the maintainer corrected; nothing in sqldta caused them. Columns that the site's table has beyond the six of the layout are not read and are not recorded here. The maintainer decided:

- The dialog's description shows the data label and then the DatasetDescription paragraph whose PropertyCode is 1; when there is none, the words "No dataset description available."; the dataset notes no longer appear there.
- A load does not apply DatasetDescription rows to the data.

To give the dialog the paragraph without a query of its own, sqldta's label query also fetches the DatasetDescription rows of the table loaded (not of its linked tables), takes them out before the other rows are applied, so that they are not counted, and returns the text of the one whose PropertyCode is the number 1 in `r(description)`. The cast of PropertyType in the label query is widened from 20 to 128 characters.

### What changed

`src/sqldta.ado` (`_sqldta_labels`, a Mata function `_sqldta_desc`, `r(description)`), `src/sqldta_dlg.ado` (the description's text, `r(description)` of `query describe`), the help file (the type, its application and `r(description)`), `docs/setup.md` (the layout), the Distribution-Date (20261028) and the README's version line, `tests/create_fixtures.sql` (five DatasetDescription rows, version 4) and `tests/test_sqldta.do` (tests 164, 165 and 225 changed, test 226 new, `clear mata` 227).

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The change, pushed to `claude/quirky-brown-w7d5xx` | Claude | done |
| 2 | Pull; run `tests/create_fixtures.sql` in SSMS (fixtures version 4); run `tests/test_sqldta.do`; upload the log | maintainer | done: the log at 517b842 (below) |
| 3 | Fix what fails, until a log passes on the head | Claude; maintainer | done: nothing failed |
| 4 | Pull request into `main`, merged with a merge commit; release v1.3.0 | Claude; maintainer | done: merged in pull request #4, 32a11bf; the tag v1.3.0 is on it |

### The log

- 517b842, 28 Oct 2026, through ODBC Driver 13 as the template: the branch and commit lines matched the pushed head; fixtures version 4; 225 passed and 0 failed. The dialog's text for `sqldta_test_main` gave the data label, then paragraph 1 of the description with its double quotes, backquote and dollar sign as stored, then the columns left out, and no dataset notes; through the fallback it was the same; for the types table, which has no paragraph 1, it ended "No dataset description available."; `r(description)` was the text of paragraph 1 through the label table and through the fallback, empty with `labels(none)`, and the counts of applied and skipped rows were unchanged.

## 12. Version 1.3.1: the third pass over the dialog's layout

### Decisions

On 29 Oct 2026 the maintainer asked for a neater dialog, with a screenshot of the layout of the second pass, and approved the proposal the same day with three answers: the dialog is 860 by 600; `labeltable()` moves to the Import tab, into the group of labels and notes; and no read-only preview of `sqlselect()` for now. CLAUDE.md, under Dialog, gives the layout. Stata's dialog language has no multi-line field for typing (the help file of dialog programming, read on 29 Oct 2026: an EDIT is one line, and its width does not limit the text, which scrolls), so the fields for typing are as wide as the dialog rather than taller.

### What changed

`src/sqldta.dlg` (the size, the positions of every control, the label-table field on the Import tab, and new group boxes "Columns to load" and of labels and notes holding the label-table field), `src/sqldta_dlg.ado` (the label-table field named on the Import tab; the description cut at 720 characters, 480 before, and the text of a column at 800, 400 before, in proportion to the areas of their boxes), the help file's paragraphs on the dialog, the Distribution-Date (20261029) and the README's version line. No control was renamed, and no option, tooltip or command changed but the tooltip of the label-table field, which now begins "As schema.table or table".

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The change, pushed to `claude/quirky-brown-w7d5xx` | Claude | done |
| 2 | Pull; in Stata, `do dev`, then `db sqldta`: look at both tabs, choose a table, a column, and copy the command with a label table typed | maintainer | done, 29 Oct 2026: the maintainer was happy with the layout |
| 3 | Adjust the positions and the cut points | Claude; maintainer | not needed |
| 4 | Run `tests/test_sqldta.do` on the head (test 200 checks the dialog's texts); upload the log | maintainer | done: the log at 7be9f62 (below) |
| 5 | Pull request into `main`, merged with a merge commit; release v1.3.1 | Claude; maintainer | done, 29 Oct 2026: merged in pull request #5, 3ad3b3e; the tag v1.3.1 is on it |

### The log

- 7be9f62, 29 Oct 2026, through ODBC Driver 13 as the template: the branch line matched; fixtures version 4; 225 passed and 0 failed, test 200 among them, on the new dialog file. The head of pull request #5 was 4deb92f, which changes only CLAUDE.md and HANDOVER.md, so the code tested is the head's. The log is about 860 lines shorter than that at 517b842 only because Stata's line width was wider, so that fewer lines were wrapped; the same tests and reports ran.

## 13. Version 1.3.2: the dialog closed, or another choice made, while a table is described

### The report and its cause

On 23 Dec 2026 the maintainer reported that a split table with many label rows loads through the dialog, but that `not an array` and `r(4020);` appear in the Results window just before the command of the load, when OK is clicked before the description has been read. Choosing a table queues the helper, which reads the description by running `sqldta if 0` with every label type. OK closes the dialog at once, and its command waits in Stata's queue behind the helper. When the description had been read, the helper went to fill the list of columns of a dialog that no longer existed, and stopped with that error; the load then ran as it should. Nothing was wrong with the load, or with the linked table; a table with few label rows is described so quickly that the dialog is seldom closed in time.

The maintainer's checks the same day agree: Submit, which leaves the dialog open, does not give the message, and OK does; the load begins only when the description has been read; and the dialog's LIST of columns is an array while the dialog is open and nothing once it is closed (section 4.1, item 10).

Reading the code showed a second gap. The dialog's handlers do nothing while the helper runs, so that the helper's own changes do not start it again; a table, schema, database or server that a user chose while a description was read was therefore ignored, and the dialog showed the description and columns of the table chosen before.

### Decisions

The maintainer approved two changes on 23 Dec 2026: the helper stops without a message once the dialog is closed, and a choice made while a table is described is acted on when the description ends. CLAUDE.md, under Dialog, gives the design and the alternative not taken. A third, a faster description, was left for later (section 15).

### What changed

`src/sqldta_dlg.ado` (`_sqldta_dlg_checkopen`, `_sqldta_dlg_changed`, the dispatcher, `_sqldta_dlg_ondescribe` and `_sqldta_dlg_setlist`), the comment at the top of `src/sqldta.dlg`, the help file's paragraphs on the dialog, the Distribution-Date (20261223), the README's version line, and `tests/test_sqldta.do` (test 227 new, `clear mata` 228). The fixtures did not change.

### To try by hand

After `do dev`, with a table that has many label rows, so that its description takes a while:

1. Choose the table and click OK straight away; do the same with Cancel, and with the close icon. Nothing but the load should appear in the Results window.
2. Open the dialog and click Cancel before its lists are filled.
3. Open the dialog and choose nothing: the lists of servers, databases, schemas and tables should fill as before.
4. Choose the table and click Submit straight away: the load runs when the description has been read, and the dialog then shows the description.
5. Choose the table, then another table while the first is being described: the dialog should end with the description and columns of the second. Do the same with another schema and another database.

On 23 Dec 2026 the maintainer tried two of these with a split table that has many label rows. Of 1, OK straight away: the dialog closed, the command ran after a wait, and no error message appeared. Of 5, changing between tables before the description appeared: the maintainer's message is read as reporting no error; it did not say which table the dialog described in the end. The lists filled (3), since tables were chosen from them. Cancel, the close icon, 2, 4, and another schema or database in 5 have not been reported.

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The change, pushed to `claude/amazing-darwin-ewra6v` | Claude | done |
| 2 | The run of section 14, step 2, which covers this version as well; try the dialog by hand (above) | maintainer | the log passed at 0c2387c; the dialog tried in part, 23 Dec 2026 |

The later steps are those of section 14.

## 14. Version 1.4.0: several linked tables, their order and their labels

### The questions

With the report of section 13, on 23 Dec 2026, the maintainer raised two things about split tables and left their design to Claude:

- The main table and a linked table can each have a DatasetDescription row of PropertyCode 1.
- Whether sqldta handles three or four linked tables, and whether Link rows need a number for the order in which the tables are added, because the order of the variables may matter to some users.

### What the code did before

- Any number of linked tables worked: the fixtures' `sqldta_test_main` has two, and tests 36 to 39 join three tables. They came in the order of their names (PropertyText), so that a name ending in 10 came before one ending in 2.
- Only the main table's description was read. When the main table had none, the dialog said that none was available, although a linked table had one.
- When two of the tables had a data label, or a label for the same column, such as the key, the one kept was the last that SQL Server returned. Dataset notes numbered from 1 in two tables were interleaved.

### Decisions

Made by Claude, and accepted by the maintainer on 23 Dec 2026, who asked for the pull request after being told that the dialog would show only the main table's description when both tables have one, unless both were wanted; the design and its reasons are in CLAUDE.md, under Split tables and Labels.

- The PropertyCode of a Link row gives the order, as a number. Without numbers the order is as it was.
- The first table that has a row for a thing gives it: the main table, then the linked tables in order. Notes are applied table by table in that order.
- The description is the main table's; if it has none, the first linked table's that has one, which the dialog introduces with that table's name. `r(desctable)` names the table.
- This is a commit of its own, after that of 1.3.2, so that 1.3.2 could have been released without it; the two are released together.

### What changed

- `src/sqldta.ado`: `_sqldta_meta` (the order of the Link rows, and a link given twice), `_sqldta_labels` (the number of the table of each row, the order in which rows are applied, `r(desctable)`), `_sqldta_desc` and `_sqldta_lblprep`. In the last, a value label that `label define` must set, because its text holds quotes that Mata's route does not take, was applied after every other, so that it replaced a later row for the same code; such a later row now goes through `label define` too.
- `src/sqldta_dlg.ado`: `r(desctable)`, and the words before a linked table's description.
- `tests/create_fixtures.sql`: fixtures version 5. `sqldta_test_ordmain`, linked to `sqldta_test_orda`, `_ordb`, `_ordc` and `_ordd`; the view `sqldta_test_ordview`; their 31 label rows, of which 29 are copied to `sqldta_test_oldlabels`.
- `tests/test_sqldta.do`: tests 228 and 229; test 222 loads `sqldta_test_ordmain` too; test 226 checks `r(desctable)`; `clear mata` is 230.
- The help file, `docs/setup.md`, the comment of `examples/data_properties_view.sql` and the README's version line.

### Checks made without Stata or SQL Server

The Link and label queries were built from the lines of `src/sqldta.ado` by a script that imitates Stata's macros, and they and `tests/create_fixtures.sql` parse without error in Microsoft's T-SQL parser, ScriptDom. The same queries, run in SQLite on the fixture label rows, with the sorting and applying of the ado code rewritten in Python, gave the links, labels, notes, description and counts that tests 228 and 229 expect, the same through both layouts, as test 222 requires, and the counts that the earlier tests expect of the split tables already in the fixtures. These checks are of the queries and of the expected values, not of the Stata code, which the log below tested.

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The change, pushed to `claude/amazing-darwin-ewra6v` | Claude | done |
| 2 | Pull; run `tests/create_fixtures.sql` in SSMS (fixtures version 5); run `tests/test_sqldta.do` in a new Stata window; upload the log | maintainer | done, 23 Dec 2026: the log at 0c2387c (below) |
| 3 | Fix what fails, until a log passes on the head | Claude; maintainer | not needed |
| 4 | Confirm the decisions above, or change them | maintainer | done, 23 Dec 2026 |
| 5 | Pull request into `main`, merged with a merge commit; release v1.4.0 | Claude; maintainer | done, 23 Dec 2026: pull request #6, merged as c20e901; the release v1.4.0 has its tag there |

### The log

- 0c2387c, 23 Dec 2026, through ODBC Driver 13 as the template: the branch and commit lines matched; fixtures version 5; 228 passed and 0 failed. Without a dialog, every action of the helper ended with r(0) and no message (test 227). The five tables gave the links, variables, labels and description expected (tests 228 and 229). `sqlrand()` on a very wide split table is still not tried (section 6).

## 15. Version 1.4.1: a wide table with many label rows

### The question

On 23 Dec 2026, after the release of 1.4.0, the maintainer came back to the third proposal of section 13, a faster description, and asked what it meant and whether it could be addressed. Stata runs one queued command at a time, so a load started with OK or Submit begins only when the description of the table has been read. The description is `sqldta if 0` with every label type, so whatever sqldta itself spends on a table is spent twice: in the description, and in the load.

### The first change, at 76a8f6f: the notes

Notes were the only label rows still applied by a loop that grew with many rows of one kind: Mata put the type, variable, code and text of each in four macros, and the loop then ran over a dozen Stata commands for it. `_sqldta_lblprep` has since set every note in one pass, with the same notes, order and counts. Test 230 compares them with what the commands of 1.4.0 give, on a table made for it, `sqldta_test_notes`, with 10,000 variable notes.

### The log at 76a8f6f, and a profile

The maintainer ran the tests on 23 Dec 2026 (Stata 19 SE, ODBC Driver 13 as the template; the branch and commit lines matched), and Stata's `profiler` on the description of a table of their own.

- 227 passed and 2 failed.
- Test 196, `dlg_describe_time`, r(4012): `profiler clear` stops when nothing has been profiled yet (section 4.1, item 16). A fault of the test, before it could show the time of each program. `capture` now goes before that command.
- Test 230, `notes_many`, r(9): of a note of 70,005 bytes nothing was kept, although it was counted as applied (section 4.1, item 15). The commands of 1.4.0 lose it in the same way, with the message hidden by `capture`, so this is older than the change. sqldta now cuts such a text to the 67,784 bytes that fit, or a few bytes fewer if the cut would fall inside a character.
- The notes: on `sqldta_test_notes`, a load took 0.50 s without labels and 1.03 s with its 10,112 notes, and applying the notes alone with the commands of 1.4.0 took 0.74 s.
- Time of a description: 0.59 s for `sqldta_test_lbl` (22 columns), 2.15 s for `sqldta_test_wide` (1,001 columns), 0.52 s for the types table (31), 0.50 s for the known table (11) and 1.26 s for `sqldta_test_notes` (103). For the table of 1,001 columns the data query alone took 0.11 s, so the time was not in making the variables.
- The profile, of a wide split table with many label rows, showed more of the time in the loops over the columns than in anything else, then in the label step, and less in all the queries together. Its figures are of a site's table and are not recorded here.

### The second change: the lists of columns, and the variable labels

Decided by Claude on that evidence, for the maintainer to confirm: the loops over the columns go to Mata, with the same results, because every load of a wide table gains and nothing that the maintainer decided changes.

- `src/sqldta.ado`: the lists that `_sqldta_columns`, `_sqldta_select` and `_sqldta_convert` made with loops are made by the Mata functions `_sqldta_colprep`, `_sqldta_pick` and `_sqldta_fmtprep`; `_sqldta_sellist` and `_sqldta_joinlist` make the select list and the list of the join; the programs `_sqldta_selectlist`, `_sqldta_colexpr` and `_sqldta_varnames` are gone, and `_sqldta_colexpr` is now a Mata function. The loop that is left in `_sqldta_convert` runs over the string columns to convert alone. In the label step, `st_varlabel()` sets the variable labels that `label variable` is sure to take as they are, and `label values` runs in one frame block (CLAUDE.md, Labels and Column selection).
- `tests/create_fixtures.sql`: fixtures version 7. `sqldta_test_widea` and `sqldta_test_wideb`, a generated table of 2,001 columns split in two, of eleven types, whose values and 13,765 label rows go by rules; `sqldta_test_varlbl`, for variable labels of awkward or long text; their label rows are in `sqldta_test_morelabels`. `sqldta_test_notes` has a second note that is too long, whose cut falls inside a character.
- `tests/test_sqldta.do`: tests 196 and 230 corrected, and 196 describes the wide pair as well; test 231, the variable labels against `label variable`; test 232, every value and label of the wide pair against the rules of the fixtures; `clear mata` is 233.
- The help file (the first 80 characters of a variable label, and the length of a note), `docs/development.md`, and the README's version line. The Distribution-Date is 20261224, because 1.4.0 has 20261223 and `ado update` compares the dates.

### The log at ef9d92f, and a second profile

The maintainer ran the fixtures script, the tests and the profile of the same table again on 23 Dec 2026 (Stata 19 SE, ODBC Driver 13 as the template; the branch and commit lines matched; fixtures version 7).

- 229 passed and 2 failed. Test 196 passed, and showed the time of each program; test 232 passed, with every value and label of the wide pair right.
- Test 230, `notes_many`, r(9): the test cut its own copy of the first long text to 67,784 bytes, the manual's limit, and sqldta to `c(charlen)`, which is one less (section 4.1, item 15). A wrong expectation of the test.
- Test 231, `labels_text`, r(9): the label of x20, which ends in a backquote, had two characters more than the text, and that of x12, which holds `"'`, was refused. Both ways of applying them gave the same, because both used `label variable` (section 4.1, item 19). So this is older than 1.4.1, and the help file's words, that label text is applied exactly as stored, were not true of such a text.
- Time of a description: 1.22 s for `sqldta_test_wide`, against 2.15 s in the log of 76a8f6f; 1.25 s for `sqldta_test_notes`; 3.39 s for the wide pair of 2,001 columns. The types table took 1.03 s against 0.52, and the known table 0.82 against 0.50, which no change to the code explains; compare them in the next log.
- For the wide pair, the profile of test 196 gave 3.00 s in all: 0.98 s in `_sqldta_columns`, 0.85 s in seven queries, 0.44 s in `_sqldta_apply` and 0.27 s in `_sqldta_labels`. A load of the wide pair took 1.87 s without labels and 2.84 s with them (test 232).
- `sqlrand(2)` on the wide pair stopped with r(682) (section 6).
- The profile of the maintainer's table: the time in the loops over the columns was gone, and the whole was shorter, but not as much as Claude had estimated. What was left was, first, the label step, then the queries, then `_sqldta_columns`, then the filling of the dialog's lists. Its figures are of a site's table and are not recorded here.

### The third change: the order of the label rows, and the names of columns

- `_sqldta_labels` put the rows in order with Stata's own `generate`, `egen`, `replace` and `sort`, and `_sqldta_lblprep` then consulted associative arrays several times for every row. `_sqldta_lblprep` now takes the rows as the server returns them, looks a column up once for each run of rows with the same name, orders the rows with one `order()`, and applies them in one pass. Counted by the interpreter below, each value-label row needs 0.2 calls of the `asarray` functions in place of 8.2, and each note none in place of 2.
- Every variable label is set with `st_varlabel()` and nearly every value label with `st_vlmodify()`, whatever its text, which removes the fault that test 231 found (CLAUDE.md, Labels). `_sqldta_plainlabel`, which chose the texts safe for a command, is gone.
- `_sqldta_isvarname` decides a column name in ASCII without a regular expression (section 4.1, item 20). A name in ASCII that ends in a line break is now refused; the pattern let it through.
- `_sqldta_dlg_sentence` looks at the last byte of a note, not its last character.
- Not changed in what users see, but different: the value-label sets are made and attached in the order of the variables, not of their names; and a VariableNote row without a ColumnName, which is skipped, no longer has a say in whether the dataset notes are ordered as numbers or as text.
- `tests/test_sqldta.do`: test 230 takes the length from `c(charlen)` and shows the bytes of each note of `na`; test 231 compares each label with the text as it is stored, and gives the same texts to `st_vlmodify()`. The fixtures are unchanged, at version 7.
- The help file and `docs/setup.md`: the length of a note, and what happens to `sqlrand()` on a split table with long rows.

### The log at 8ffa432, and a third profile

The maintainer ran the tests and the profile of the same table again on 23 Dec 2026 (Stata 19 SE, ODBC Driver 13 as the template; the branch and commit lines matched; fixtures version 7), and wrote that it was looking good and that `sqlrand()` would need to be fixed as well.

- 230 passed and 1 failed: test 231, `labels_text`, r(9). All 27 variable labels were as they are stored. What failed is the end of the test, where the test itself gives the same texts to `st_vlmodify()`: one of the 27 was not read back as it was given (section 4.1, item 21). sqldta sets value labels with the same function, so it would have lost such a label without a message. Before the third change that could happen, in every release, to a text without a line break, `` `" `` or `"'`, such as a single blank; since then, to any text.
- Tests 230 and 232 passed: every note was the same as through the commands of 1.4.0, and every value and label of the wide pair was right.
- Time of a description: 0.72 s for `sqldta_test_wide`, against 1.22 s in the log of ef9d92f and 2.15 s in that of 76a8f6f; 1.01 s for `sqldta_test_notes`, against 1.25 and 1.26 s; 1.59 s for the wide pair, against 3.39 s. The types and known tables took 0.54 s each, about as in the log of 76a8f6f, so it was not the code that slowed them in between.
- For the wide pair, the profile of test 196 gave 1.59 s in all, against 3.00 s: 0.86 s in the queries, 0.20 s in `_sqldta_apply`, 0.12 s in `_sqldta_dlg_describe` and 0.11 s in `_sqldta_columns`. A load of it took 0.83 s without labels and 1.80 s with them, against 1.87 and 2.84 s (test 232).
- `sqlrand(2)` on the wide pair stopped with r(682), as before.
- The profile of the maintainer's table was shorter again. What is left is, first, the queries, then the filling of the dialog's lists, then the label step. Its figures are of a site's table and are not recorded here.

### The fourth change: value labels read back, and random samples of split tables

- `src/sqldta.ado`, value labels: `_sqldta_lblprep` reads the labels of each variable back with `st_vlmap()`, and a row whose text is not there as it was given goes to `label define` (CLAUDE.md, Labels).
- `src/sqldta.ado`, `sqlrand()` on a split table: the sample is drawn before the linked tables are joined to it, with the new program `_sqldta_keyunique` and a second list from `_sqldta_joinlist` (CLAUDE.md, Split tables). A table that is not split is sampled as before.
- `tests/create_fixtures.sql`: fixtures version 8. `sqldta_test_varlbl` has two more columns, `xv` and `xw`, for value labels of the texts of its variable labels. `sqldta_test_rep`, with a key that repeats and is missing in some rows, two linked tables and a view linked to one of them. `sqldta_test_longa`, `sqldta_test_longb` and `sqldta_test_longc`, a table split in three with 500 rows, of which the joined rows of any two are 8,368 bytes long, once in `sqldta_test` without an index and once in `sqldta_alt` with primary keys. `sqldta_test_notes` has a third note that is too long, so that the cut falls inside a character whether `c(charlen)` is odd or even.
- `tests/test_sqldta.do`: tests 38 and 232 compare the rows of a sample with the full load; 231 is for variable labels alone, and the new 233 for value labels; 234 to 236 are for `sqlrand()`; `clear mata` is 237.
- The help file and `docs/setup.md`: `sqlrand()` on a split table, an index on the key of each table, and what to do when SQL Server cannot sort a long row; `docs/development.md`: the new fixtures and tests.

### The log at e591cfa

After running the fixtures script, the maintainer ran the tests on 24 Dec 2026 (Stata 19 SE, ODBC Driver 13 as the template; the branch and commit lines matched; fixtures version 8).

- 235 passed and 0 failed.
- Value labels: all 26 texts of test 233 were as they are stored. The one that `st_vlmodify()` does not keep by itself is a single blank (section 4.1, item 21). Reading the labels back takes no time that shows: `_sqldta_apply` took 0.21 s for the wide pair, against 0.20 s in the log of 8ffa432.
- `sqlrand(2)` on the wide pair, which stopped in the two logs before, loaded two rows in 1.15 s without labels, with the values of the full load in all 2,001 columns; a filter on the second table held (test 232).
- Samples of the table of long rows split in three took from 0.73 to 0.92 s, without an index and with primary keys, and full loads of it from 0.64 to 0.97 s (tests 235 and 236). So the full loads, which were shown only, did not stop (section 6).
- Time of a description: 0.73 s for `sqldta_test_wide`, 0.77 s for `sqldta_test_notes` and 1.67 s for the wide pair, against 0.72, 1.01 and 1.59 s. A load of the wide pair took 1.05 s without labels and 1.35 s with them, against 0.83 and 1.80 s.
- Compared test by test with the log of 8ffa432, nothing else that the tests display differs, except as the new fixtures explain.

With the log, the maintainer wrote that `sqlrand()` seems to work on a linked data set, and asked what a failure would look like. There are two kinds. The load stops with r(682), no data, and the message `Cannot create a row of size ...`; that was the fault, and only a table whose joined rows are longer than 8,094 bytes had it. Or it loads the wrong rows without a message: fewer than asked for, although the table has more; the same row twice; the columns of a linked table empty or those of another row; or the same rows on every run. Tests 38, 232 and 234 to 236 are for the second kind: they check the number of rows, that no row comes twice, and every value of every sampled row, and tests 235 and 236 that two samples differ.

### Not built: a description without the labels of the columns

The dialog could describe a table without the label rows of its columns, and read those the first time that a column is clicked, or a word is typed in Find, for that table. A table chosen on the Import tab and loaded at once would then not wait for them, nor for the data query, whose only use in a description is to make the variables that the labels are put on. It changes the decision of 20 Oct 2026 that a click makes no query (CLAUDE.md, Dialog): the first click on each table would wait instead. It is the maintainer's to decide. On 23 Dec 2026, with the third profile, the maintainer wrote that it was looking good and did not ask for this, so the dialog is as it was.

### Checks made without Stata or SQL Server

What was done before each log, with tools written in Python for the session, which are not in the repository:

- An interpreter of the part of Mata that sqldta uses, made from the manual's entries, ran the new source as it is written. The loops of 76a8f6f, ported to Python by hand, and the new functions gave the same lists for 12,000 random tables, and the same labels, formats, notes and counts for 49,207 random sets of label rows. Of seven faults put into the new source on purpose, six were noticed; the seventh, a label whose 80th character is a blank, depends on what `label variable` does with it, and test 231 has it.
- The wide pair was followed from its column query to its last label, with the values that the statements in `tests/create_fixtures.sql` give: every variable passed the check of test 232, with the counts that it expects, 780 value-label sets, 2,001 variable labels, 200 formats, 10,000 variable notes, 2 dataset notes and none skipped.
- `tests/create_fixtures.sql`, the statements that it builds as text, and the query for the wide pair parse without error in ScriptDom.

For the third change, in the same way:

- The statements that put the rows in order at ef9d92f, ported to Python by hand, followed by its `_sqldta_lblprep`, run as written, and the new `_sqldta_lblprep`, run on the rows in a random order, gave the same labels, formats, notes, counts and description for 53,956 random sets of label rows. With text of any kind, unpaired quotes among it, the new one gave what the rules of the help file give for 29,930 more; 911,600 rows in all. In about half of these the limit of 32,000 bytes was taken as 40, so that rows were left to `label define` for their length.
- The new test of a column name gave the same lists as the loops of 76a8f6f for 12,000 random tables.
- Of sixteen faults put into the new source on purpose, all were noticed.
- The wide pair, with its label rows in a random order, passed the check of test 232 with the same counts as before.
- The new helpers of tests 230 and 231, run on made-up frames, found right labels right and three wrong ones wrong. One of them would have run without end on a variable without notes, and was corrected.

For the fourth change, in the same way:

- The label step was run as written with a `st_vlmodify()` that keeps every text, none, or all but texts of one kind, such as blanks or those with a `$`. It gave the same labels, formats, notes and counts as before or, for text of any kind, as the rules of the help file, for about 690,000 random label rows; in 360,000 of them the limit of 32,000 bytes was taken as 40, so that rows were left to `label define` for their length as well.
- The queries that the source builds for `sqlrand()` were run in SQLite on random tables, with TOP and APPLY written in SQLite's way: one to three linked tables, keys that name each row, repeat or are missing, with and without a filter. Each of about 29,000 samples had the right number of rows, all of them rows of the query without `sqlrand()`, and the same columns in the same order. 125 of the queries, run 1,500 times each, drew every row about equally often.
- The queries of `sqlrand()`, `tests/create_fixtures.sql` and the statements that it builds as text parse without error in ScriptDom, by the syntax of SQL Server 2012, 2016 and 2022.
- The numbers that tests 38, 234 and 235 expect are those that the same queries give in SQLite on the values of the fixtures.
- Of 26 faults put into the new source on purpose, 25 were noticed. The last applied the filter again to rows that meet it already, which changes nothing.

SQLite has no work tables with a limit on the length of a row, so no check here could show that SQL Server no longer stops on long rows; tests 232, 235 and 236 did (log of e591cfa).

These checks show that the new code says the same as the old, as far as the manual describes the functions; section 4.1, items 15 and 21, are cases where it did not.

### To see where the time goes for one table

On a table that is slow to describe, from the root of the clone, in a new Stata window:

```stata
do dev
profiler on
db sqldta
```

Choose the table and wait for its description, then:

```stata
profiler off
profiler report
```

The report lists the programs that ran, how often, and the seconds spent in each. For a site's table it is for the conversation only, and its figures are not recorded here (CLAUDE.md, hard constraint 3).

### Steps

| # | Step | Who | State |
|---|---|---|---|
| 1 | The first change, pushed to `claude/amazing-darwin-ewra6v`, which was started again from `main` after pull request #6 was merged | Claude | done |
| 2 | Fixtures version 6, the tests and the profile | maintainer | done, 23 Dec 2026: the log at 76a8f6f and the profile (above) |
| 3 | The two failures, and the second change, pushed to the same branch | Claude | done |
| 4 | Fixtures version 7, the tests and the profile again | maintainer | done, 23 Dec 2026: the log at ef9d92f and the second profile (above) |
| 5 | The two failures, and the third change, pushed to the same branch | Claude | done |
| 6 | The tests, with the fixtures at version 7, and the profile again | maintainer | done, 23 Dec 2026: the log at 8ffa432 and the third profile (above) |
| 7 | Whether the dialog should read the labels of the columns later, and whether `sqlrand()` should draw its sample before the join | maintainer | 23 Dec 2026: the second is to be done; the first was not asked for |
| 8 | The failure of test 231, and the fourth change, pushed to the same branch | Claude | done |
| 9 | Pull; run `tests/create_fixtures.sql` in SSMS, because the fixtures are now version 8; run `tests/test_sqldta.do` in a new Stata window; upload the log. In it, look at what `st_vlmodify()` and `label define` do not keep in test 233, the samples and times of tests 232 and 234 to 236, and whether the full loads of tests 235 and 236 stop | maintainer; Claude | done, 24 Dec 2026: the log at e591cfa (above) |
| 10 | Try `sqlrand()` on a split table of your own with long rows, after `do dev` | maintainer | done, 24 Dec 2026: it seems to work on a linked data set; what a failure would look like is above |
| 11 | Pull request into `main` | Claude | done, 24 Dec 2026, at the maintainer's request: #7 |
| 12 | Merge it with a merge commit; release v1.4.1, with its tag on `main`; `adoupdate sqldta, update` in Stata | maintainer | to do |
