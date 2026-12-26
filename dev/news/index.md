# Changelog

## dcmdata (development version)

- Added new simulated data of Taylor Swift album evaluations:
  `taylor_data`, `taylor_qmatrix`.

- Added new data from the Adaptive Content with Evidence-Based Diagnosis
  (ACED) evaluation study: `aced_data`, `aced_qmatrix`,
  `aced_mini_qmatrix`, `aced_students`
  ([\#3](https://github.com/r-dcm/dcmdata/issues/3)).

- Added new data from the Dynamic Learning Maps (DLM) alternate
  assessment: `dlm_data`, `dlm_qmatrix`, `dlm_students`.

- New
  [`generate_dcm_data()`](https://dcmdata.r-dcm.org/dev/reference/generate_dcm_data.md)
  generates simulated data sets from a
  [`dcmstan::dcm_specify()`](https://dcmstan.r-dcm.org/reference/dcm_specify.html)
  model specification. Parameter values are drawn from the prior
  distributions in the specification, and are returned with the data.
  This function requires dcmstan 0.1.2 or later.

- New
  [`generate_qmatrix()`](https://dcmdata.r-dcm.org/dev/reference/generate_qmatrix.md)
  generates a Q-matrix with a given number of items. The number of
  single-attribute items, the minimum number of items measuring each
  attribute, and the number of attributes measured by each item can all
  be controlled.

- dcmdata now requires R 4.1.0 or later.

## dcmdata 0.2.0

CRAN release: 2026-03-10

- Added new data from the Pathways for Instructionally Embedded
  Assessment (PIE) project: `pie_ft_data`, `pie_ft_qmatrix`,
  `pie_pilot_data`, `pie_pilot_qmatrix`.

- Added new data sets from the [Item Response
  Warehouse](https://itemresponsewarehouse.org/).

  - Fraction subtraction: `fraction_data`, `fraction_qmatrix`.
  - MCMI-III: `mcmi_data`, `mcmi_qmatrix`.
  - ROAR-PA: `roarpa_data`, `roarpa_qmatrix`.
  - TIMSS (2003): `timss03_data`, `timss03_qmatrix`.
  - TIMSS (2007): `timss07_data`, `timss07_skill_qmatrix`,
    `timss07_topic_qmatrix`, `timss07_domain_qmatrix`.

- Added a `NEWS.md` file to track changes to the package.
