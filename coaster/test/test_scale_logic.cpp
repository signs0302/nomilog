// Run from the repository root:
// g++ -std=c++17 -Wall -Wextra -static -o test_scale_logic.exe coaster/test/test_scale_logic.cpp
// ./test_scale_logic.exe

#include "../firmware/nomilog_coaster/scale_logic.h"

#include <cmath>
#include <cstdint>
#include <iostream>

namespace scale = nomilog_scale;

int checks = 0;
int failures = 0;

#define CHECK(condition)                                                                                               \
  do {                                                                                                                 \
    ++checks;                                                                                                          \
    if (!(condition)) {                                                                                                \
      ++failures;                                                                                                      \
      std::cerr << "FAIL line " << __LINE__ << ": " #condition << '\n';                                             \
    }                                                                                                                  \
  } while (false)

bool near(double actual, double expected, double tolerance = 1e-9) {
  return std::fabs(actual - expected) <= tolerance;
}

void testSignExtension() {
  CHECK(scale::signExtend24(0x000000u) == 0);
  CHECK(scale::signExtend24(0x7FFFFFu) == 8388607);
  CHECK(scale::signExtend24(0x800000u) == -8388608);
  CHECK(scale::signExtend24(0xFFFFFFu) == -1);
}

void testHx711ResponseState() {
  scale::Hx711ResponseState state = {0, false};
  scale::Hx711ResponseTransition transition = scale::Hx711ResponseTransition::None;

  for (std::size_t i = 0; i < scale::HX711_NO_RESPONSE_LIMIT - 1; ++i) {
    transition = scale::updateHx711Response(state, false);
  }
  CHECK(transition == scale::Hx711ResponseTransition::None);
  CHECK(state.consecutiveLow == 19);
  CHECK(!state.notResponding);

  transition = scale::updateHx711Response(state, true);
  CHECK(transition == scale::Hx711ResponseTransition::None);
  CHECK(state.consecutiveLow == 0 && !state.notResponding);

  for (std::size_t i = 0; i < scale::HX711_NO_RESPONSE_LIMIT; ++i) {
    transition = scale::updateHx711Response(state, false);
  }
  CHECK(transition == scale::Hx711ResponseTransition::EnteredNoResponse);
  CHECK(state.consecutiveLow == 20);
  CHECK(state.notResponding);

  transition = scale::updateHx711Response(state, false);
  CHECK(transition == scale::Hx711ResponseTransition::None);
  CHECK(state.consecutiveLow == 20 && state.notResponding);

  transition = scale::updateHx711Response(state, true);
  CHECK(transition == scale::Hx711ResponseTransition::Recovered);
  CHECK(state.consecutiveLow == 0 && !state.notResponding);
}

void testWindowStats() {
  const int32_t even[scale::WINDOW_SIZE] = {7, -3, 12, 5, 1, 9, 4, 100, 6, 2};
  scale::WindowStats stats = scale::windowStats(even, scale::WINDOW_SIZE);
  CHECK(stats.valid);
  CHECK(stats.minimum == -3);
  CHECK(stats.maximum == 100);
  CHECK(near(stats.median, 5.5));

  const int32_t odd[] = {9, 1, 5};
  stats = scale::windowStats(odd, 3);
  CHECK(stats.valid);
  CHECK(stats.minimum == 1);
  CHECK(stats.maximum == 9);
  CHECK(near(stats.median, 5.0));
  CHECK(!scale::windowStats(nullptr, 0).valid);
}

void testWeightConversion() {
  CHECK(near(scale::weightGrams(1250.0, 1000.0, 2.5), 100.0));
  CHECK(near(scale::weightGrams(750.0, 1000.0, -2.5), 100.0));
  const int32_t stableValues[scale::WINDOW_SIZE] = {1000, 1001, 999, 1000, 1000, 1001, 999, 1000, 1000, 1000};
  scale::WindowStats stable = scale::windowStats(stableValues, scale::WINDOW_SIZE);
  CHECK(near(scale::spreadGrams(stable, -2.0), 1.0));
  CHECK(scale::isStable(stable, -2.0));
}

void testCalibration() {
  scale::CalibrationResult result = scale::calculateCalibration(120000.0, 100000.0, 200.0, 1000.0);
  CHECK(result.status == scale::CalibrationStatus::Ok);
  CHECK(near(result.countsPerGram, 100.0));

  result = scale::calculateCalibration(80000.0, 100000.0, 200.0, 1000.0);
  CHECK(result.status == scale::CalibrationStatus::Ok);
  CHECK(near(result.countsPerGram, -100.0));

  result = scale::calculateCalibration(120000.0, 100000.0, 0.0, 1000.0);
  CHECK(result.status == scale::CalibrationStatus::NonPositiveGrams);
  result = scale::calculateCalibration(120000.0, 100000.0, -5.0, 1000.0);
  CHECK(result.status == scale::CalibrationStatus::NonPositiveGrams);
  result = scale::calculateCalibration(100999.0, 100000.0, 200.0, 1000.0);
  CHECK(result.status == scale::CalibrationStatus::DifferenceTooSmall);
  result = scale::calculateCalibration(101000.0, 100000.0, 200.0, 1000.0);
  CHECK(result.status == scale::CalibrationStatus::Ok);
}

void testCommands() {
  scale::ParsedCommand command = scale::parseCommandLine("w");
  CHECK(command.type == scale::CommandType::ToggleWeight && command.error == scale::CommandError::None);
  command = scale::parseCommandLine("t");
  CHECK(command.type == scale::CommandType::Tare && command.error == scale::CommandError::None);
  command = scale::parseCommandLine("c 200");
  CHECK(command.type == scale::CommandType::Calibrate && command.error == scale::CommandError::None && near(command.grams, 200.0));
  command = scale::parseCommandLine("c 200.5");
  CHECK(command.type == scale::CommandType::Calibrate && command.error == scale::CommandError::None && near(command.grams, 200.5));
  command = scale::parseCommandLine("c");
  CHECK(command.type == scale::CommandType::Calibrate && command.error == scale::CommandError::MissingArgument);
  command = scale::parseCommandLine("c abc");
  CHECK(command.type == scale::CommandType::Calibrate && command.error == scale::CommandError::InvalidArgument);
  command = scale::parseCommandLine("c -5");
  CHECK(command.type == scale::CommandType::Calibrate && command.error == scale::CommandError::NonPositiveArgument);
  command = scale::parseCommandLine(" \t c 200.5  \t");
  CHECK(command.type == scale::CommandType::Calibrate && command.error == scale::CommandError::None && near(command.grams, 200.5));
  command = scale::parseCommandLine("s\r");
  CHECK(command.type == scale::CommandType::Status && command.error == scale::CommandError::None);
  command = scale::parseCommandLine("  \r");
  CHECK(command.type == scale::CommandType::Empty);
  command = scale::parseCommandLine("banana");
  CHECK(command.type == scale::CommandType::Unknown);
}

int main() {
  testSignExtension();
  testHx711ResponseState();
  testWindowStats();
  testWeightConversion();
  testCalibration();
  testCommands();
  if (failures != 0) {
    std::cerr << failures << " of " << checks << " checks failed\n";
    return 1;
  }
  std::cout << "All " << checks << " checks passed\n";
  return 0;
}
