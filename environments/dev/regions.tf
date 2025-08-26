/**
 * Copyright 2023 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

# tfdoc:file:description Compute short names for regions.

locals {
  # only map when the first character would not work
  _region_cardinal = {
    southeast = "se"
  }
  
  # only map when the first character would not work
  _region_geo = {
    australia = "o"
  }
  
  # Dynamic region shortname generation - works with any valid GCP region
  # Split region name into [geo, cardinal, number] tokens
  _current_region_tokens = regexall("(?:[a-z]+)|(?:[0-9]+)", local.project.region)
  
  # Generate shortname for current region
  region_shortname = join("", [
    # first token via geo alias map or first character
    lookup(local._region_geo, local._current_region_tokens[0], substr(local._current_region_tokens[0], 0, 1)),
    # second token via cardinal alias map or first character  
    lookup(local._region_cardinal, local._current_region_tokens[1], substr(local._current_region_tokens[1], 0, 1)),
    # region number as is
    local._current_region_tokens[2]
  ])
}