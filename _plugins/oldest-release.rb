require "jekyll"
require "net/http"
require "json"
require "uri"

Jekyll::Hooks.register :site, :post_read do |site|
  repo = site.config["repository"]
  next unless repo

  uri = URI("https://api.github.com/repos/#{repo}/releases?per_page=100")
  request = Net::HTTP::Get.new(uri)
  request["Accept"] = "application/vnd.github+json"
  request["User-Agent"] = "Jekyll"
  request["Authorization"] = "Bearer #{ENV["JEKYLL_GITHUB_TOKEN"]}" if ENV["JEKYLL_GITHUB_TOKEN"]

  response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
    http.request(request)
  end

  unless response.is_a?(Net::HTTPSuccess)
    Jekyll.logger.warn "Releases:", "GitHub API returned #{response.code}"
    next
  end

  releases = JSON.parse(response.body)
  site.data["oldest_release"] = releases.reverse.find { |release| !release["draft"] }
end
