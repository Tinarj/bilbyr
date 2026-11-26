# Load package functions
devtools::load_all()

# Generate hidden stringy dataset
hidden_stringy <- gen_hidden_stringy(
  n = 500,
  p = 10,
  pattern = "cubic",
  theta = pi / 20,
  seed = 918
)

# Save dataset
usethis::use_data(
  hidden_stringy,
  overwrite = TRUE
)
