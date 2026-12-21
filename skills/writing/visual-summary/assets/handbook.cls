% Handbook style: cover, then one topic per page. Single column, greyscale,
% Latin Modern. For technical material with formulas, tables and data shapes.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{handbook}[2026/12/21 Visual summary: handbook]
\LoadClass[11pt]{article}
\RequirePackage{visual-summary}
\geometry{left=17mm,right=17mm,top=20mm,bottom=24mm,headheight=0pt,headsep=0pt,footskip=12mm}
\setlength\parindent{0pt}
\setlength\parskip{6pt plus 2pt minus 1pt}
\raggedbottom

\pagestyle{fancy}\fancyhf{}
\renewcommand\headrulewidth{0pt}
\renewcommand\footrulewidth{0.4pt}
\fancyfoot[L]{\footnotesize\color{quiet}\vs@shorttitle}
\fancyfoot[C]{\footnotesize\color{quiet}\vs@byline}
\fancyfoot[R]{\footnotesize\color{quiet}\thepage}

\newcommand\hb@subtitle{}\newcommand\subtitle[1]{\gdef\hb@subtitle{#1}}
\newcommand\hb@audience{}\newcommand\audience[1]{\gdef\hb@audience{#1}}

% One line of the cover contents list. Page numbers are left out on purpose.
\newcommand\l@topic[2]{\noindent #1\par}
\newcommand\tocentry[2]{\makebox[2.6em][l]{\color{quiet}#1}#2}
\newcommand\toclevel@topic{1}
\pdfstringdefDisableCommands{\def\tocentry#1#2{#1 #2}}

% \cover{hero drawing}
\newcommand\cover[1]{%
  \begin{titlepage}\centering
  {\fontsize{40}{44}\selectfont\bfseries\@title\par}
  \vspace{4mm}\rule{0.8\linewidth}{0.5pt}\par\vspace{2mm}
  {\Large\hb@subtitle\par}\vspace{2mm}{\small\color{quiet}\vs@byline\par}
  \vfill #1\par\vfill
  \rule[0.6ex]{0.22\linewidth}{0.4pt}\quad{\Large Inside this handbook}\quad
  \rule[0.6ex]{0.22\linewidth}{0.4pt}\par\vspace{3mm}
  \begin{minipage}{0.62\linewidth}\setlength\parskip{2.5pt}\@starttoc{toc}\end{minipage}\par
  \vspace{5mm}\rule{\linewidth}{0.4pt}\par\vspace{1mm}
  {\footnotesize\color{quiet}\addfontfeatures{LetterSpace=8}\hb@audience\par}
  \end{titlepage}\setcounter{page}{2}}

% ---- One topic per page, enforced ----------------------------------------
\newcounter{topic}
\newcommand\hb@start{0}
\newcommand\hb@close{\clearpage
  \ifnum\hb@start>0 \ifnum\numexpr\value{page}-\hb@start\relax>1
    \ClassWarning{handbook}{Topic \thetopic\space runs past one page}\fi\fi}
\AtEndDocument{\hb@close}

\newcommand\hb@head[2]{%
  {\small\color{quiet}\MakeUppercase{#1}\par}\vspace{1mm}%
  {\LARGE\bfseries\raggedright #2\par}\vspace{-1mm}%
  {\color{quiet}\rule{\linewidth}{0.3pt}}\par\vspace{1mm}}

% \topic{eyebrow}{Title}
\newcommand\topic[2]{\hb@close\xdef\hb@start{\arabic{page}}\refstepcounter{topic}%
  \addcontentsline{toc}{topic}{\protect\tocentry{\ifnum\value{topic}<10 0\fi\thetopic}{#2}}%
  \hb@head{\thetopic\ \ -\ \ #1}{#2}}

\newcommand\heading[1]{\par\addvspace{12pt plus 4pt}{\large\bfseries\raggedright #1\par}\nobreak\vspace{-2pt}}
\newcommand\takeaway[1]{\par\addvspace{12pt plus 4pt}{\itshape #1\par}}
\newcommand\sources[1]{\par\vfill{\footnotesize\color{quiet}Sources\ \ #1\par}}
% Closing page. The source list may run to several pages.
\newcommand\sourcespage{\hb@close\gdef\hb@start{0}\hb@head{Sources}{Where this comes from}}
