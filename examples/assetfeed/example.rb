require "bundler/setup"
require "json"
require "net/http"
require "active_record"
require "neighbor"

ActiveRecord::Base.establish_connection adapter: "postgresql", database: "neighbor_test"
ActiveRecord::Schema.verbose = false
ActiveRecord::Schema.define do
  enable_extension "vector"

  create_table :documents, force: true do |t|
    t.text :content
    t.vector :embedding, limit: 1024
  end
end

class Document < ActiveRecord::Base
  has_neighbors :embedding
end

# https://assetfeed.com/models/embeddings/api
# input can be an array with 64 elements
def embed(input, input_type)
  url = "https://api.assetfeed.com/api/v1/models/embeddings"
  headers = {
    "Authorization" => "Bearer #{ENV.fetch("ASSETFEED_API_KEY")}",
    "Content-Type" => "application/json"
  }
  data = {
    input: input,
    model: "assetfeed/assetfeed-embed-v1",
    input_type: input_type
  }

  response = Net::HTTP.post(URI(url), data.to_json, headers).tap(&:value)
  JSON.parse(response.body)["data"].map { |v| v["embedding"] }
end

input = [
  "The dog is barking",
  "The cat is purring",
  "The bear is growling"
]
embeddings = embed(input, "document")

documents = []
input.zip(embeddings) do |content, embedding|
  documents << {content: content, embedding: embedding}
end
Document.insert_all!(documents)

query = "forest"
query_embedding = embed([query], "query")[0]
pp Document.nearest_neighbors(:embedding, query_embedding, distance: "cosine").first(5).map(&:content)
