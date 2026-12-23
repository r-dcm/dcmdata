#' Dynamic Learning Maps (DLM) alternate assessment
#'
#' The Dynamic Learning Maps&reg; (DLM&reg;) assessments are large-scale
#' summative assessments for students with the most significant cognitive
#' disabilities, developed by Accessible Teaching, Learning, and Assessment
#' Systems ([ATLAS](https://atlas.ku.edu)) at the University of Kansas.
#' The assessments measure alternate content standards, called Essential
#' Elements, each of which is assessed at multiple levels of complexity. This
#' data set includes student responses to items aligned to one grade 4
#' mathematics Essential Element, M.EE.4.G.1, from the 2015--2016 to 2018--2019
#' administrations. These data were originally analyzed by Thompson and Nash
#' (2022) to demonstrate how diagnostic models can be used to evaluate the
#' structure of learning maps.
#'
#' @details
#' ## Essential Element and Linkage Levels
#'
#' M.EE.4.G.1 is a grade 4 mathematics Essential Element in the Geometry (G)
#' domain: Recognize parallel lines and intersecting lines. To provide all
#' students with access to grade-level academic content, each mathematics
#' Essential Element is available at five linkage levels. The Target level is
#' aligned to the Essential Element and represents the grade-level expectation
#' for students taking DLM assessments. Three precursor levels build toward the
#' Target, and the Successor level extends beyond it. For M.EE.4.G.1, the
#' linkage levels are:
#'
#' * Initial Precursor (`ip`): Recognize attributes or characteristics of an
#'   object (e.g., color, orientation, length).
#' * Distal Precursor (`dp`): Recognize a point.
#' * Proximal Precursor (`pp`): Recognize a line and a line segment.
#' * Target (`tr`): Recognize intersecting lines or line segments, and parallel
#'   lines or line segments.
#' * Successor (`sc`): Recognize perpendicular lines or line segments, and
#'   parallel line segments in a two-dimensional figure.
#'
#' The linkage levels are assumed to follow a linear hierarchy, such that a
#' level can only be mastered if all lower levels have also been mastered.
#' For the complete linkage level descriptions, see ATLAS (2021).
#'
#' ## Assessment Design
#'
#' DLM assessments are designed to align assessment content to each student's
#' knowledge, skills, and understandings. Educators complete the First Contact
#' survey, which includes questions about a student's subject matter knowledge
#' and expressive communication skills. Survey responses are used to place
#' students into one of four complexity bands (Foundational, Band 1, Band 2, or
#' Band 3, from lowest to highest), which determine the linkage level at which a
#' student starts the assessment.
#'
#' Because content is matched to the student, students often test on only one
#' linkage level for each Essential Element. `dlm_data` includes only students
#' who were assessed on more than one linkage level for M.EE.4.G.1. This
#' occurred in two ways. First, teachers could choose to assess a student on the
#' Essential Element multiple times, at different linkage levels. Second, the
#' spring 2018 and spring 2019 field tests assigned students content at a
#' linkage level adjacent to the level from their operational assessment.
#'
#' As a result, the data are sparse by design. Most students (1,059 of 1,101)
#' were assessed on exactly two linkage levels, and no student was assessed on
#' all five. Students responded to between 6 and 18 of the 34 items, and items
#' that were not administered to a student are recorded as `NA`. Students are
#' also not a random sample of all students who take DLM assessments. For
#' additional information on the sample, see Thompson and Nash (2022).
#'
#' @format `dlm_data` is a [tibble][tibble::tibble-package] containing DLM
#' response data with 1,101 rows and 35 variables.
#' * `student_id`: Respondent identifier.
#' * `39185`-`75511`: Dichotomous item responses to the 34 DLM items for the
#'   M.EE.4.G.1 Essential Element. A value of `1` indicates a correct response,
#'   a value of `0` indicates an incorrect response, and `NA` indicates the item
#'   was not administered to the student.
#'
#' @concept Learning Maps
#' @references Accessible Teaching, Learning, and Assessment Systems. (2021).
#' *Mini-map for M.EE.4.G.1*. University of Kansas.
#' \url{https://dynamiclearningmaps.org/sites/default/files/documents/Math_EEs/M.EE.4.G.1_Instructions.pdf}
#' @references Thompson, W. J., & Nash, B. (2022). A diagnostic framework for
#' the empirical evaluation of learning maps. *Frontiers in Education, 6*,
#' Article 714736. \doi{10.3389/feduc.2021.714736}
#'
#' @rdname dlm
#' @aliases dlm
"dlm_data"

#' @format `dlm_qmatrix` is a [tibble][tibble::tibble-package] that identifies
#' which linkage level is measured by each item. There are 34 items that measure
#' this Essential Element, and each item measures exactly one linkage level. The
#' `dlm_qmatrix` therefore has 34 rows and 6 variables:
#' * `item_id`: Item identifier, corresponds to `39185`-`75511` in `dlm_data`.
#' * `ip`, `dp`, `pp`, `tr`, `sc`: Dichotomous indicator for whether or not the
#'   linkage level is measured by each item. A value of `1` indicates the
#'   linkage level is measured by the item, and a value of `0` indicates the
#'   linkage level is not measured by the item.
#' @rdname dlm
"dlm_qmatrix"

#' @format `dlm_students` is a [tibble][tibble::tibble-package] containing
#' demographic information for each of the students in `dlm_data`, with 1,101
#' rows and 6 variables. To protect student privacy, some demographic values
#' have been suppressed so that each combination of `gender`, `race`,
#' `hispanic`, and `esol` includes at least 10 students. Suppressed values, and
#' values that were not originally reported, are recorded as `NA`. Therefore,
#' demographic counts differ slightly from those in Thompson and Nash (2022).
#' * `student_id`: Respondent identifier, corresponds to `student_id` in
#'   `dlm_data`.
#' * `gender`: Student gender (`Male`, `Female`).
#' * `race`: Student race (`White`, `African American`, `Two or More Races`,
#'   `Asian`, `American Indian`).
#' * `hispanic`: Whether or not the student is of Hispanic ethnicity (`No`,
#'   `Yes`).
#' * `esol`: English learner (EL) participation status
#'   (`Not EL eligible or monitored`, `EL eligible or monitored`).
#' * `final_band`: The student's complexity band (`Foundational`, `Band 1`,
#'   `Band 2`, `Band 3`). `Band 3` is included as a factor level, but no
#'   students in that band were assessed on multiple linkage levels for
#'   this Essential Element.
#' @rdname dlm
"dlm_students"
