test_that("grouped_df and rowwise_df render as tables when rmarkdown is loaded", {
  skip_if_not_installed("rmarkdown")
  loadNamespace("rmarkdown")

  # Simulate loading printr after rmarkdown (as in rmarkdown::render())
  ns = asNamespace("printr")
  s3 = ns$.__NAMESPACE__.$S3methods
  knitr_ns = asNamespace("knitr")
  for (i in seq_len(nrow(s3))) {
    if (s3[i, 1L] == "knit_print") {
      fn = get(paste0("knit_print.", s3[i, 2L]), envir = ns)
      registerS3method("knit_print", s3[i, 2L], fn, envir = knitr_ns)
    }
  }

  render_obj = function(obj) {
    env = new.env(parent = globalenv())
    env$x = obj
    txt = c("```{r}", "x", "```")
    knitr::knit(text = txt, envir = env, quiet = TRUE)
  }

  grouped = structure(
    head(mtcars),
    class = c("grouped_df", "tbl_df", "tbl", "data.frame")
  )
  rowwise = structure(
    head(mtcars),
    class = c("rowwise_df", "tbl_df", "tbl", "data.frame")
  )

  out_grouped = render_obj(grouped)
  out_rowwise = render_obj(rowwise)

  expect_true(any(grepl("^\\|", unlist(strsplit(out_grouped, "\n")))))
  expect_true(any(grepl("^\\|", unlist(strsplit(out_rowwise, "\n")))))
})
