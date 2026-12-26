#' Taylor Swift album evaluations
#'
#' This is a simulated data set in which music albums are the respondents. Each
#' album is evaluated on 21 items that measure three attributes of the album:
#' songwriting, production, and vocals. The data was simulated from the
#' loglinear cognitive diagnostic model (LCDM). The album names are real, but
#' the responses are entirely simulated and do not reflect actual reviews or
#' evaluations of any album.
#' Reproducible code for generating the simulated data is available in the
#' [GitHub repository](https://github.com/r-dcm/dcmdata) for this package.
#'
#' @details
#' The attributes correspond to the quality of an album's:
#' 1. Songwriting
#' 2. Production
#' 3. Vocals
#'
#' After simulating the item responses, album names were assigned to the
#' respondents. The 16 Taylor Swift albums were assigned to respondents based on
#' a desired profile and overall ability. Only respondents whose true profile
#' matched the profile estimated by an LCDM were eligible to be a Taylor Swift
#' album. All other respondents were randomly assigned the name of an album by
#' another artist, and their estimated profiles may differ from their true
#' profiles.
#'
#' @format `taylor_data` is a [tibble][tibble::tibble-package] containing
#' simulated response data with `r nrow(taylor_data)` rows and
#' `r ncol(taylor_data)` variables.
#' * `album`: Album name, which serves as the respondent identifier.
#' * `1`-`21`: Simulated dichotomous item responses to the 21 items.
#'
#' @examples
#' # responses for the Taylor Swift albums
#' head(taylor_data, n = 16)
#' @rdname taylor
#' @aliases taylor
"taylor_data"

#' @format `taylor_qmatrix` is a [tibble][tibble::tibble-package] that
#' identifies which attributes are measured by each item. There are 21 items
#' measuring 3 attributes. The `taylor_qmatrix` correspondingly is made up of
#' `r nrow(taylor_qmatrix)` rows and `r ncol(taylor_qmatrix)` variables.
#' * `item`: Item identifier, corresponds to `1`-`21` in `taylor_data`.
#' * `songwriting`, `production`, and `vocals`: Dichotomous indicator for
#'   whether or not the attribute is measured by each item. A value of `1`
#'   indicates the attribute is measured by the item and a value of `0`
#'   indicates the attribute is not measured by the item.
#' @rdname taylor
"taylor_qmatrix"
