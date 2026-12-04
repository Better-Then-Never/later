# Loading states

Source: Figma file rDjGzKKbcqpnzJHCBqXTJv, page "7 · Loading states" (7031:683), board "Loaders" (7038:817).
Built in `lib/shared/loading/later_loading.dart` (3 Dec 2026). Every new screen uses these; no
`CircularProgressIndicator` or bare grey boxes for loading.

## When to show what (the owner's rules)

1. **Under 300 ms: show nothing.** A flash of a loader feels slower than a short wait.
   `LaterLoader`, `SkeletonShimmer` and `LoadingDelay` hold back 300 ms (`kLoaderDelay`), keeping their size.
2. **Content with a known shape (profile, lists, chats): skeletons in that shape**, never a loader in the
   middle of the page. `Skeleton` blocks inside one `SkeletonShimmer` (a light band sweeping left to right,
   1.2 s, repeating; still when motion is reduced). Ready-made shapes: `SkeletonRowsCard`, `SkeletonCardV2`,
   `UserRowSkeleton`, `CapsuleListSkeleton`, `ChatSkeleton`, `CommentsSkeleton`, `PassportSkeleton`.
3. **Unknown shape, or the app starting: the Later loader at 96 dp, centred** (`LaterPageLoader`,
   `LaterLoader(size: LaterLoaderSize.screen)`); 48 dp for a section, 28 dp for pull to refresh or a
   "loading more" row.
4. **Inside a button: the three Later dots** (`LoaderDots`) in the button's text colour (brand blue/yellow/green
   when no colour); the button keeps its size and stays disabled (`PillV2(busy: true)` does this).
5. **Pull to refresh: the loader at 28 dp in a white disc under the header** (`LaterRefresh`). Owner, 3 Dec:
   the pull moves the list down and the disc grows in the gap; let go past 56 dp and the list rests 64 dp
   down while it loads; when done the loader turns into a green check (pops in), then the list slides back up
   and the disc shrinks away. Clamping scroll on every platform under it.
6. **Photos: the card's shape in surface-muted with a faint camera and the shimmer; the photo fades in over
   150 ms; failed: the same with "Tap to retry"** (`LaterPhoto`, `PhotoWaiting`, `PhotoFailed`;
   `AppNetworkImage` and `NetworkPicture` use them).
7. **After 8 s: one line saying what is slow and a Try again pill** (`LaterPageLoader(onRetry:)`,
   `kLoaderSlowAfter`).

Determinate progress (camera loop ring, locked-capsule wait bar, achievement bars) is not loading and keeps
its own look.

## Tests

`flutter test` cannot `pumpAndSettle` while a skeleton is up (the shimmer repeats): pump a fixed time.
