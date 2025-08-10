# Pagy initializer file
# frozen_string_literal: true

# When you are done customizing this file, you can remove this notice.

# Set the default items per page
Pagy::DEFAULT[:items] = 20

# Load the pagy extras
require "pagy/extras/bootstrap"
