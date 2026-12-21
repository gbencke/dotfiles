# Authoring reference

## Preamble

| Command | Handbook | Field guide |
|---|---|---|
| `\documentclass` | `{handbook}` | `[red]{fieldguide}`, or `blue`, `green` |
| `\title{A\\B}` | yes | yes; wrap the key phrase in `\highlight{...}` |
| `\shorttitle{...}` | required | required |
| `\byline{...}` | yes | optional |
| `\subtitle{...}`, `\audience{...}` | yes | no |

`\shorttitle` feeds the running head and the PDF metadata. Use the source author
in `\byline` only as "Based on ...", never as if they wrote the summary.

## Body

| Command | Style | Use |
|---|---|---|
| `\cover{tikzpicture}` | handbook | Cover with a hero drawing and automatic contents |
| `\topic{eyebrow}{Title}` | handbook | New page. The title can be a question |
| `\heading{...}` | handbook | Subheading inside a topic |
| `\takeaway{...}` | handbook | Closing italic line: a limit, a trap, a consequence |
| `\sources{[1] [2]}` | handbook | Last command of each topic; sits at the page foot |
| `\maketitle` | field guide | Title block |
| `\begin{lead}{M}ost ...\end{lead}` | field guide | Opening with a drop cap; first paragraph needs 3+ lines |
| `\topic{Title}` | field guide | New section |
| `\fieldrule{...}` | field guide | One instruction the reader can act on |
| `\begin{drawing}[caption]` | both | Any TikZ picture or image |
| `\begin{steps} \item` | both | Numbered steps |
| `\code{some_name/path}` | both | Identifiers; no escaping needed. Not inside headings or drawings |
| `\sourcespage` + `sourcelist` | both | Numbered sources at the end |

In a field guide, cite inline as `[1]` where a fact needs it.

Escape `% & # $ _ { }` in text. Write `--` for ranges. Use `\,` before units.

## Widths

| | Text width |
|---|---|
| Handbook | 176 mm |
| Field guide column | 85 mm |

A wider drawing is shrunk to fit and reported. Redraw it: shrinking makes labels
too small to read.

## Tables

Use `booktabs` rules and no vertical lines. In a field guide, use at most three
short columns, with `tabularx` for text that must wrap:

```latex
\begin{center}\small
\begin{tabularx}{\linewidth}{@{}lX@{}}
\toprule \textbf{Signal} & \textbf{Response}\\\midrule
No progress & Change the method\\\bottomrule
\end{tabularx}\end{center}
```

## Drawing styles

`box`, `softbox`, `strongbox`, `hotbox` for nodes. `flow`, `hotflow` for arrows.
`hatch` for shaded areas. `note` for labels, `onfill` for labels over shading.
Colours: `ink`, `quiet`, `accent`, `soft`, `strong`. In a handbook, `accent` is
black: show emphasis with `strongbox`.

Put every picture below inside `\begin{drawing}...\end{drawing}`.

### Chain

```latex
\begin{tikzpicture}[node distance=6mm]
  \node[box] (a) {Late for work};
  \node[box, below=of a] (b) {Leaves late};
  \node[hotbox, below=of b] (c) {Keys have no place};
  \draw[flow] (a) -- node[note, right] {why?} (b);
  \draw[flow] (b) -- node[note, right] {why?} (c);
\end{tikzpicture}
```

### Loop

```latex
\begin{tikzpicture}
  \foreach \a/\t in {90/Savings, -30/Interest, 210/Larger sum}
    \node[note] at (\a:1.5) {\t};
  \foreach \a in {60, -60, 180}
    \draw[hotflow] (\a:1.5) arc[start angle=\a, delta angle=-60, radius=1.5];
\end{tikzpicture}
```

### Curve against a limit

```latex
\begin{tikzpicture}
  \draw[flow] (0,0) -- (5.6,0) node[note, below left] {Time};
  \draw[flow] (0,0) -- (0,3);
  \draw[draw=accent, dashed] (0,2.5) node[note, above right=0pt and 4pt] {Limit} -- (5.2,2.5);
  \draw (0.1,0.1) .. controls (2.2,0.2) and (2,2.35) .. (5.2,2.4);
\end{tikzpicture}
```

### Bars to scale

```latex
\begin{tikzpicture}[y=0.6mm]
  \foreach \v/\t [count=\i] in {40/Prep, 15/Grill, 40/Serve} {
    \draw[fill=soft] (\i*1.4,0) rectangle ++(0.9,\v);
    \node[note, above] at (\i*1.4+0.45,\v) {\v};
    \node[note, below] at (\i*1.4+0.45,0) {\t};}
\end{tikzpicture}
```

### Share of a whole

```latex
\begin{tikzpicture}[x=9mm]
  \draw[fill=soft]   (0,0) rectangle node {1/8} (1,0.7);
  \draw[fill=strong] (1,0) rectangle node {7/8} (8,0.7);
\end{tikzpicture}
```

### Grid

```latex
\begin{tikzpicture}[x=7mm, y=-7mm]
  \foreach \r in {0,...,3} \foreach \c in {0,...,3} {
    \ifnum\c>\r \draw[draw=white, fill=soft] (\c,\r) rectangle ++(1,1);
    \else \draw[draw=white, fill=ink!75] (\c,\r) rectangle ++(1,1);\fi}
\end{tikzpicture}
```
