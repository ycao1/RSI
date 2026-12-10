%%% ===================================================================
%%%  Frogs.cls --- a frog-themed class for problem sets and write-ups
%%% ===================================================================
%%%
%%%  Quick start
%%%  -----------
%%%      \documentclass{Frogs}
%%%      \frogset{
%%%          title   = Qualifying Quiz,
%%%          author  = Timothy Chen,
%%%          other   = Math Beyond Limits Poland 2026,
%%%          head    = MBL Poland 2026 Qualifying Quiz,
%%%          font    = inria,
%%%      }
%%%      \begin{document}
%%%          \style{Olympic}
%%%          \Load{1, 3, 4}
%%%      \end{document}
%%%
%%%  Class options
%%%  -------------
%%%      titled / untitled      full frog title page, or a one-line header
%%%      frogged / unfrogged    frogs as section numbers, QED marks, ornaments
%%%      colored / uncolored    full palette, or a greyscale print palette
%%%      bolded / unbolded      \mathbold means \mathbf, or \mathbb
%%%      commented / uncommented   user-facing toggles for draft material
%%%      ...anything else is passed on to `report'.
%%%
%%%  A note on load order
%%%  --------------------
%%%  The package loads below are deliberately interleaved with the code that
%%%  depends on them, and a few of them are order-sensitive:
%%%      * xcolor must precede tikz, or pgf loads it itself without `table';
%%%      * cleveref and theoremref must follow amsmath and hyperref;
%%%      * titletoc, then fncychap, then titlesec -- fncychap's \DOCH is
%%%        patched below, and titlesec must have the last word on \section.
%%%  Please keep that skeleton if you rearrange things.
%%% ===================================================================

\NeedsTeXFormat{LaTeX2e}[2020/10/01]
\ProvidesClass{Frogs}[2026/09/13 v2.0 A LaTeX template intended for studies of frog theory.]

\RequirePackage{etoolbox}

%%% -------------------------------------------------------------------
%%% 1. Class options
%%% -------------------------------------------------------------------

% Declare a boolean class option and its antonym in one go:
%     \frog@togglepair{frogged}{unfrogged}{true}
% gives \iftoggle{frogged}{..}{..} plus both option spellings.
\NewDocumentCommand{\frog@togglepair}{mmm}{%
    \newtoggle{#1}\settoggle{#1}{#3}%
    \DeclareOption{#1}{\toggletrue{#1}}%
    \DeclareOption{#2}{\togglefalse{#1}}%
}

\frog@togglepair{titled}{untitled}{false}
\frog@togglepair{frogged}{unfrogged}{false}
\frog@togglepair{colored}{uncolored}{true}

% `commented' drives three toggles at once.  None of them is used by the
% class itself -- they are here for your own draft-only material, e.g.
%     \iftoggle{commented}{\todo{tighten this}}{}
\newtoggle{commented}\newtoggle{markered}\newtoggle{linked}
\DeclareOption{commented}{\toggletrue{commented}\toggletrue{markered}\toggletrue{linked}}
\DeclareOption{uncommented}{\togglefalse{commented}\togglefalse{markered}\togglefalse{linked}}
\ExecuteOptions{uncommented}

\newcommand{\mathbold}{\mathbb}
\DeclareOption{bolded}{\renewcommand{\mathbold}{\mathbf}}
\DeclareOption{unbolded}{\renewcommand{\mathbold}{\mathbb}}

\DeclareOption*{\PassOptionsToClass{\CurrentOption}{report}}
\ProcessOptions\relax

\LoadClass{report}

%%% -------------------------------------------------------------------
%%% 2. Page geometry
%%% -------------------------------------------------------------------

% The original called geometry with tmargin/rmargin/lmargin *before*
% margin=0.85in, so those three were silently overwritten; these are the
% values that actually took effect.
\RequirePackage[margin=0.85in, bmargin=3cm, footskip=.2in]{geometry}
\setlength{\headheight}{36pt}

\setlength{\parskip}{1em}
\setlength{\parindent}{0pt}

\RequirePackage{hyperref}
\RequirePackage{bookmark}

\RequirePackage{caption}
\captionsetup[figure]{labelfont=bf}

\RequirePackage{fancyhdr}
\pagestyle{fancy}

%%% -------------------------------------------------------------------
%%% 3. Mathematical goody bag
%%% -------------------------------------------------------------------

\RequirePackage[T1]{fontenc}
\RequirePackage{lmodern}

\RequirePackage{amsmath, amsfonts, amsthm, amssymb, mathtools}
% \RequirePackage{upgreek, dsfont, mathdots, esint, xfrac, steinmetz, derivative}
\RequirePackage[varbb]{newpxmath}
\RequirePackage[makeroom]{cancel}
\RequirePackage{cleveref}
\RequirePackage{theoremref}

\DeclareMathOperator{\ord}{ord}

%%% -------------------------------------------------------------------
%%% 4. Graphics, tables and other helpful packages
%%% -------------------------------------------------------------------

% xcolor goes first: pgf will load it unprompted (and without `table')
% otherwise, and `table' brings colortbl along with it.
\RequirePackage[table]{xcolor}
\RequirePackage{tikz}
\usetikzlibrary{calc, shadows.blur, 3d}
% \usetikzlibrary{arrows, shapes, perspective, matrix}
% \RequirePackage{pgfplots}\pgfplotsset{compat=1.18}

\RequirePackage{enumitem}

\RequirePackage{pbox}
\RequirePackage{varwidth}
\RequirePackage{adjustbox}

\RequirePackage{float}
\RequirePackage{booktabs}
\RequirePackage{multicol, multirow}
\RequirePackage{array}
\RequirePackage{tabularx}

\RequirePackage{graphicx}

%%% -------------------------------------------------------------------
%%% 5. Parameters and the \frogset interface
%%% -------------------------------------------------------------------

% \NewFrogParameter[<default>]{<name>} creates three things at once:
%     \@<name>            the stored value, for use in class code
%     \<name>{<value>}    a setter, as in \head{...}
%     \frogset{<name> = <value>}
\NewDocumentCommand{\NewFrogParameter}{O{}m}{%
    \csdef{@#2}{#1}%
    \csdef{#2}##1{\csgdef{@#2}{##1}}%
    \pgfqkeys{/frogs}{#2/.code={\csuse{#2}{##1}}}%
}

% Retained so that older documents keep working.
\let\DeclareMacroOption\NewFrogParameter

\NewDocumentCommand{\frogset}{m}{\pgfqkeys{/frogs}{#1}}

\NewFrogParameter{head}                   % running head, top left
\NewFrogParameter{other}                  % subtitle on the title page
\NewFrogParameter[Problem]{style}         % "Olympic" in "Olympic #8."
\NewFrogParameter[Problem]{segmentname}   % "Problem" in "Problem 8."
\NewFrogParameter{frogenvironment}        % current box name, for \cref
\NewFrogParameter[-1]{questionpart}       % current part label, e.g. (a)
\NewFrogParameter[Problems/]{problemdir}  % where \Load looks
\NewFrogParameter[./Images/]{imagedir}      % where \graphicspath points
\NewFrogParameter[Frog.png]{titleimage}
\NewFrogParameter[Logo.png]{logoimage}

% Friendlier spellings, plus the two parameters LaTeX already owns.
\pgfqkeys{/frogs}{%
    title/.code={\title{#1}},
    author/.code={\author{#1}},
    subtitle/.code={\other{#1}},
    problem/.code={\thenumberoftheproblem{#1}},
    segment name/.code={\segmentname{#1}},
    problems dir/.code={\problemdir{#1}},
    images dir/.code={\imagedir{#1}\frog@setgraphicspath},
    title image/.code={\titleimage{#1}},
    logo image/.code={\logoimage{#1}},
    font/.code={\frogfont{#1}},
    accent/.code={\colorlet{frogaccent}{#1}},
    accent alt/.code={\colorlet{frogaccentalt}{#1}},
}

\newcommand{\frog@setgraphicspath}{\expandafter\graphicspath\expandafter{\expandafter{\@imagedir}}}
\frog@setgraphicspath

% Expands to <dir><file> if that exists, otherwise to <file>; used so a
% missing Frog.png degrades to a warning instead of a hard error.
\NewDocumentCommand{\frog@ifimage}{mmm}{%
    \edef\frog@imgname{#1}%
    \edef\frog@imgpath{\@imagedir\frog@imgname}%
    \expandafter\IfFileExists\expandafter{\frog@imgpath}{#2}{%
        \expandafter\IfFileExists\expandafter{\frog@imgname}{#2}{%
            \ClassWarning{Frogs}{Image `\frog@imgname' not found}#3}}%
}


%%% -------------------------------------------------------------------
%%% 6. Fonts
%%% -------------------------------------------------------------------

\NewFrogParameter[serif]{FontFamily}
\NewFrogParameter[1]{FontNumber}

% \DeclareFrogFont{<family>}{<number>}{<alias>}{<loading code>}
% registers the same font under family/number, family/alias and alias.
% Use <number> = default for the family's fallback.
\NewDocumentCommand{\DeclareFrogFont}{mmmm}{%
    \csdef{frog@font@#1@#2}{#4}%
    \notblank{#3}{\csdef{frog@font@#1@#3}{#4}\csdef{frog@font@alias@#3}{#4}}{}%
}

\DeclareFrogFont{sans}{1}{gillius}{\RequirePackage[default]{gillius}}
\DeclareFrogFont{sans}{2}{biolinum}{\RequirePackage[sfdefault]{biolinum}}
\DeclareFrogFont{sans}{3}{gosans}{\RequirePackage[sfdefault]{GoSans}}
\DeclareFrogFont{sans}{4}{librefranklin}{%
    \RequirePackage{librefranklin}%
    \renewcommand*\familydefault{\sfdefault}%
}
\DeclareFrogFont{sans}{default}{comicneue}{\RequirePackage[default]{comicneue}}

\DeclareFrogFont{serif}{2}{gentium}{\RequirePackage{gentium}}
\DeclareFrogFont{serif}{3}{librecaslon}{\RequirePackage{librecaslon}}
\DeclareFrogFont{serif}{4}{almendra}{\RequirePackage{almendra}}
\DeclareFrogFont{serif}{5}{venturis}{\RequirePackage{venturisold}}
\DeclareFrogFont{serif}{default}{inria}{%
    % InriaSerif insists on fontaxes, which fights with newpxmath; hide
    % the file from it for the duration of the load.
    \let\latex@IfFileExists\IfFileExists
    \long\def\IfFileExists##1##2##3{%
        \def\reserved@a{##1}%
        \def\reserved@b{fontaxes.sty}%
        \ifx\reserved@a\reserved@b ##3\else\latex@IfFileExists{##1}{##2}{##3}\fi
    }%
    \RequirePackage[lining]{InriaSerif}%
    \let\IfFileExists\latex@IfFileExists
    \renewcommand*\oldstylenums[1]{{\fontfamily{InriaSerif-OsF}\selectfont ##1}}%
    \let\oldnormalfont\normalfont
    \def\normalfont{\oldnormalfont\mdseries}%
}

\csletcs{frog@font@serif@1}{frog@font@serif@default}
\csletcs{frog@font@sans@5}{frog@font@sans@default}

% \LoadFonts honours \FontFamily and \FontNumber; an unknown family falls
% back to serif and an unknown number to that family's default.
\newcommand{\LoadFonts}{%
    \edef\frog@family{\@FontFamily}%
    \ifcsundef{frog@font@\frog@family @default}{%
        \ClassWarning{Frogs}{Unknown font family `\frog@family'; using serif}%
        \def\frog@family{serif}%
    }{}%
    \ifcsundef{frog@font@\frog@family @\@FontNumber}{%
        \ClassWarning{Frogs}{No font \@FontNumber\space in family
            `\frog@family'; using the default}%
        \csuse{frog@font@\frog@family @default}%
    }{\csuse{frog@font@\frog@family @\@FontNumber}}%
}

% Shortcut: \frogfont{gentium} instead of \FontFamily/\FontNumber/\LoadFonts.
\NewDocumentCommand{\frogfont}{m}{%
    \ifcsundef{frog@font@alias@#1}{%
        \ClassWarning{Frogs}{Unknown font `#1'; using the serif default}%
        \csuse{frog@font@serif@default}%
    }{\csuse{frog@font@alias@#1}}%
}

%%% -------------------------------------------------------------------
%%% 7. Colours
%%% -------------------------------------------------------------------

% One entry per colour, so the two palettes can never drift apart:
%     \DeclareFrogColor{<name>}{<model>}{<colored>}{<model>}{<uncolored>}
\newcommand{\frog@palette@on}{}
\newcommand{\frog@palette@off}{}
\NewDocumentCommand{\DeclareFrogColor}{mmmmm}{%
    \gappto\frog@palette@on{\definecolor{#1}{#2}{#3}}%
    \gappto\frog@palette@off{\definecolor{#1}{#4}{#5}}%
}

%                        name              colored                  uncolored
\DeclareFrogColor{frogr}         {RGB}{199, 68, 64}   {RGB}{68, 68, 68}
\DeclareFrogColor{frogg}         {RGB}{56, 140, 70}   {RGB}{136, 136, 136}
\DeclareFrogColor{frogb}         {RGB}{45, 111, 177}  {RGB}{85, 85, 85}
\DeclareFrogColor{frogbgone}     {HTML}{f7f7ff}       {HTML}{FFFFFF}
\DeclareFrogColor{frogfgone}     {HTML}{301934}       {RGB}{34, 34, 34}
\DeclareFrogColor{frogbgtwo}     {HTML}{FFFAF8}       {HTML}{FFFFFF}
\DeclareFrogColor{frogfgtwo}     {HTML}{983b0f}       {RGB}{102, 102, 102}
\DeclareFrogColor{frogbgthree}   {HTML}{EDF5F6}       {HTML}{FFFFFF}
\DeclareFrogColor{frogfgthree}   {HTML}{43B3C1}       {RGB}{102, 102, 102}
\DeclareFrogColor{frogbgfour}    {HTML}{F6FFFC}       {HTML}{FFFFFF}
\DeclareFrogColor{frogfgfour}    {HTML}{88D6D1}       {RGB}{170, 170, 170}
\DeclareFrogColor{frogfgfive}    {HTML}{2A7F7F}       {RGB}{68, 68, 68}
\DeclareFrogColor{frogp}         {RGB}{197, 92, 212}  {RGB}{136, 136, 136}
\DeclareFrogColor{frogpink}      {RGB}{197, 92, 212}  {RGB}{136, 136, 136}
\DeclareFrogColor{frogyellow}    {RGB}{169, 121, 69}  {RGB}{255, 255, 255}
\DeclareFrogColor{frogpurple}    {RGB}{95, 10, 197}   {RGB}{34, 34, 34}
\DeclareFrogColor{frob}          {HTML}{00A6D7}       {RGB}{68, 68, 68}
\DeclareFrogColor{froggored}     {HTML}{EA3B52}       {HTML}{FFFFFF}
\DeclareFrogColor{froggogreen}   {HTML}{A7D27D}       {HTML}{FFFFFF}
\DeclareFrogColor{froggya}       {HTML}{8B5CF6}       {RGB}{102, 102, 102}
\DeclareFrogColor{froggyb}       {HTML}{3B82F6}       {RGB}{68, 68, 68}
\DeclareFrogColor{froggopink}    {HTML}{FFE6F1}       {HTML}{FFE6F1}
\DeclareFrogColor{froggopinkbg}  {HTML}{fff2f8}       {HTML}{FFFFFF}
\DeclareFrogColor{froggodarkpink}{HTML}{FF91C2}       {RGB}{136, 136, 136}
\DeclareFrogColor{froggogold}    {HTML}{FFC52E}       {HTML}{AAAAAA}
\DeclareFrogColor{froggogoldbg}  {HTML}{fff8e6}       {HTML}{FFFFFF}

\newcommand{\frog@links@on}{\hypersetup{colorlinks=true, linkcolor=froggyb,
    filecolor=frogb, urlcolor=froggya}}
\newcommand{\frog@links@off}{\hypersetup{colorlinks=true, linkcolor=black,
    filecolor=black, urlcolor=black}}

% Semantic names, so your own boxes need not hard-code froggya/froggyb.
% Override with \frogset{accent = orange}.
\newcommand{\frog@aliascolors}{%
    \colorlet{frogaccent}{froggya}%
    \colorlet{frogaccentalt}{froggyb}%
}

% Listing colours are palette-independent.
\definecolor{codegreen}{rgb}{0, 0.6, 0}
\definecolor{codegray}{rgb}{0.5, 0.5, 0.5}
\definecolor{codepurple}{rgb}{0.58, 0, 0.82}
\definecolor{backcolour}{rgb}{0.95, 0.95, 0.92}

\RequirePackage{listings}

\lstdefinestyle{frogs}{
    backgroundcolor=\color{backcolour},
    commentstyle=\color{codegreen},
    keywordstyle=\color{magenta},
    numberstyle=\tiny\color{codegray},
    stringstyle=\color{codepurple},
    basicstyle=\ttfamily\footnotesize,
    breakatwhitespace=false,
    breaklines=true,
    captionpos=b,
    keepspaces=true,
    numbers=left,
    numbersep=5pt,
    showspaces=false,
    showstringspaces=false,
    showtabs=false,
    tabsize=2
}

\lstset{style=frogs}

\AtEndPreamble{
    \iftoggle{colored}{\frog@palette@on\frog@links@on}{\frog@palette@off\frog@links@off}%
    \frog@aliascolors
    \iftoggle{frogged}{\renewcommand\qedsymbol{\froggg[0.75]{\iftoggle{colored}{froggya}{black}}}}{}%
    \hypersetup{pdftitle={\@title}, bookmarksnumbered=true, bookmarksopen=true}%
}

%%% -------------------------------------------------------------------
%%% 8. The frog
%%% -------------------------------------------------------------------

% NOTE: the leading and trailing spaces in \froggg and \frogrepeat are
% deliberate.  Every negative \hspace* around a frog (in \thesection, in
% \segment, in \DOCH) was tuned with those interword spaces present, so
% tidying them away shifts each frog by roughly a third of an em.

% \pic [scale=0.025] {frog=froggya};  -- a frog inside your own picture,
% without the nested tikzpicture that \froggg has to create.
\tikzset{frog/.pic={\filldraw [#1, nonzero rule] \frog@outline;}}
\tikzset{pics/frog/.default=black}

\NewDocumentCommand{\froggg}{O{1}m}{ \tikz [baseline={([yshift=-.8ex] current bounding box.center)}] {\filldraw [#2, nonzero rule, scale={0.025*#1}] \frog@outline;} }

% \frogrepeat[<n>]{<stuff>} -- repeats <stuff> n times.  Unlike the
% forloop version this nests safely and survives being written to .toc.
\newcount\frog@repeatcount
\NewDocumentCommand{\frogrepeat}{O{1}m}{ \begingroup%
    \frog@repeatcount=\numexpr#1\relax%
    \loop\ifnum\frog@repeatcount>\z@%
        #2%
        \advance\frog@repeatcount\m@ne%
    \repeat%
    \endgroup\space }

%%% -------------------------------------------------------------------
%%% 9. Running head and foot
%%% -------------------------------------------------------------------

\fancyhead[L]{\large\textbf{\@head}}
\fancyhead[C]{\iftoggle{frogged}{\froggg[2]{black}}{}}
\fancyhead[R]{\@author}

\fancyfoot[C]{}
\fancyfoot[R]{\frog@footer}

% Falls back to a bare page number until \Load has written its end marker,
% instead of printing `??' on every page of the first run.
\newcommand{\frog@footer}{%
    \ifcsundef{r@end:sec-\arabic{section}}%
        {\underline{Page \thepage}}%
        {\underline{Page \thepage~of \pageref{end:sec-\arabic{section}}
            (of \@style~\hyperlink{begin:sec-\arabic{section}}{\#\arabic{section}}.)}}%
}

%%% -------------------------------------------------------------------
%%% 10. Dates
%%% -------------------------------------------------------------------

\RequirePackage{datetime}

% 1st, 2nd, 3rd, 4th, ..., 11th, 12th, 13th, ..., 21st, ...
\NewDocumentCommand{\frogordinal}{m}{%
    \begingroup
        \@tempcnta=\numexpr#1\relax
        \@tempcntb=\@tempcnta \divide\@tempcntb by 100 \multiply\@tempcntb by 100
        \advance\@tempcnta -\@tempcntb                  % now #1 mod 100
        \ifnum\@tempcnta>10 \ifnum\@tempcnta<14 \@tempcnta=\z@ \fi\fi
        \@tempcntb=\@tempcnta \divide\@tempcntb by 10 \multiply\@tempcntb by 10
        \advance\@tempcnta -\@tempcntb                  % now the last digit
        \ifcase\@tempcnta th\or st\or nd\or rd\else th\fi
    \endgroup
}

\NewDocumentCommand{\formatteddate}{mmm}{%
    \dayofweekname{#1}{#2}{#3}, \monthname[#2]~#1\textsuperscript{\frogordinal{#1}}%
}

%%% -------------------------------------------------------------------
%%% 11. Which problem is this?
%%% -------------------------------------------------------------------

% \thenumberoftheproblem{8} sets the giant number on the title page.  Left
% alone it fills itself in from the \Load calls in the document -- which
% happen after \maketitle, so the list travels between runs through a
% side file, exactly like a table of contents.

\newcommand{\frog@problems@old}{}   % what the previous run loaded
\newcommand{\frog@problems@new}{}   % what this run is loading
\newwrite\frog@sidefile
\newtoggle{frog@sideopen}

\newcommand{\frog@recordproblem}[1]{%
    \ifdefempty{\frog@problems@old}{\gdef\frog@problems@old{#1}}%
        {\gappto\frog@problems@old{, #1}}%
}

\newcommand{\frog@noteproblem}[1]{%
    \ifdefempty{\frog@problems@new}{\gdef\frog@problems@new{#1}}%
        {\gappto\frog@problems@new{, #1}}%
    \iftoggle{frog@sideopen}%
        {\immediate\write\frog@sidefile{\string\frog@recordproblem{#1}}}{}%
}

\NewFrogParameter[\frog@problems@old]{thenumberoftheproblem}

\AtBeginDocument{%
    \begingroup\makeatletter\InputIfFileExists{\jobname.frg}{}{}\endgroup
    \if@filesw
        \immediate\openout\frog@sidefile=\jobname.frg\relax
        \toggletrue{frog@sideopen}%
    \fi
}

\AtEndDocument{%
    \iftoggle{frog@sideopen}{\immediate\closeout\frog@sidefile}{}%
    \ifdefequal{\frog@problems@old}{\frog@problems@new}{}{%
        \ClassWarningNoLine{Frogs}{The problem list changed;
            rerun LaTeX to fix the title page}%
    }%
}

%%% -------------------------------------------------------------------
%%% 12. Title page
%%% -------------------------------------------------------------------

% Shrink-to-fit, but only if it has to: anything narrower than <width> is
% left completely untouched, so ordinary one- or two-digit numbers are
% typeset exactly as before.
\newsavebox{\frog@box}
\NewDocumentCommand{\frog@fit}{mm}{%
    \sbox\frog@box{#2}%
    \ifdim\wd\frog@box>#1\relax
        \resizebox{#1}{!}{\usebox\frog@box}%
    \else
        \usebox\frog@box
    \fi
}

% The giant number lives inside a scale=20 node, so its budget is the
% 7.17in of the page divided by 20.
\newcommand{\frog@titlenumberwidth}{0.3585in}

\renewcommand{\maketitle}{%
    \thispagestyle{empty}%
    \protected@edef\frog@number{\@thenumberoftheproblem}%

    \begin{tikzpicture}[overlay, remember picture]
        \frog@ifimage{\@titleimage}%
            {\node at (current page.center) {\includegraphics[height=11in]{\@titleimage}};}{}

        \ifdefempty{\frog@number}{}{%
            \foreach \t in {1, ..., 17} {
                \node [anchor=center, froggyb, scale=20] at
                    ($(current page.center)+({0.1*cos(360*\t/17)}, {-2+0.1*sin(360*\t/17)})$)
                    {\frog@fit{\frog@titlenumberwidth}{\#\frog@number}};
            }
            \node [anchor=center, white, scale=20] at ($(current page.center)+(0, -2)$)
                {\frog@fit{\frog@titlenumberwidth}{\#\frog@number}};
        }

        \foreach \t in {1, ..., 17} {
            \node [anchor=center, froggya] at
                ($(current page.center)+({0.068*cos(360*\t/17)}, {8+0.068*sin(360*\t/17)})$)
                {\frog@titletext};
        }

        \node [anchor=center, froggya!7.17] at ($(current page.center)+(0, 8)$)
            {\frog@titletext};

        \frog@ifimage{\@logoimage}%
            {\node [anchor=center] at ($(current page.center)+(0, 10.5)$)
                {\includegraphics[width=5in]{\@logoimage}};}{}

        \draw [white, ultra thick] ($(current page.south east)+(0, 0.75in)$)
            -- ($(current page.south west)+(0, 0.75in)$);
        \node [white] at ($(current page.south west)+(0.125in, 0.875in)$) [anchor=south west]
            {\adjustbox{max width=4.25in}{\fontsize{20}{24}\selectfont\@other}};
        \node [white] at ($(current page.south)+(0, 0.375in)$)
            {\adjustbox{max width=7.17in, max totalheight=0.51in, keepaspectratio}%
                {\fontsize{30}{36}\selectfont\@author}};
        \node [white] at ($(current page.south east)+(-0.125in, 0.875in)$) [anchor=south east]
            {\adjustbox{max width=3.9in}%
                {\fontsize{20}{24}\selectfont\formatteddate{\the\day}{\the\month}{\the\year}}};
    \end{tikzpicture}

    \clearpage
}

% Long titles wrap at 1.2in and are blown up to 7in wide; the height cap
% stops a very long one from running off the top of the page.
\newcommand{\frog@titletext}{%
    \adjustbox{width=7in, max totalheight=3.7in}{\pbox{1.2in}{\centering\@title}}%
}

\AtBeginDocument{%
    \iftoggle{titled}{\maketitle}{%
        \thispagestyle{empty}%
        \vspace*{-50pt}
        \begin{center}
            \fontsize{14}{14}\selectfont\textbf{\@title} --- \textit{\@author}
        \end{center}
    }%
}

%%% -------------------------------------------------------------------
%%% 13. Sectioning and \Load
%%% -------------------------------------------------------------------

\renewcommand{\thesection}{\iftoggle{frogged}{\texorpdfstring{\raisebox{1pt-0.34em}{\hspace*{-0.5em}\frogrepeat[\arabic{section}]{\froggg[0.68]{froggya}\hspace*{-0.493em}}}\hspace*{0.25em}}{}}{}}
\renewcommand{\thesubsection}{\texorpdfstring{\textcolor{froggyb}{\arabic{section}.\arabic{subsection}}}{\arabic{section}.\arabic{subsection}}}
\renewcommand{\thesubsubsection}{\texorpdfstring{\textcolor{froggyb}{\arabic{section}.\arabic{subsection}.\arabic{subsubsection}}}{\arabic{section}.\arabic{subsection}.\arabic{subsubsection}}}

% \Load{8} pulls in Problems/8.tex as section 8.  It also takes a list,
% \Load{1, 3, 4}, and an optional replacement heading, \Load[Warm-up]{1}.
\NewDocumentCommand{\Load}{om}{%
    \IfNoValueTF{#1}{\let\frog@loadtitle\relax}{\def\frog@loadtitle{#1}}%
    \forcsvlist{\frog@load}{#2}%
}

\newcommand{\frog@load}[1]{%
    \setcounter{section}{\numexpr#1-1\relax}%
    \setcounter{page}{1}%
    \frog@noteproblem{#1}%
    \hypertarget{begin:sec-#1}{\section{%
        \ifx\frog@loadtitle\relax \@style~\##1.\else \frog@loadtitle \fi}}%
    \IfFileExists{\@problemdir#1}{\input{\@problemdir#1}}{%
        \ClassWarning{Frogs}{No file `\@problemdir#1' to load}%
        \begin{warning}[Missing]
            There is no file \texttt{\@problemdir#1} to load.
        \end{warning}%
    }%
    \phantomsection\froglabel{end:sec-#1}%
    \clearpage
}

% \segment{Exploratory} starts a new run of problems under a new banner.
\NewDocumentCommand{\segment}{mO{froggya}}{%
    \segmentname{#1}\rule{0pt}{2.5em}\textcolor{#2}{%
        \iftoggle{frogged}{\hspace*{-0.25em}\froggg[1.5]{#2}\rule[0.5ex]{4em}{1pt}\quad}%
            {\hspace*{-0.5em}\rule[0.5ex]{1.5em}{1pt}}%
        \LARGE\bfseries #1}%
    \vspace{1em}\hfill\par\setcounter{question}{0}%
}

\NewDocumentCommand{\Abstract}{m}{%
    \begin{center}
        \parbox{5in}{\hspace{3em}\textbf{Abstract.}~#1}
    \end{center}%
}

%%% -------------------------------------------------------------------
%%% 14. Boxes
%%% -------------------------------------------------------------------

\RequirePackage[most, many, breakable]{tcolorbox}
\tcbuselibrary{theorems, skins, hooks}

% report's index environment is called \theindex, and the counter below
% wants that name; we are not printing an index, so let it go.
\let\theindex\@undefined
\let\endtheindex\@undefined

\newcounter{question}[section]
\newcounter{index}[question]

% \theindex is what \cref prints, hence the environment name in front.
\newcommand{\frogthenumber}{\arabic{section}.\arabic{index}}
\def\theindex{\@frogenvironment\frogthenumber}

% Labels have to go through \froglabel rather than \label, because the
% titles they sit in are typeset more than once.  It must call \label at
% use time, not \let itself to it here: cleveref only patches \label
% \AtBeginDocument, and freezing the unpatched version is what used to
% make every \cref to a theorem come out as `??'.
\NewDocumentCommand{\froglabel}{m}{\label{#1}}

% \theindex already reads "Theorem 8.1", so \cref should print it as it
% stands rather than prefixing the counter's own name.
\crefformat{index}{#2#1#3}
\Crefformat{index}{#2#1#3}
\crefrangeformat{index}{#3#1#4 to~#5#2#6}
\Crefrangeformat{index}{#3#1#4 to~#5#2#6}
\crefmultiformat{index}{#2#1#3}{ and~#2#1#3}{, #2#1#3}{, and~#2#1#3}
\Crefmultiformat{index}{#2#1#3}{ and~#2#1#3}{, #2#1#3}{, and~#2#1#3}

% question sits inside section, whose number is a row of frogs; spell the
% reference out in digits instead.
\renewcommand{\thequestion}{\arabic{section}.\arabic{question}}
\crefformat{question}{\@segmentname~#2#1#3}
\Crefformat{question}{\@segmentname~#2#1#3}

%%% --- shared styles ---------------------------------------------------
%
%   frog body            paragraph spacing inside a box
%   frog body title      ... for boxes whose title is detached
%   frog tab             title on a tab with a rounded north-west corner
%   frog pinned          title pinned to the top rule, dots at both ends
%   frog pinned right    ... one dot, no shadow
%   frog ribbon top      title on a ribbon, centred above the box
%   frog ribbon bottom   ... below the box
%   frog sidebar         no frame, a coloured rule down the left
%
% Adding your own box is then a one-liner; see \NewFrogTheorem below.

\tcbset{%
    frog body/.style={before upper={\setlength{\parskip}{1em}}},
    frog body title/.style={before upper={\tcbtitle\par\setlength{\parskip}{1em}}},
    frog body title skip/.style={before upper={\tcbtitle\par\smallskip\setlength{\parskip}{1em}}},
    frog tab/.style={
        enhanced, breakable, colback=white, fonttitle=\bfseries,
        attach boxed title to top left={yshift*=-\tcboxedtitleheight},
        boxed title size=title,
        boxed title style={sharp corners, rounded corners=northwest,
            colback=tcbcolframe, boxrule=0pt},
        underlay boxed title={\path [fill=tcbcolframe]
            (title.south west) -- (title.south east)
            to [out=0, in=180] ([xshift=5mm] title.east)
            -- (title.center-|frame.east) [rounded corners=\kvtcb@arc]
            |- (frame.north) -| cycle;},
        frog body,
    },
    frog pin dots/.style 2 args={
        colback=white, size=fbox, boxrule=1pt, boxsep=2pt,
        underlay={%
            \coordinate (dotA) at ($(interior.west)+(-0.5pt, 0)$);
            \coordinate (dotB) at ($(interior.east)+(0.5pt, 0)$);
            \begin{scope}
                \clip (interior.north west) rectangle ([xshift=3ex] interior.east);
                \filldraw [white, #2, rounded corners=2pt]
                    (interior.north west) rectangle (interior.south east);
            \end{scope}
            \begin{scope}[#1]\fill (dotA) circle (2pt); \fill (dotB) circle (2pt);\end{scope}},
    },
    frog pin dot right/.style={
        colback=white, size=fbox, boxrule=1pt, boxsep=2pt,
        underlay={%
            \coordinate (dotB) at ($(interior.east)+(0.5pt, 0)$);
            \begin{scope}
                \clip (interior.north west) rectangle ([xshift=3ex] interior.east);
                \filldraw [white, rounded corners=2pt]
                    (interior.north west) rectangle (interior.south east);
            \end{scope}
            \begin{scope}[#1]\fill (dotB) circle (2pt);\end{scope}},
    },
    frog pinned/.style={
        enhanced jigsaw, breakable, size=small, boxrule=1pt, bottom=0.375em,
        halign title=flush center, coltitle=black, drop shadow=black!50!white,
        attach boxed title to top left={xshift=1cm,
            yshift=-\tcboxedtitleheight/2, yshifttext=-\tcboxedtitleheight/2},
        boxed title style={frog pin dots={#1}{blur shadow={shadow opacity=60,
            shadow yshift=-.75ex}}},
        frog body,
    },
    frog pinned right/.style={
        enhanced jigsaw, breakable, size=small, boxrule=1pt, bottom=0.375em,
        halign title=flush center, coltitle=black,
        attach boxed title to top left={xshift=1cm,
            yshift=-\tcboxedtitleheight/2, yshifttext=-\tcboxedtitleheight/2},
        boxed title style={frog pin dot right={#1}},
        frog body,
    },
    frog ribbon style/.style={
        boxrule=0.5mm,
        frame code={\path [tcb fill frame]
            ([xshift=-4mm] frame.west) -- (frame.north west) -- (frame.north east)
            -- ([xshift=4mm] frame.east) -- (frame.south east) -- (frame.south west) -- cycle;},
        interior code={\path [tcb fill interior]
            ([xshift=-2mm] interior.west) -- (interior.north west) -- (interior.north east)
            -- ([xshift=2mm] interior.east) -- (interior.south east)
            -- (interior.south west) -- cycle;},
    },
    frog ribbon top/.style={
        enhanced, breakable, fonttitle=\bfseries,
        attach boxed title to top center={yshift=-0.25mm-\tcboxedtitleheight/2,
            yshifttext=2mm-\tcboxedtitleheight/2},
        boxed title style={frog ribbon style},
    },
    frog ribbon bottom/.style={
        enhanced, fonttitle=\bfseries,
        attach boxed title to bottom center={yshift=0.25mm+\tcboxedtitleheight/2,
            yshifttext=-2mm+\tcboxedtitleheight/2},
        boxed title style={frog ribbon style},
    },
    % #1 background, #2 rule, #3 title, #4 segmentation
    frog sidebar/.style n args={4}{
        enhanced, breakable, colback=#1, frame hidden, boxrule=0sp,
        borderline west={2pt}{0pt}{#2}, sharp corners, detach title,
        coltitle=#3, fonttitle=\bfseries\sffamily, description font=\mdseries,
        separator sign none, segmentation style={solid, #4},
    },
}

%%% --- numbered environments -------------------------------------------
%
% \NewFrogTheorem[<title text>]{<environment>}{<Name>}{<tcolorbox keys>}
%
% gives an environment taking an optional label and optional <...> keys:
%     \begin{theorem}[thm:lagrange]<colback=white> ... \end{theorem}
% Everything numbered below is built with it, so a new one costs a line:
%     \NewFrogTheorem{axiom}{Axiom}{frog sidebar={white}{frogr}{frogr}{frogr},
%                                   frog body title}

\NewDocumentCommand{\frog@newtheorem}{mmmm}{%
    \NewTColorBox{#1}{od<>}{%
        title={\frogenvironment{#2~}\refstepcounter{index}%
            \IfNoValueF{##1}{\froglabel{##1}}#3},
        #4, \IfNoValueF{##2}{##2}%
    }%
}

\NewDocumentCommand{\NewFrogTheorem}{ommm}{%
    \IfNoValueTF{#1}%
        {\frog@newtheorem{#2}{#3}{#3~\frogthenumber}{#4}}%
        {\frog@newtheorem{#2}{#3}{#1}{#4}}%
}

\NewFrogTheorem{theorem}{Theorem}{%
    frog ribbon top, colframe=frogfgone, colback=frogbgone!95!froggogreen!30,
    colbacktitle=frogfgone!10, coltitle=frogfgone, frog body}

\NewFrogTheorem{proposition}{Proposition}{%
    frog sidebar={frogbgfour}{frogfgfour!68!froggyb}{frogfgfour!68!froggyb}%
        {frogfgfour!68!froggyb},
    frog body title}

\NewFrogTheorem{lemma}{Lemma}{%
    frog sidebar={frogbgtwo}{frogfgtwo}{frogfgtwo}{frogfgtwo},
    frog body title}

\NewFrogTheorem{corollary}{Corollary}{%
    frog sidebar={frogbgone!85}{frogpurple!85}{frogpurple!85}{frogpurple!85},
    frog body title skip}

\NewFrogTheorem[\hspace*{0.25em}\textit{Remark~\frogthenumber}\hspace*{0.25em}]%
    {remark}{Remark}{%
    frog pinned right={gray}, colframe=gray, colback=white}

\NewFrogTheorem{example}{Example}{%
    enhanced, breakable, colback=frogbgfour, colframe=frogfgfour,
    coltitle=frogfgfive, boxrule=1pt, sharp corners, fonttitle=\bfseries,
    description font=\mdseries, separator sign none,
    description delimiters parenthesis, frog body title skip}

\NewFrogTheorem{conjecture}{Conjecture}{%
    frog tab, colframe=frogb!80,
    overlay={%
        \draw [line width=2pt, line cap=round, frogr]
            ([xshift=-0.35cm, yshift=0.4cm] interior.east)
            .. controls ++(0, 0.125cm) and ++(0, -0.125cm) ..
            ([xshift=-0.2cm, yshift=0.65cm] interior.east) arc (0:180:0.125cm);
        \fill [frogr] ([xshift=-0.35cm, yshift=0.25cm] interior.east) circle (1pt);}}

\NewFrogTheorem{question}{Question}{frog tab, colframe=frogb!80}

\NewFrogTheorem{definition}{Definition}{%
    enhanced, before skip=2mm, after skip=2mm, colback=froggored!7,
    colframe=frogr!80, boxrule=0.5mm, fonttitle=\bfseries,
    attach boxed title to top left={xshift=1cm, yshift*=1mm-\tcboxedtitleheight},
    varwidth boxed title*=-3cm,
    boxed title style={
        frame code={\path [fill=tcbcolback]
            ([yshift=-1mm, xshift=-1mm] frame.north west)
            arc [start angle=0, end angle=180, radius=1mm]
            ([yshift=-1mm, xshift=1mm] frame.north east)
            arc [start angle=180, end angle=0, radius=1mm];
            \path [left color=tcbcolback!60, right color=tcbcolback!60,
                middle color=tcbcolback!80]
            ([xshift=-2mm] frame.north west) -- ([xshift=2mm] frame.north east)
            [rounded corners=1mm] -- ([xshift=1mm, yshift=-1mm] frame.north east)
            -- (frame.south east) -- (frame.south west)
            -- ([xshift=-1mm, yshift=-1mm] frame.north west) [sharp corners] -- cycle;},
        interior engine=empty},
    frog body}

\newcolumntype{Y}{>{\raggedleft\arraybackslash\rule{0pt}{1em}}X}

\NewFrogTheorem[Two-Column Proof~\frogthenumber]{twocolumnproof}{Proof}{%
    frog ribbon bottom, colframe=frogfgone, colback=frogbgone!95!froggogreen!30,
    colbacktitle=frogfgone!10, coltitle=frogfgone,
    tabularx={Y||X},
    before upper app={\rule{0pt}{1.25em}\textbf{Statement} & \textbf{Rationale}
        \\[0.25em] \hline\hline},
    after upper*={\vspace{0.5em}}}

%%% --- unnumbered environments -----------------------------------------
%
% All take an optional title and an optional list of tcolorbox keys:
%     \begin{solution}[Sketch.][colback=frogbgone] ... \end{solution}

\let\proof\@undefined
\let\endproof\@undefined

\NewTColorBox{proof}{O{Proof.}O{}}{%
    frog pinned={frogfgthree}, colback=frogbgthree, colframe=frogfgthree,
    title={\hspace*{0.25em}\textit{#1}\hspace*{0.25em}}, #2}

\NewTColorBox{disproof}{O{Disproof.}O{}}{%
    frog pinned={froggodarkpink}, colback=froggopink!51, colframe=froggodarkpink,
    title={\hspace*{0.25em}\textit{#1}\hspace*{0.25em}}, #2}

\NewTColorBox{note}{O{Note.}O{}}{%
    frog pinned={gray!80}, colback=white, colframe=gray!80,
    title={\hspace*{0.25em}\textcolor{gray!80}{\textbf{#1}}\hspace*{0.25em}},
    minipage boxed title=1.5cm, #2}

\NewTColorBox{claim}{O{Claim.}O{}}{%
    frog sidebar={froggogreen!12}{frogg}{frogg!85}{frogg!85},
    title={#1}, frog body title skip, #2}

\NewTColorBox{salvage}{O{Salvage.}O{}}{%
    frog sidebar={froggogold!12}{frogg}{froggogold!90}{froggogold!85},
    title={#1}, frog body title skip, #2}

\NewTColorBox{case}{O{Case.}O{}}{frog tab, colframe=froggya, title={#1}, #2}

\NewTColorBox{solution}{O{Solution.}O{}}{%
    frog tab, colframe=froggyb, title={\textit{#1}}, #2}

\NewTColorBox{answer}{O{Answer}O{}}{frog tab, colframe=frogg!80, title={#1}, #2}

\NewTColorBox{blockquote}{mO{}}{%
    frog tab, colframe=froggya!70, title={\hspace{1.5em}\bfseries #1},
    overlay={\begin{scope}[shift={(interior.north west)}]
        \node at (0.375cm, -0.375cm) [froggya, scale=4] {``};
    \end{scope}}, #2}

\NewTColorBox{extra}{mO{}}{%
    enhanced jigsaw, breakable, fonttitle=\bfseries, title={#1},
    colback=froggogreen!7, colframe=frogg, coltitle=black, boxrule=0.85pt,
    arc=0mm, top=7pt, bottom=3pt, left=10pt, right=10pt,
    attach boxed title to top left={yshift=-2mm, xshift=10pt},
    boxed title style={colback=white, colframe=frogr, boxrule=0.68pt,
        arc=0.5mm, left=2pt, right=2pt, top=1pt, bottom=1pt,
        interior style={fill=froggored!17}},
    frog body, #2}

\NewTColorBox{warning}{O{Warning}O{}}{%
    enhanced, breakable, colback=white, colframe=frogr, arc=0pt, outer arc=0pt,
    title={#1}, fonttitle=\bfseries\sffamily, coltitle=frogr, colbacktitle=white,
    attach boxed title to top left={},
    boxed title style={enhanced, skin=enhancedfirst jigsaw, arc=3pt,
        bottom=-2pt, boxrule=1.5pt},
    frog body, #2}

\NewTColorBox{block}{O{}}{%
    enhanced jigsaw, breakable, colback=frogbgone!68, colframe=froggya,
    size=small, boxrule=1pt, halign title=flush center, coltitle=froggya,
    drop shadow=froggya!20!white, top=0.375em, bottom=0.375em, frog body, #1}

\NewTColorBox{Part}{O{}O{}}{%
    enhanced, breakable, colback=frogbgone!10, colframe=frob, title={\textbf{#1}},
    arc=0mm, toptitle=0.75mm, bottomtitle=0.5mm, boxrule=0mm,
    colbacktitle=black!10!white, coltitle=black, fonttitle=\bfseries,
    left=2mm, leftrule=1mm, right=1mm, frog body}

\NewTColorBox{problem}{mO{}}{frog tab, colframe=froggya!80, title={\bfseries #1}, #2}

%%% --- OLD FROGGY problems ---------------------------------------------------------
%% USE PROBLEMS INSTEAD

% The tab, the wedge under it and the left rule, shared by problem and
% problem*.  #1 is the accent colour.
\tcbset{%
    frog problem/.style={
        enhanced, empty, frame engine=path, colframe=frogyellow!7, sharp corners,
        attach boxed title to top left={yshift*=-\tcboxedtitleheight},
        boxed title style={size=minimal, top=4pt, left=4pt},
        drop shadow, borderline west={3pt}{-3pt}{#1!40},
        attach boxed title to top left={xshift=-3mm, yshift*=-\tcboxedtitleheight/2},
        boxed title style={right=3pt, bottom=3pt,
            overlay={\fill [#1!70, drop shadow]
                (frame.south west) -- (frame.north west)
                -- ([xshift=-3pt] frame.north east) arc (90:0:3pt)
                -- ([yshift=-3pt] frame.north east) -- (frame.south east) -- cycle;}},
        overlay unbroken={%
            \fill [white] ([xshift=1.5pt, yshift=-2.75pt] title.south west)
                rectangle ([xshift=4pt, yshift=-0.225pt] title.south west);
            \fill [#1!50] (title.south west)
                -- ([xshift=-1.5pt, yshift=-0.5ex] title.south-|frame.west)
                -- ++(0, -2pt) -- cycle;
            \fill [#1!60] (title.south west)
                -- ([xshift=-1.5pt] title.south-|frame.west)
                -- ([xshift=-1.5pt, yshift=-0.5ex] title.south-|frame.west) -- cycle;},
        frog body, enlarge bottom by=4pt,
    },
}

\NewTColorBox{FrogProblem}{d()O{}D<>{froggya}o}{%
    frog problem={#3},
    title={\;\IfNoValueT{#1}{\refstepcounter{question}\IfNoValueF{#4}{\froglabel{#4}}}%
        \bfseries\@segmentname~\arabic{section}%
        \IfNoValueTF{#1}{\questionpart{-1}}{\questionpart{(#1)}(#1)}.\;},
    #2}

\NewTColorBox{FrogProblem*}{O{}D<>{froggya}}{%
    frog problem={#2}, breakable,
    title={\;\bfseries\@segmentname~\arabic{section} (continued).\;},
    #1}

% A bare problem heading, with no box around it.
\NewDocumentCommand{\FroggyProblem}{d()D<>{froggya}}{%
    \IfNoValueT{#1}{\refstepcounter{question}\questionpart{-1}}%
    \hspace*{-8.5pt}%
    \begin{tikzpicture}
        \node (frame) [white] {\frog@problemhead{#1}};
        \fill [#2!70, drop shadow] (frame.south west) -- (frame.north west)
            -- ([xshift=-3pt] frame.north east) arc (90:0:3pt)
            -- ([yshift=-3pt] frame.north east) -- (frame.south east) -- cycle;
        \node [white] {\frog@problemhead{#1}};
    \end{tikzpicture}%
    \par\vspace*{-0.5em}%
}

% Both nodes above use this, so the wedge is measured against the text it
% actually ends up holding.  (It used to size itself on `Problem #1.' and
% then typeset `Problem 8.1.', which overflowed the shape.)
\NewDocumentCommand{\frog@problemhead}{m}{%
    \;\bfseries\@segmentname~\arabic{section}.\arabic{question}%
    \IfNoValueF{#1}{(#1)}.\;%
}

%%% --- QED --------------------------------------------------------------

\NewDocumentCommand{\qedright}{O{frogbgthree!25}O{frogfgthree}}{%
    \null\hfill\tikz{\fill [rounded corners=0.51, line width=0.5pt,
        fill=#1, draw=#2] (0, 0) rectangle (0.68em, 0.68em);}%
}

\AtEndEnvironment{proof}{\qedright}
\AtEndEnvironment{case}{\qedright[froggya!8.5][froggya]}
% \AtEndEnvironment{solution}{\qedright[froggyb!17][froggyb]}

%%% -------------------------------------------------------------------
%%% 15. Equations
%%% -------------------------------------------------------------------

% \labeq{eq:name} tags an equation (question.number) and labels it;
% \labeq[\star]{eq:name} uses a tag of your own.  amsmath's \tag supplies
% the parentheses, so the tag text must not carry its own.
\NewDocumentCommand{\labeq}{om}{%
    \stepcounter{equation}%
    \tag{\IfNoValueTF{#1}{\arabic{question}.\theequation}{#1}}%
    \froglabel{#2}%
}

%%% -------------------------------------------------------------------
%%% 16. Odds and ends
%%% -------------------------------------------------------------------

\tikzset{symbol/.style={draw=none, every to/.append style={%
    edge node={node [sloped, allow upside down, auto=false]{$#1$}}}}}

\newcommand*\circled[1]{
    \tikz [baseline=(char.base)]{
        \node [shape=circle, draw, inner sep=1pt] (char) {#1};
    }
}

%%% -------------------------------------------------------------------
%%% 17. Table of contents
%%% -------------------------------------------------------------------

\RequirePackage{titletoc}

\contentsmargin{0cm}

\titlecontents{chapter}[3.7pc]{
    \begin{tikzpicture}[remember picture, overlay]
        \draw [fill=froggyb!60, draw=froggyb!60] (-7, -0.1) rectangle (-0.1, 0.6);
        \pgftext [left, x=-2.5cm, y=0.2cm]{
            \color{white}\Large\sc\bfseries Chapter\ \thecontentslabel
        };
    \end{tikzpicture}
    \color{froggyb!60}\large\sc\bfseries
}{}{}{
    \;\titlerule\;\large\sc\bfseries Page \thecontentspage
    \begin{tikzpicture}[remember picture, overlay]
        \draw [fill=froggyb!60, draw=froggyb!60] (2pt, 0) rectangle (4, 0.1pt);
    \end{tikzpicture}
}

\titlecontents{section}[3.7pc]{\addvspace{2pt}}{
    \contentslabel[\hspace*{-1.45in}\parbox{1.7in}{\raggedleft\thecontentslabel}]{2pc}
}{}{
    \hfill\small\thecontentspage
}[]

\titlecontents*{subsection}[3.7pc]{
    \addvspace{-1pt}\small
}{}{}{\ --- \small\thecontentspage}[\newline][]

\renewcommand{\tableofcontents}{
    % \chapter*{
    %     \vspace*{-20\p@}
    %     \begin{tikzpicture}[remember picture, overlay]
    %         \pgftext[right, x=15cm, y=0.2cm]{
    %             \color{froggyb!60}\Huge\sc\bfseries\contentsname
    %         };
    %         \draw [fill=froggyb!60, draw=froggyb!60] (13, -0.75) rectangle (20, 1);
    %         \clip (13,-.75) rectangle (20, 1);
    %         \pgftext[right, x=15cm, y=0.2cm]{
    %             \color{white}\Huge\sc\bfseries\contentsname
    %         };
    %     \end{tikzpicture}
    % }{
        {\color{froggyb!60}\textbf{\@starttoc{toc}}}
    % }
}

%%% -------------------------------------------------------------------
%%% 18. Chapters
%%% -------------------------------------------------------------------

\RequirePackage[Lenny]{fncychap}
\ChNameVar{\fontsize{14}{16}\selectfont}
\ChNumVar{\fontsize{60}{62}\selectfont}

\renewcommand{\DOCH}{%
    \settowidth{\px}{\CNV\FmN{\@chapapp}}%
    \addtolength{\px}{2pt}%
    \settoheight{\py}{\CNV\FmN{\@chapapp}}%
    \addtolength{\py}{1pt}%
    \settowidth{\mylen}{\CNV\FmN{\@chapapp}\space\CNoV\thechapter}%
    \addtolength{\mylen}{1pt}%
    \settowidth{\pxx}{\CNoV\thechapter}%
    \addtolength{\pxx}{-1pt}%
    \settoheight{\pyy}{\CNoV\thechapter}%
    \addtolength{\pyy}{-2pt}%
    \setlength{\myhi}{\pyy}%
    \addtolength{\myhi}{-1\py}%
    \par
    \parbox[b]{\textwidth}{%
        \rule[\py]{\RW}{\myhi}%
        \hskip -\RW%
        \rule[\pyy]{\px}{\RW}%
        \hskip -\px%
        \raggedright%
        \CNV\FmN{\@chapapp}\space\CNoV\thechapter\hspace*{-0.25em}%
        \raisebox{-0.25in}{\frogrepeat[\arabic{chapter}]{\froggg[1.25]{froggyb}\hspace*{-0.25em}}}%
        \hskip1pt%
        \mghrulefill{\RW}%
        \rule{\RW}{\pyy}\par\nobreak%
        \vskip -\baselineskip%
        \vskip -\pyy%
        \hskip \mylen%
        \mghrulefill{\RW}\par\nobreak%
        \vskip \pyy%
    }%
    \vskip 20\p@%
}

\renewcommand{\DOTI}[1]{%
    \raggedright
    \CTV\FmTi{#1}\par\nobreak
    \vskip 40\p@
}

\renewcommand{\DOTIS}[1]{%
    \raggedright
    \CTV\FmTi{#1}\par\nobreak
    \vskip 40\p@
}

\RequirePackage{titlesec}

%%% -------------------------------------------------------------------
%%% 19. Editing
%%% -------------------------------------------------------------------

\RequirePackage{soul}

\NewDocumentCommand{\highlightedtext}{mmm}{\colorbox{#1}{\texttt{\color{#2} #3}}}

\NewDocumentCommand{\taggedcomment}{mmm}{
    \highlightedtext{#1}{white}{#2}
    \highlightedtext{white}{#1}{#3}
}

\newcounter{todo}
\NewDocumentCommand{\todo}{m}{%
    ~\stepcounter{todo}\highlightedtext{frogr}{white}{TODO \#\arabic{todo}.}%
    ~\textcolor{frogr}{#1}~%
}

\AtEndDocument{
    \ifnum\value{todo}>0
        \ClassWarningNoLine{Frogs}{You still have \arabic{todo} unresolved todo(s)}
    \fi
}

%%% -------------------------------------------------------------------
%%% 20. The outline of a frog
%%% -------------------------------------------------------------------

% Traced from artwork; 19 Bezier segments.  The export repeated every
% endpoint three times over as degenerate line segments, which has been
% undone here -- same curve, half the tokens.
\def\frog@outline{(514.8458pt, -145.5111pt) .. controls (504.3728pt, -145.5111pt) and (502.5628pt, -140.0388pt) .. (499.3551pt, -134.5581pt) .. controls (496.1615pt, -129.1084pt) and (487.7357pt, -119.1832pt) .. (469.619pt, -119.5672pt) .. controls (455.1759pt, -119.8919pt) and (440.5154pt, -124.8729pt) .. (435.4412pt, -147.0105pt) .. controls (430.8527pt, -171.8617pt) and (327.0826pt, -193.827pt) .. (266.9157pt, -200.1916pt) .. controls (206.7601pt, -206.5787pt) and (155.7053pt, -212.4859pt) .. (63.65627pt, -306.8447pt) .. controls (45.86994pt, -306.8447pt) and (15.09752pt, -316.0865pt) .. (-0.613405pt, -328.7169pt) .. controls (-52.32338pt, -370.3039pt) and (49.08047pt, -460.4357pt) .. (87.34127pt, -460.4357pt) .. controls (103.7525pt, -460.4357pt) and (311.126pt, -460.4357pt) .. (311.126pt, -460.4357pt) .. controls (311.126pt, -460.4357pt) and (327.9862pt, -437.6797pt) .. (280.1249pt, -426.7549pt) .. controls (311.1204pt, -421.2572pt) and (358.6513pt, -414.6046pt) .. (385.8659pt, -394.1217pt) .. controls (393.9021pt, -388.3303pt) and (416.4068pt, -439.0068pt) .. (399.5494pt, -444.0217pt) .. controls (382.6723pt, -449.0224pt) and (384.4992pt, -460.4357pt) .. (397.7197pt, -460.4357pt) .. controls (410.9401pt, -460.4357pt) and (537.1725pt, -460.4357pt) .. (537.1725pt, -460.4357pt) .. controls (537.1725pt, -460.4357pt) and (558.0565pt, -449.6662pt) .. (533.9903pt, -443.5755pt) .. controls (511.3953pt, -437.835pt) and (483.8587pt, -444.0217pt) .. (459.2448pt, -414.8587pt) .. controls (434.6365pt, -385.6675pt) and (418.1462pt, -368.35pt) .. (427.2582pt, -358.3033pt) .. controls (436.3702pt, -348.2934pt) and (477.0198pt, -307.2851pt) .. (511.2032pt, -247.5898pt) .. controls (532.2706pt, -208.0753pt) and (590.5034pt, -190.625pt) .. (584.5793pt, -171.4833pt) .. controls (578.6439pt, -152.3557pt) and (563.622pt, -145.9714pt) .. (514.8458pt, -145.5111pt) -- cycle}

\endinput