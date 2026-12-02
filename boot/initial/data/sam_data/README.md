# sam_data

Put the stock's Lowestoft files here, as `.dat` or `.txt`. `data_SAM.R`
reads them one by one with `read.ices()`:

- catch: `cn`, `cw`, `dw`, `lw`, `lf`
- biology: `sw`, `mo`, `nm`, `pf`, `pm`
- surveys: `survey`

Use the same file names as in `sam_data_example`, and set
`run_example <- FALSE` in `data_SAM.R`.
Then update the `sam_data` entry in `boot/DATA.bib` (year, period, title)
and run `taf.boot()` and `data.R`.
