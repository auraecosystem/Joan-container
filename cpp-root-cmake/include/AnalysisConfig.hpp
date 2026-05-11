#pragma once

#include <string>
#include <vector>

struct InputConfig {
  std::string file;
};

struct OutputConfig {
  std::string histogram_file;
};

struct CutConfig {
  std::string name;
  std::string expression;
};

struct HistogramConfig {
  std::string name;
  std::string title;
  std::string variable;
  int bins{};
  double min{};
  double max{};
};

struct AnalysisConfig {
  std::string tree;
  InputConfig input;
  OutputConfig output;
  std::vector<CutConfig> cuts;
  std::vector<HistogramConfig> histograms;
};

AnalysisConfig load_config(const std::string& path);
