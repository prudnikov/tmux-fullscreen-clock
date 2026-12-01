// Prints 1 when the current macOS Space is a full screen app, otherwise 0.
// A full screen app gets its own Space, and macOS never shows the desktop there,
// so we check whether Finder's desktop window is on screen.
// It only reads window positions, so it needs no special permissions.
ObjC.import('CoreGraphics');

const ON_SCREEN_WINDOWS_ONLY = 1;
const NO_RELATIVE_WINDOW = 0;
const DESKTOP_WINDOW_LAYER = -2147483603;

function run() {
  const windowInfoRef = $.CGWindowListCopyWindowInfo(ON_SCREEN_WINDOWS_ONLY, NO_RELATIVE_WINDOW);
  const windows = ObjC.deepUnwrap(ObjC.castRefToObject(windowInfoRef));
  const desktopIsVisible = windows.some(window =>
    window.kCGWindowOwnerName === 'Finder' &&
    window.kCGWindowLayer === DESKTOP_WINDOW_LAYER
  );
  return desktopIsVisible ? '0' : '1';
}
