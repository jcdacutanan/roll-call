# Roll call

Attendance for companies, schools, churches, clubs and events. An installable web app that works offline.

There are no accounts and no server. Attendance stays on the device until you choose **Finish and export**, which downloads a CSV and then lets you clear the device. Two devices do not share records.

- `src/` source, joined into one page by `build.sh`
- `build-pwa.sh` writes the installable app to `docs/`, which GitHub Pages serves
- `lib/` third-party QR libraries, with their licenses
