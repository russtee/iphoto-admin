# iPhoto Admin

A read-only macOS app for listing the original files in an iPhoto library and
their sizes. Click **Item** or **Size** to sort; click again to reverse the order.

## Run

On macOS 12 or later, install Xcode or the Swift command-line tools, then run:

```sh
swift run
```

Click **Choose iPhoto Library…** and select your iPhoto library (usually in
Pictures). The app scans its `Masters` folder, or `Originals` in older libraries,
and shows paths relative to that folder. Sizes are the logical sizes of the
original files; edits, thumbnails, and other library overhead are not included.
All non-hidden regular files in that folder are listed.

This app reads legacy iPhoto libraries, not the current Photos app's library
format or iCloud-only assets. It never changes the selected library.
