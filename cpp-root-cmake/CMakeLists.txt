cmake_minimum_required(VERSION 3.20)

project(root_cpp_analysis LANGUAGES CXX)

find_package(ROOT REQUIRED COMPONENTS RIO Tree Hist TreePlayer ROOTDataFrame)
find_package(nlohmann_json REQUIRED)

add_executable(root-cpp-analysis
  src/main.cpp
  src/AnalysisConfig.cpp
)

target_include_directories(root-cpp-analysis PRIVATE include)
target_compile_features(root-cpp-analysis PRIVATE cxx_std_17)

target_link_libraries(root-cpp-analysis PRIVATE
  ROOT::RIO
  ROOT::Tree
  ROOT::Hist
  ROOT::TreePlayer
  ROOT::ROOTDataFrame
  nlohmann_json::nlohmann_json
)

install(TARGETS root-cpp-analysis RUNTIME DESTINATION bin)
