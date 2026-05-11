#include "AnalysisConfig.hpp"

#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

#include <ROOT/RDataFrame.hxx>
#include <TFile.h>
#include <TH1D.h>

namespace fs = std::filesystem;

namespace {

std::string require_config_path(int argc, char** argv) {
  for (int i = 1; i < argc; ++i) {
    std::string arg = argv[i];
    if (arg == "--help" || arg == "-h") {
      std::cout << "Usage: root-cpp-analysis --config /path/to/config.json\n";
      std::exit(0);
    }
    if (arg == "--config" && i + 1 < argc) {
      return argv[i + 1];
    }
  }
  throw std::runtime_error("Missing required argument: --config /path/to/config.json");
}

} // namespace

int main(int argc, char** argv) {
  try {
    const auto config_path = require_config_path(argc, argv);
    const auto config = load_config(config_path);

    if (!fs::exists(config.input.file)) {
      throw std::runtime_error("Input ROOT file does not exist: " + config.input.file);
    }

    const fs::path output_path(config.output.histogram_file);
    if (!output_path.parent_path().empty()) {
      fs::create_directories(output_path.parent_path());
    }

    ROOT::EnableImplicitMT();

    std::cout << "Input file: " << config.input.file << '\n';
    std::cout << "Tree:       " << config.tree << '\n';

    ROOT::RDataFrame df(config.tree, config.input.file);
    ROOT::RDF::RNode node(df);

    for (const auto& cut : config.cuts) {
      std::cout << "Applying cut " << cut.name << ": " << cut.expression << '\n';
      node = node.Filter(cut.expression, cut.name);
    }

    std::vector<ROOT::RDF::RResultPtr<TH1D>> histograms;
    histograms.reserve(config.histograms.size());

    for (const auto& hist : config.histograms) {
      std::cout << "Booking histogram " << hist.name << ": " << hist.variable << '\n';
      histograms.push_back(
        node.Histo1D(
          {hist.name.c_str(), hist.title.c_str(), hist.bins, hist.min, hist.max},
          hist.variable
        )
      );
    }

    std::cout << "Writing histograms to " << output_path << '\n';
    TFile output(config.output.histogram_file.c_str(), "RECREATE");
    for (auto& result : histograms) {
      result->Write();
    }
    output.Close();

    auto report = node.Report();
    std::cout << "Cut-flow report:\n";
    report->Print();

  } catch (const std::exception& exc) {
    std::cerr << "ERROR: " << exc.what() << '\n';
    return 2;
  }

  return 0;
}
