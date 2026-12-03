#!/bin/bash

# Construye el libro en PDF (LaTeX con XeLaTeX). El resultado queda en _build/pdf/book.pdf.
#
# Requisitos en macOS:
#   brew install --cask basictex        (o el instalador de https://tug.org/mactex/)
#   sudo tlmgr update --self
#   sudo tlmgr install latexmk capt-of ellipse fncychap framed needspace pict2e pgfplots bbm bbm-macros changepage rsfs \
#        tabulary titlesec varwidth wrapfig gnu-freefont xindy fontawesome5
# En Linux:
#   sudo apt install texlive-xetex texlive-latex-extra texlive-lang-spanish fonts-freefont-otf xindy latexmk

set -e
cd "$(dirname "$0")"

# BasicTeX y MacTeX instalan sus programas en /Library/TeX/texbin, que solo está en el PATH
# de los terminales abiertos después de instalarlos.
if [ -d /Library/TeX/texbin ]; then
    export PATH="/Library/TeX/texbin:$PATH"
fi

if ! command -v jupyter-book &> /dev/null; then
    echo "Error: jupyter-book no está instalado. Instálalo con 'pip install jupyter-book==1.0.4.post1'."
    exit 1
fi

if ! command -v xelatex &> /dev/null || ! command -v latexmk &> /dev/null; then
    echo "Error: falta LaTeX (xelatex o latexmk). Mira los requisitos al principio de este script."
    exit 1
fi

echo "Construyendo el libro en LaTeX y compilándolo con XeLaTeX..."
jupyter-book build . --builder pdflatex

mkdir -p _build/pdf
cp _build/latex/book.pdf _build/pdf/book.pdf
echo "PDF generado: _build/pdf/book.pdf"
