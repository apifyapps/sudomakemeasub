require 'cgi'

# Draws a simple labelled placeholder image, used for mock data images and for
# images that fail to load (this replaces the shut-down placehold.it service).
module PlaceholderSvg
  module_function

  def render(text, width: 120, height: 120)
    label = CGI.escapeHTML(text.to_s[0, 40])
    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}" viewBox="0 0 #{width} #{height}">
        <rect width="100%" height="100%" fill="#e5e5e5"/>
        <text x="50%" y="50%" fill="#555" font-family="helvetica, arial, sans-serif" font-size="12" text-anchor="middle" dominant-baseline="middle">#{label}</text>
      </svg>
    SVG
  end
end
