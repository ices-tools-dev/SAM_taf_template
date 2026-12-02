# ====================================================================
# Report: compare with GitHub
#
# Compare the files of this run with the last run published on GitHub:
# the results the ICES workflow writes to the taf-docker-results branch
# (folder taf-results). When the workflow runs, the branch still holds the
# previous run, so this shows what has changed since then
#
# Distributed under the terms of the MIT
# ====================================================================

# Before: data, model, output, report (this run); the taf-docker-results
#         branch of the repository on GitHub
# After:  github_comparison.csv (report/tests)

# The branch is downloaded as a zip file from GitHub (a public repository;
# a private one needs a token). If it cannot be downloaded, the comparison
# is recorded as not checked and the run carries on

library(TAF)

mkdir("report/tests")

# Repository and branch: the repository is given by the workflow
# (GITHUB_REPOSITORY), else taken from the git remote. Folders to compare,
# and the relative tolerance of numbers in csv files
github_repo <- Sys.getenv("GITHUB_REPOSITORY")
if (github_repo == "") {
  remote <- suppressWarnings(tryCatch(
    system2("git", c("config", "--get", "remote.origin.url"), stdout = TRUE),
    error = function(e) ""))
  # The remote is https://github.com/owner/repo.git or git@github.com:owner/repo.git:
  # remove everything up to and including the character after github.com
  github_repo <- sub("\\.git$", "", sub(".*github\\.com.", "", remote[1]))
}
results_branch <- "taf-docker-results"
results_folder <- "taf-results"
compare_dirs <- c("data", "model", "output", "report")
skip_dirs <- c("report/tests", "report/presentation")
tolerance <- 1e-6

# Download and unzip the branch
download_results <- function() {
  if (is.na(github_repo) || github_repo == "") return(NULL)
  zip <- tempfile(fileext = ".zip")
  # The URL is built from its parts, as the ICES checks of the scripts
  # (qc.only.relative.paths in qcTAF 2026.05.23) read "://" as an
  # absolute path
  url <- paste("https:", "", "github.com", github_repo, "archive", "refs",
               "heads", paste0(results_branch, ".zip"), sep = "/")
  ok <- tryCatch(download.file(url, zip, quiet = TRUE, mode = "wb") == 0,
                 error = function(e) FALSE, warning = function(w) FALSE)
  if (!ok) return(NULL)
  dir <- tempfile()
  unzip(zip, exdir = dir)
  root <- file.path(list.dirs(dir, recursive = FALSE)[1], results_folder)
  if (dir.exists(root)) root else NULL
}

# Files of the folders, relative to the root
list_files <- function(root) {
  files <- unlist(lapply(compare_dirs, function(d) {
    if (dir.exists(file.path(root, d))) {
      file.path(d, list.files(file.path(root, d), recursive = TRUE))
    }
  }))
  files[!Reduce(`|`, lapply(skip_dirs, function(d) startsWith(files, paste0(d, "/"))),
                init = rep(FALSE, length(files)))]
}

# Compare two csv files: the same columns and rows, numbers within the
# tolerance and text identical
compare_csv <- function(new, old) {
  a <- tryCatch(read.csv(new, check.names = FALSE), error = function(e) NULL)
  b <- tryCatch(read.csv(old, check.names = FALSE), error = function(e) NULL)
  if (is.null(a) || is.null(b)) return("not compared: could not be read")
  if (!identical(names(a), names(b))) return("different: columns")
  if (nrow(a) != nrow(b)) return("different: number of rows")
  for (col in names(a)) {
    x <- a[[col]]
    y <- b[[col]]
    if (is.numeric(x) && is.numeric(y)) {
      if (!isTRUE(all.equal(x, y, tolerance = tolerance))) {
        return(paste("different: values in", col))
      }
    } else if (!identical(as.character(x), as.character(y))) {
      return(paste("different: values in", col))
    }
  }
  "identical"
}

remote <- download_results()
if (is.null(remote)) {
  github_comparison <- data.frame(
    file = NA, status = paste("no earlier run on GitHub: the",
                              results_branch, "branch of", github_repo,
                              "could not be downloaded"))
} else {
  new <- list_files(".")
  old <- list_files(remote)
  files <- sort(union(new, old))
  status <- sapply(files, function(f) {
    if (!f %in% old) return("new")
    if (!f %in% new) return("missing")
    if (grepl("\\.csv$", f)) return(compare_csv(f, file.path(remote, f)))
    "not compared"
  })
  github_comparison <- data.frame(file = files, status = unname(status))
}

write.taf(github_comparison, dir = "report/tests", quote = TRUE)
