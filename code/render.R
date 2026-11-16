# Run from the repository root: Rscript --vanilla code/render.R
# The Rmd contains all estimation steps. This script only renders it.
args = commandArgs(trailingOnly = FALSE)
script_arg = args[grepl("^--file=", args)]
script_path = normalizePath(sub("^--file=", "", script_arg[1]))
root = dirname(dirname(script_path))

needed = c("rmarkdown", "knitr")
for (p in needed) {
  if (!requireNamespace(p, quietly = TRUE)) {
    stop(paste("Install the required package with install.packages('", p,
               "').", sep = ""))
  }
}

# RStudio ships Pandoc, but command-line R may not discover it on macOS.
if (!rmarkdown::pandoc_available()) {
  arch = if (grepl("aarch64|arm64", R.version$arch)) "aarch64" else "x86_64"
  pandoc_dir = file.path("/Applications/RStudio.app/Contents/Resources/app",
                        "quarto/bin/tools", arch)
  if (file.exists(file.path(pandoc_dir, "pandoc"))) {
    Sys.setenv(RSTUDIO_PANDOC = pandoc_dir)
    rmarkdown::find_pandoc(cache = FALSE)
  }
}
if (!rmarkdown::pandoc_available()) {
  stop("Pandoc is required. Install Pandoc or render through RStudio.")
}
if (Sys.which("pdflatex") == "") {
  stop("A LaTeX distribution with pdflatex is required for PDF output.")
}

rmarkdown::render(file.path(root, "code", "replication.Rmd"),
                  output_file = "report.pdf",
                  output_dir = file.path(root, "report"),
                  envir = new.env(parent = globalenv()), clean = TRUE)
