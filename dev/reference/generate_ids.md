# Generate unique identifiers

Create unique alphanumeric identifiers with a specified character length
and proportions of alpha and numeric characters.

## Usage

``` r
generate_ids(n, characters, prop_numeric = 1, n_attempt = n * 3)
```

## Arguments

- n:

  The number of unique identifiers to generate.

- characters:

  The number of characters to be included in each identifier.

- prop_numeric:

  The proportion of `characters` that should be numeric. The default is
  `1` (i.e., all numbers). If less than 1, identifiers will also include
  lowercase and uppercase letters.

- n_attempt:

  The number of allowed attempts for generating the requested number of
  identifiers. See details for more information.

## Value

A factor vector of length `n`.

## Details

When identifiers are long (e.g., `characters` \>= 10), it is slow and
computationally intensive to find all possible permutations of the
specified number of alpha and numeric characters. Therefore, identifiers
are generated one at a time by sampling the required number of
characters. This greatly increases efficiency, as we don't waste time
generating multiple millions of identifiers when we might only need a
few hundred. However, this means that it is possible we could generate
duplicate identifiers. The `n_attempt` argument allows us to control how
many identifiers we can generate in order to achieve our desired `n`
unique identifiers. If we fail to find `n` unique identifiers after
`n_attempt`, the function will error. For example, consider a request
for 1,000 identifiers, each with 2 characters and only using numbers.
With the number 0-9, there are only 100 possible two-character
permutations. Thus, after `n_attempt`, the function will fail as 1,000
unique identifiers cannot be found.

## Examples

``` r
generate_ids(n = 10, characters = 5)
#>  [1] 09874 83994 66203 03206 81619 79983 24935 04534 24196 66631
#> 10 Levels: 03206 04534 09874 24196 24935 66203 66631 79983 ... 83994
generate_ids(n = 100, characters = 10, prop_numeric = 0.5)
#>   [1] N3829WiEc7 W7Si87l85A L14x6i94aj 7635Cxg3tR x8Q3aa511A ay8Nc5018J
#>   [7] 503jW4gnA6 48U578zhaN 4Zi769n0Pw 2m98OdEE10 i90q275tHO 4H8O7Z28ah
#>  [13] 6i33qMS3Z9 5r9LaDn467 x0P0G013HW 0teF55d66Q tDO509nP67 0c42k27aiS
#>  [19] u068Jab24M K830w35eWj 38w13CiV3G 7kgi620So7 D304E34sNT Pf8486t8aw
#>  [25] nX069tC04q x2PM61t63x 4Yo4C1v6v3 o86Tsn2G71 A1n21A7c5p 1O433AD3QE
#>  [31] 9Yu8Ck737h j02oHO7j76 Gg1k2958YV 218ZDpZ03L 868s88HRDE PX80W0R62f
#>  [37] v90FmI02V3 X636siF9h5 J88b8V31fQ pP7LPJ9671 Ll638VU6S8 R93pc45F4g
#>  [43] 8G5ew1jc50 WUc991R2P4 9i9z3lht79 E56z911PpZ X455SN5K4A 3pA7n01wy3
#>  [49] 1S6fuK5w19 p6h4Ll890U z6Hg99nE96 56Ja1ca3E6 t7T30r1AF7 pl6n467jm7
#>  [55] w4I58rf5H6 IUsv9512z4 q0C9h27aM2 hz6ki5Q458 Og82K5M23g 29J8G12HoP
#>  [61] o6M2Ae53r2 248d1Wnk5w 93y7G46PRf D61vZ2O5S4 46KC7S6hs8 2X08twVa75
#>  [67] 21pZ0y52WU Tb58038koB nK0L6274Qg a0kKGa1699 M8f63ooQ59 N1ZG263SN5
#>  [73] q6u6v631Ay X4v91OVc31 7r7CN74C9K 218L1AXTW9 68b483bELS I1d4d8Q16z
#>  [79] 514yah9li4 10io8sd8N3 PM3G2T3R14 CL7PEH9201 p8giK963n1 23D3V0M4mz
#>  [85] 520aM6Wc9o 4K663IMb5f M29N5T7AS4 9XHUl98j90 Er41u4ZZ23 3h40B0kBy1
#>  [91] D8d31rBk46 Y0f5d4qm50 80Zub20jO7 6C9v0Hs8N4 zW8lYE7719 8N31uE6r1T
#>  [97] 9S935XXE4L za798fM30v B6Qcs5h209 qm98820NWO
#> 100 Levels: 0c42k27aiS 0teF55d66Q 10io8sd8N3 1O433AD3QE ... za798fM30v
```
