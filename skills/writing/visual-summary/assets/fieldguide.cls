% Field-guide style: magazine page, two columns, one accent colour, one line
% drawing and one rule per section. For concepts, decisions and ways of working.
% Options: red (default), blue, green.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{fieldguide}[2026/12/21 Visual summary: field guide]
\newcommand\fg@accent{B3261E}\newcommand\fg@soft{F6E7E5}
\DeclareOption{red}{}
\DeclareOption{blue}{\renewcommand\fg@accent{1F3F77}\renewcommand\fg@soft{E6EBF4}}
\DeclareOption{green}{\renewcommand\fg@accent{1E6345}\renewcommand\fg@soft{E3EFE8}}
\ProcessOptions\relax
\LoadClass[11pt,twocolumn]{article}
\RequirePackage{visual-summary}
\definecolor{accent}{HTML}{\fg@accent}
\definecolor{soft}{HTML}{\fg@soft}
\colorlet{strong}{accent!35}
\geometry{left=15mm,right=15mm,top=23mm,bottom=14mm,headheight=12pt,headsep=6mm}
\setlength\columnsep{10mm}\setlength\columnseprule{0.4pt}
\setlength\parindent{1.2em}\setlength\parskip{0pt plus 1pt}
\linespread{1.08}\selectfont
\setlength\emergencystretch{2em}
\clubpenalty=10000 \widowpenalty=10000

% First installed serif wins; Latin Modern is the last resort.
\newcommand\fg@try[1]{\ifx\fg@font\@empty\IfFontExistsTF{#1}{\def\fg@font{#1}}{}\fi}
\let\fg@font\@empty
\fg@try{EB Garamond}\fg@try{Baskerville}\fg@try{Libre Baskerville}
\fg@try{TeX Gyre Pagella}\fg@try{Palatino}
\ifx\fg@font\@empty\else\setmainfont{\fg@font}[Ligatures=TeX]\fi

\pagestyle{fancy}\fancyhf{}
\renewcommand\headrulewidth{0pt}
\fancyhead[L]{\scriptsize\vs@track{\vs@shorttitle}}
\fancyhead[R]{\scriptsize\thepage}
\fancypagestyle{fg@first}{\fancyhf{}}

% Accent-coloured italic, for the key phrase of the title.
\newcommand\highlight[1]{{\color{accent}\itshape #1}}

\renewcommand\maketitle{\twocolumn[{%
  \vspace*{-12mm}\rule{\linewidth}{1.6pt}\par\vspace{5mm}
  {\centering\fontsize{33}{38}\selectfont\@title\par}
  \ifx\vs@byline\@empty\else\vspace{3mm}{\centering\small\color{quiet}\vs@byline\par}\fi
  \vspace{4mm}\rule{\linewidth}{0.4pt}\par\vspace{6mm}}]\thispagestyle{fg@first}}

% \begin{lead}{M}ost problems ... \end{lead}: opening text with a drop cap.
\newsavebox\fg@cap
\newenvironment{lead}[1]{\large\setlength\parindent{0pt}\setlength\parskip{5pt}%
  \sbox\fg@cap{\fontsize{50}{50}\selectfont #1\kern4pt}%
  \noindent\hangindent=\wd\fg@cap \hangafter=-3
  \makebox[0pt][r]{\raisebox{-2\baselineskip}[0pt][0pt]{\usebox\fg@cap}}\ignorespaces
}{\par}

\newcounter{topic}
% \topic{Title}
\newcommand\topic[1]{\par\addvspace{16pt plus 8pt minus 4pt}\refstepcounter{topic}%
  \pdfbookmark[1]{#1}{topic\thetopic}%
  {\noindent\scriptsize\color{accent}\vs@track{Section \ifnum\value{topic}<10 0\fi\thetopic}\par}%
  \nobreak\vspace{2pt}{\noindent\Large\bfseries\raggedright #1\par}\nobreak\vspace{3pt}%
  \@afterindentfalse\@afterheading}

% \fieldrule{One instruction the reader can act on.}
\newcommand\fieldrule[1]{\par\addvspace{9pt plus 5pt minus 2pt}%
  \noindent\begin{minipage}{\linewidth}\centering
  {\color{quiet}\rule{\linewidth}{0.4pt}}\par\vspace{2pt}
  {\scriptsize\color{accent}\vs@track{Rule}\par}\vspace{1pt}{\itshape #1\par}
  \vspace{1pt}{\color{quiet}\rule{\linewidth}{0.4pt}}
  \end{minipage}\par\addvspace{9pt plus 5pt minus 2pt}}

\newcommand\sourcespage{\par\addvspace{16pt plus 8pt minus 4pt}%
  {\noindent\Large\bfseries Sources\par}\nobreak}
