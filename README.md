# iPhoto Admin

A read-only macOS app for listing the original files in an iPhoto library and
their sizes. Click **Item** or **Size** to sort; click again to reverse the order.
Click a row to preview its original file in the resizable pane on the right.
Photos, videos, and other supported formats use macOS Quick Look; videos have
playback controls and do not play automatically.

## Run

Building requires Swift 6.0 or later, included with Xcode 16 or later and its
Command Line Tools. The app runs on macOS 12 or later. To launch it, run:

```sh
swift run
```

This opens the app window and adds it to the Dock. The terminal remains occupied
while the app is running; quit the app with Command-Q to return to the prompt.

Click **Choose iPhoto Library…** and select your iPhoto library (usually in
Pictures). The app scans its `Masters` folder, or `Originals` in older libraries,
and shows paths relative to that folder. Sizes are the logical sizes of the
original files. **Total originals** shows their combined size; edits, thumbnails,
and other library overhead are not included.
All non-hidden regular files in that folder are listed.

This app reads legacy iPhoto libraries, not the current Photos app's library
format or iCloud-only assets. It never changes the selected library.

## Test

The tests use Swift Testing, included with the tools above. Full Xcode is not
required. Run:

```sh
./scripts/test.sh
```

With Command Line Tools selected, the script supplies framework and runtime
search paths that some releases omit. With full Xcode selected, it runs
`swift test` directly. Additional arguments, such as `--filter`, are passed through.
