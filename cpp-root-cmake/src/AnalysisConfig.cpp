#include "AnalysisConfig.hpp"

#include <fstream>
#include <stdexcept>

#include <nlohmann/json.hpp>

using nlohmann::json;

AnalysisConfig load_config(const std::string& path) {
  std::ifstream input(path);
  if (!input) {
    throw std::runtime_error("Could not open config file: " + path);
  }

  json raw;
  input >> raw;

  AnalysisConfig config;
  config.tree = raw.at("tree").get<std::string>();
  config.input.file = raw.at("input").at("file").get<std::string>();
  config.output.histogram_file = raw.at("output").at("histogram_file").get<std::string>();

  for (const auto& item : raw.value("cuts", json::array())) {
    config.cuts.push_back(CutConfig{
      item.at("name").get<std::string>(),
      item.at("expression").get<std::string>()
    });
  }

  for (const auto& item : raw.at("histograms")) {
    config.histograms.push_back(HistogramConfig{
      item.at("name").get<std::string>(),
      item.value("title", item.at("name").get<std::string>()),
      item.at("variable").get<std::string>(),
      item.at("bins").get<int>(),
      item.at("min").get<double>(),
      item.at("max").get<double>()
    });
  }

  if (config.histograms.empty()) {
    throw std::runtime_error("Config must define at least one histogram");
  }

  return config;
}
