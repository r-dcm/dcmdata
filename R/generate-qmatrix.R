#' Generate a Q-matrix
#'
#' Generate a Q-matrix that defines which attributes are measured by each item.
#' The number of attributes measured by each item and the number of items
#' measuring each attribute can both be controlled, for example, to define the
#' conditions of a simulation study.
#'
#' @param n_items The total number of items.
#' @param n_attributes The number of attributes.
#' @param n_single The number of single-attribute items for each attribute.
#'   Every attribute is guaranteed to have at least this many items that measure
#'   only that attribute.
#' @param min_items The minimum number of items measuring each attribute. This
#'   includes both single-attribute items and items that measure the attribute
#'   along with other attributes.
#' @param max_attributes The maximum number of attributes measured by an item.
#'   The default is the length of `prob_attributes`. If `prob_attributes` is
#'   also not specified, items measure up to 2 attributes.
#' @param prob_attributes A vector of probabilities for the number of attributes
#'   measured by each of the remaining items (i.e., the items that are not
#'   included in `n_single`). The first value is the probability of measuring 1
#'   attribute, the second value is the probability of measuring 2 attributes,
#'   and so on. The probabilities must sum to 1. The default is an equal
#'   probability for 1 to `max_attributes` attributes.
#'
#' @details
#' The Q-matrix is generated in two parts. First, `n_single` items are created
#' for each attribute. Each of the remaining items is then assigned a target
#' attribute, with the items divided as evenly as possible across the
#' attributes. The number of attributes measured by each of these items is drawn
#' using `prob_attributes`, and any attributes in addition to the target are
#' chosen at random.
#'
#' The remaining items can also measure a single attribute. To have exactly
#' `n_single` single-attribute items for each attribute, use a probability of 0
#' for the first value of `prob_attributes`.
#'
#' If an attribute is measured by fewer than `min_items` items, the remaining
#' items are randomly redrawn until the minimum is met. When `min_items` is
#' high, this means that items may measure more attributes than would be
#' expected from `prob_attributes`.
#'
#' Results can be reproduced by calling [set.seed()] before generating a
#' Q-matrix.
#'
#' @returns A [tibble][tibble::tibble-package] with one row per item. The item
#'   identifier is in `item`, and there is one column for each attribute
#'   (`att1`, `att2`, etc.). Values are 1 if the item measures the attribute and
#'   0 otherwise. The single-attribute items from `n_single` are first, followed
#'   by the remaining items in order of their target attribute.
#' @seealso [generate_dcm_data()] to generate item responses.
#' @export
#'
#' @examples
#' generate_qmatrix(n_items = 10, n_attributes = 3)
#'
#' # Each attribute is measured by 2 single-attribute items, and is the target
#' # of 3 items that have a .8 probability of measuring 2 attributes and a .2
#' # probability of measuring 3 attributes
#' generate_qmatrix(
#'   n_items = 15,
#'   n_attributes = 3,
#'   n_single = 2,
#'   prob_attributes = c(0, 0.8, 0.2)
#' )
#'
#' # Each attribute is measured by at least 8 items
#' generate_qmatrix(
#'   n_items = 20,
#'   n_attributes = 4,
#'   min_items = 8,
#'   max_attributes = 3
#' )
generate_qmatrix <- function(
  n_items,
  n_attributes,
  n_single = 1,
  min_items = 1,
  max_attributes = NULL,
  prob_attributes = NULL
) {
  check_number_whole(n_items, min = 1)
  check_number_whole(n_attributes, min = 1)
  check_number_whole(n_single, min = 0)
  check_number_whole(min_items, min = 1)
  check_number_whole(
    max_attributes,
    min = 1,
    max = as.numeric(n_attributes),
    allow_null = TRUE
  )
  check_prob_attributes(prob_attributes, n_attributes, max_attributes)

  if (is.null(prob_attributes)) {
    max_attributes <- max_attributes %||% min(2, n_attributes)
    prob_attributes <- rep(1 / max_attributes, max_attributes)
  }
  check_item_counts(n_items, n_attributes, n_single, min_items, prob_attributes)

  single <- diag(1L, nrow = n_attributes)
  single <- single[rep(seq_len(n_attributes), each = n_single), , drop = FALSE]
  remaining <- draw_items(
    target = assign_targets(n_items - nrow(single), n_attributes),
    n_attributes = n_attributes,
    prob = prob_attributes,
    min_items = min_items - n_single
  )

  qmatrix <- rbind(single, remaining)
  colnames(qmatrix) <- paste0("att", seq_len(n_attributes))
  tibble(
    item = paste0("item_", seq_len(n_items)),
    tibble::as_tibble(qmatrix)
  )
}

check_prob_attributes <- function(
  prob_attributes,
  n_attributes,
  max_attributes,
  call = caller_env()
) {
  if (is.null(prob_attributes)) {
    return(invisible(NULL))
  }

  if (!is.numeric(prob_attributes) || length(prob_attributes) == 0) {
    cli::cli_abort(
      "{.arg prob_attributes} must be a numeric vector,
       not {obj_type_friendly(prob_attributes)}.",
      call = call
    )
  }

  is_prob <- !anyNA(prob_attributes) && all(prob_attributes >= 0)
  if (!is_prob || !isTRUE(all.equal(sum(prob_attributes), 1))) {
    cli::cli_abort(
      "{.arg prob_attributes} must be probabilities that sum to 1.",
      call = call
    )
  }

  n_prob <- length(prob_attributes)
  if (!is.null(max_attributes) && n_prob != max_attributes) {
    cli::cli_abort(
      c(
        "{.arg prob_attributes} must have one value for each number of
         attributes, from 1 to {.arg max_attributes}.",
        x = "{.arg prob_attributes} has {n_prob} value{?s}, but
             {.arg max_attributes} is {max_attributes}."
      ),
      call = call
    )
  }

  if (n_prob > n_attributes) {
    cli::cli_abort(
      c(
        "{.arg prob_attributes} can't have more values than the number of
         attributes.",
        x = "{.arg prob_attributes} has {n_prob} values, but
             {.arg n_attributes} is {n_attributes}."
      ),
      call = call
    )
  }

  invisible(NULL)
}

#' Check that a Q-matrix can meet the requested numbers of items
#' @noRd
check_item_counts <- function(
  n_items,
  n_attributes,
  n_single,
  min_items,
  prob_attributes,
  call = caller_env()
) {
  total_single <- n_single * n_attributes
  if (n_items < total_single) {
    cli::cli_abort(
      c(
        "{.arg n_items} must be at least {total_single} to have {n_single}
         single-attribute item{?s} per attribute, not {n_items}.",
        i = "Increase {.arg n_items} or decrease {.arg n_single}."
      ),
      call = call
    )
  }

  # items are spread across attributes, so this limit can always be reached
  most_attributes <- max(which(prob_attributes > 0))
  most_measured <- (n_items - total_single) * most_attributes
  limit <- n_single + most_measured %/% n_attributes
  if (min_items > limit) {
    cli::cli_abort(
      c(
        "There aren't enough items for each attribute to be measured by
         {min_items} item{?s}.",
        x = "The largest possible value of {.arg min_items} is {limit}.",
        i = "Increase {.arg n_items}, or allow items to measure more attributes
             with {.arg max_attributes} or {.arg prob_attributes}."
      ),
      call = call
    )
  }

  invisible(NULL)
}

#' Divide items across target attributes as evenly as possible
#' @noRd
assign_targets <- function(n, n_attributes) {
  extra <- sample.int(n_attributes, size = n %% n_attributes)
  sort(c(rep(seq_len(n_attributes), n %/% n_attributes), extra))
}

#' Draw the attributes measured by each item
#'
#' If the minimum is not met, items are redrawn one at a time. A new item is
#' kept unless it moves the Q-matrix further from the minimum. Generating an
#' entirely new Q-matrix each time would rarely succeed when the minimum is
#' high.
#'
#' @param target The target attribute for each item.
#' @param n_attributes The number of attributes.
#' @param prob The probability of measuring 1, 2, ... attributes.
#' @param min_items The minimum number of these items measuring each attribute.
#' @param max_redraws The number of items that can be redrawn.
#'
#' @returns An integer matrix with a row for each item and a column for each
#'   attribute.
#' @noRd
draw_items <- function(
  target,
  n_attributes,
  prob,
  min_items,
  max_redraws = 1e5,
  call = caller_env()
) {
  items <- matrix(0L, nrow = length(target), ncol = n_attributes)
  for (i in seq_along(target)) {
    items[i, ] <- draw_item(target[i], n_attributes, prob)
  }

  shortfall <- \(x) sum(pmax(min_items - x, 0))
  n_measured <- colSums(items)
  n_redraw <- 0
  while (shortfall(n_measured) > 0) {
    if (n_redraw >= max_redraws) {
      cli::cli_abort(
        c(
          "Could not generate a Q-matrix where every attribute is measured by
           {.arg min_items} items.",
          i = "Decrease {.arg min_items}, or increase the probability of
               measuring more attributes in {.arg prob_attributes}."
        ),
        call = call
      )
    }
    n_redraw <- n_redraw + 1

    i <- sample.int(length(target), size = 1)
    new_item <- draw_item(target[i], n_attributes, prob)
    new_measured <- n_measured - items[i, ] + new_item
    if (shortfall(new_measured) <= shortfall(n_measured)) {
      items[i, ] <- new_item
      n_measured <- new_measured
    }
  }

  items
}

#' Draw the attributes measured by one item
#' @noRd
draw_item <- function(target, n_attributes, prob) {
  n_measured <- sample.int(length(prob), size = 1, prob = prob)
  others <- setdiff(seq_len(n_attributes), target)
  # index `others`, because `sample()` treats a single number as a range
  others <- others[sample.int(length(others), size = n_measured - 1)]
  as.integer(seq_len(n_attributes) %in% c(target, others))
}
