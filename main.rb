require 'json'

activities = JSON.parse(ARGF.read, {symbolize_names: true})
