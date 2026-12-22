# latexmk configuration for Japanese LaTeX documents.
# Used by VimTeX with uplatex + dvipdfmx (see .vim/conf.d/dein.conf/plugins/vimtex.vim).
$pdf_mode = 3;
$latex = 'uplatex -kanji=utf8 -no-guess-input-enc -synctex=1 -interaction=nonstopmode -file-line-error-style %O %S';
$latex_silent = 'uplatex -kanji=utf8 -no-guess-input-enc -synctex=1 -interaction=batchmode -file-line-error-style %O %S';
$bibtex = 'upbibtex %O %B';
$makeindex = 'upmendex %O -o %D %S';
$dvipdf = 'dvipdfmx %O -o %D %S';
