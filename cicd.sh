#!/bin/bash

set -e

# This script should be run automatically by the CI/CD

cd "$(dirname "$0")"

readonly webapps_dir=${1:?} out_html=${2:?}

################################################################################

dirs=$(find "$webapps_dir" -mindepth 2 -maxdepth 2 \
    -type f -name 'index.html' -printf '%h\n')
dirs=$(printf '%s' "$dirs" | LC_ALL=C sort)

################################################################################

echo "Generating $out_html"

:> "$out_html" # Empty file

# shellcheck disable=SC2129
cat <<EOF >> "$out_html"
<!doctype html>
<html>
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="color-scheme" content="light dark" />

    <title>Directory listing for /webapps/</title>

    <style type="text/css">
      :root {
        color-scheme: light dark;

        --link: #06f;
      }

      @media (prefers-color-scheme: dark) {
        :root {
          --link: #8bf;
        }
      }

      body,
      td,
      th {
        font-family: sans-serif;
      }

      a {
        color: var(--link);
        text-decoration: underline;
        cursor: pointer;
      }

      .text-minor {
        font-size: 14px;
        color: #888;
      }
    </style>
  </head>

  <body>
    <h1>Directory listing for /webapps/</h1>

    <hr />

    <ul>
      <li>&#x2B06;&#xFE0F; <a href="../">[parent directory]</a></li>
EOF

while IFS= read -r dir || [ -n "$dir" ]; do
    name=${dir##*/}

    echo "      <li>&#x1F4C1; <a href=\"$dir/\">$name</a></li>"
done < <(printf '%s' "$dirs") >> "$out_html"

cat <<EOF >> "$out_html"
    </ul>

    <hr />

    <p class="text-minor">
      Note: this page was <b>automatically generated</b> by a
      <a
        href="https://github.com/dmotte/webapps/blob/main/cicd.sh"
        target="_blank"
        ><b>custom script</b></a
      >.
    </p>
  </body>
</html>
EOF

echo "Formatting $out_html"

npx prettier -w "$out_html"

################################################################################

[ -z "$(git status -s)" ] || {
    echo 'There are some uncommitted changes' >&2
    git diff
    exit 1
}
