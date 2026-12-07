# Charts (matplotlib-style, in CAP)

Calls add to the current figure; the window opens on `show()` — or automatically
when `main` returns if a figure is still pending. Window controls: drag the title
bar, resize from any edge, maximise (button or double-click), minimise, close.

## Series  `kind(y)`, `kind(x, y)`, `kind(y, "label")`, `kind(x, y, "label")`

| call | chart |
|------|-------|
| `bars` / `bar` | vertical bars; several series are grouped |
| `barh` | horizontal bars |
| `line` / `plot` | polyline; `x` optional (defaults to the index) |
| `area` | filled area under the line |
| `scatter` | markers |
| `step` | step line (matplotlib `where='pre'`) |
| `stem` | lollipop from the zero line |
| `hist` / `histogram` | 10 shared bins; several series overlay with transparency |
| `pie`, `donut` | first series only; slice names come from `legend([...])` |
| `box` / `boxplot` | one box per series (quartiles, 1.5 IQR whiskers, outlier rings) |

Values may be ints or floats, up to 1024 points per series and 16 series per figure.

## Figure functions

| call | effect |
|------|--------|
| `title(s)`, `xlabel(s)`, `ylabel(s)` | text |
| `legend()` | legend from series labels; `legend(["a", "b"])` sets names explicitly (needed for pie/donut) |
| `grid(0)` / `grid(1)` | grid off / on (default on) |
| `xlim(lo, hi)`, `ylim(lo, hi)` | axis limits |
| `xticks(["Jan", "Feb"])` | category labels for bars, barh (on the category axis) and box |
| `figsize(w, h)` | figure size in pixels (default 640x420) |
| `show()` | open the window now |
| `clf()` | discard the current figure |
| `savefig("file.png")` | render off-screen and write a PNG; works without a display |

Axes get 1-2-2.5-5 "nice" tick values with as many decimals as needed. The legend
moves to the corner with the least data under it and is dropped when the plot is tiny.

## Limits and known issues

- Linux x86-64 on Wayland. The X11 fallback opens an empty window; ARM64 draws
  every chart call as plain bars and ignores the figure functions.
- Not implemented: subplots, log scales, error bars, per-series colours/markers,
  text/annotations, 2-D data (heatmaps, contours), seaborn statistical plots.
- String literals that start with a digit ("2023") are read as integers by the
  existing lexer/parser, so such labels do not work; write "Y2023" or " 2023".
- `print` of a list containing floats shows raw bits (existing behaviour).
