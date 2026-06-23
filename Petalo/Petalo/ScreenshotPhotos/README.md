# ScreenshotPhotos — demo timeline photos for App Store screenshots

Drop your **front-angle** recovery photos here to pre-populate the
Timeline / Compare / Scrubber feature for App Store screenshots — no need to
walk the camera flow.

## Naming

Name each file `tl-<angle>-<week>.<ext>`:

- `<angle>` — one of `front`, `hairline`, `part`, `crown` (defaults to
  `front` if omitted).
- `<week>` — the recovery week the photo represents. It's both the sort
  order (within an angle) and the on-screen week.

```
tl-front-16.jpg                          # single "current" front shot
tl-hairline-01.png   tl-hairline-16.png  # scalp before → after
```

- Photos are grouped by angle. Within each angle the newest week is anchored
  to "today" and earlier weeks are back-dated one week per step, so Compare
  shows a believable "week 1 → week 16" arc.
- Use a wide spread (1 → 16) for a dramatic before/after, or a tight one
  (1 → 6) for a subtler change.
- Accepted formats: **JPG, JPEG, PNG, HEIC/HEIF**.
- **Same person across weeks within an angle** reads best — a before/after of
  two different people will look off.

### Currently loaded

_None._ The test photos were removed ahead of an App Store submission so no
demo imagery ships in the release binary. Drop `tl-*` files back in here when
you next need to stage screenshots.

## How to load them into the app

1. Add your `tl-*` photos to this folder.
2. Run a **Debug** build with the `-PetaloSkipToTabs` launch argument
   (Scheme → Run → Arguments), which boots straight into the tabs and seeds
   the timeline.
3. Open the Timeline tab → Compare / Scrub to capture screenshots.

If this folder has no `tl-*` images, the app falls back to the synthetic
"PETALO PLACEHOLDER" photos instead.

## ⚠️ Before releasing

These are demo assets. **Delete the photos from this folder before archiving
for the App Store**, otherwise they ship as dead weight in the production
binary. (The loading code is already `#if DEBUG`, so they never display to
real users — but the image bytes would still be bundled.)
