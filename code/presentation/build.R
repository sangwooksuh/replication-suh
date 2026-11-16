# Run from any directory: Rscript --vanilla /path/to/code/presentation/build.R
args = commandArgs(trailingOnly = FALSE)
script = sub("^--file=", "", args[grepl("^--file=", args)])
root = normalizePath(file.path(dirname(script), "../.."))
setwd(root)
source("code/presentation/prepare_slides.R")
latex = unname(Sys.which("pdflatex"))
if (latex == "" && file.exists("/Library/TeX/texbin/pdflatex")) {
  latex = "/Library/TeX/texbin/pdflatex"
}
if (latex == "") stop("Install a LaTeX distribution containing pdflatex and Beamer.")
build_dir = tempfile("gdpr-beamer-")
dir.create(build_dir)
for (pass in 1:2) {
  status = system2(latex, c("-interaction=nonstopmode", "-halt-on-error",
    "-jobname=presentation", paste0("-output-directory=", shQuote(build_dir)),
    "code/presentation/slides.tex"),
    stdout = file.path(build_dir, paste0("pass", pass, ".txt")),
    stderr = file.path(build_dir, paste0("pass", pass, "-stderr.txt")))
  if (status != 0) {
    cat(readLines(file.path(build_dir, paste0("pass", pass, ".txt"))), sep = "\n")
    stop("LaTeX failed.")
  }
}
log = readLines(file.path(build_dir, "presentation.log"), warn = FALSE)
if (any(grepl("Overfull", log))) {
  cat(log[grepl("Overfull", log)], sep = "\n")
  stop("Slide overflow detected.")
}
dir.create("report", showWarnings = FALSE)
stopifnot(file.copy(file.path(build_dir, "presentation.pdf"),
                   "report/presentation.pdf", overwrite = TRUE))
cat("Created report/presentation.pdf\n")
