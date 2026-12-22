#ifndef NOMILOG_SCALE_LOGIC_H
#define NOMILOG_SCALE_LOGIC_H

#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstdlib>

namespace nomilog_scale {

constexpr std::size_t WINDOW_SIZE = 10;
constexpr double DEFAULT_COUNTS_PER_GRAM = 0.001 * 128.0 * 16777216.0 / 2000.0;
constexpr double STABLE_SPREAD_GRAMS = 2.0;
constexpr double MIN_CALIBRATION_GRAMS = 20.0;
constexpr std::size_t HX711_NO_RESPONSE_LIMIT = 20;

enum class Hx711ResponseTransition : uint8_t {
  None,
  EnteredNoResponse,
  Recovered,
};

struct Hx711ResponseState {
  std::size_t consecutiveLow;
  bool notResponding;
};

inline Hx711ResponseTransition updateHx711Response(Hx711ResponseState &state, bool datReturnedHigh) {
  if (datReturnedHigh) {
    bool recovered = state.notResponding;
    state.consecutiveLow = 0;
    state.notResponding = false;
    return recovered ? Hx711ResponseTransition::Recovered : Hx711ResponseTransition::None;
  }

  if (state.consecutiveLow < HX711_NO_RESPONSE_LIMIT) ++state.consecutiveLow;
  if (!state.notResponding && state.consecutiveLow == HX711_NO_RESPONSE_LIMIT) {
    state.notResponding = true;
    return Hx711ResponseTransition::EnteredNoResponse;
  }
  return Hx711ResponseTransition::None;
}

inline int32_t signExtend24(uint32_t raw) {
  raw &= 0x00FFFFFFu;
  return (raw & 0x00800000u) ? static_cast<int32_t>(raw) - 0x01000000 : static_cast<int32_t>(raw);
}

struct WindowStats {
  bool valid;
  double median;
  int32_t minimum;
  int32_t maximum;
};

inline WindowStats windowStats(const int32_t *values, std::size_t count) {
  if (values == nullptr || count == 0 || count > WINDOW_SIZE) return {false, 0.0, 0, 0};

  int32_t sorted[WINDOW_SIZE];
  int32_t minimum = values[0];
  int32_t maximum = values[0];
  for (std::size_t i = 0; i < count; ++i) {
    sorted[i] = values[i];
    if (values[i] < minimum) minimum = values[i];
    if (values[i] > maximum) maximum = values[i];
  }
  for (std::size_t i = 1; i < count; ++i) {
    int32_t value = sorted[i];
    std::size_t j = i;
    while (j > 0 && sorted[j - 1] > value) {
      sorted[j] = sorted[j - 1];
      --j;
    }
    sorted[j] = value;
  }

  double median;
  if ((count & 1u) != 0) {
    median = static_cast<double>(sorted[count / 2]);
  } else {
    median = (static_cast<double>(sorted[count / 2 - 1]) + static_cast<double>(sorted[count / 2])) / 2.0;
  }
  return {true, median, minimum, maximum};
}

inline double weightGrams(double rawMedian, double zeroPoint, double countsPerGram) {
  return (rawMedian - zeroPoint) / countsPerGram;
}

inline double spreadGrams(const WindowStats &stats, double countsPerGram) {
  return static_cast<double>(static_cast<int64_t>(stats.maximum) - static_cast<int64_t>(stats.minimum)) /
         std::fabs(countsPerGram);
}

inline bool isStable(const WindowStats &stats, double countsPerGram) {
  return stats.valid && std::isfinite(countsPerGram) && countsPerGram != 0.0 &&
         spreadGrams(stats, countsPerGram) <= STABLE_SPREAD_GRAMS;
}

enum class CalibrationStatus : uint8_t {
  Ok,
  NonPositiveGrams,
  DifferenceTooSmall,
  InvalidNumber,
};

struct CalibrationResult {
  CalibrationStatus status;
  double countsPerGram;
};

inline CalibrationResult calculateCalibration(double rawMedian, double zeroPoint, double grams,
                                              double minimumDifference) {
  if (!std::isfinite(rawMedian) || !std::isfinite(zeroPoint) || !std::isfinite(grams) ||
      !std::isfinite(minimumDifference)) {
    return {CalibrationStatus::InvalidNumber, 0.0};
  }
  if (grams <= 0.0) return {CalibrationStatus::NonPositiveGrams, 0.0};
  double difference = rawMedian - zeroPoint;
  if (std::fabs(difference) < std::fabs(minimumDifference)) {
    return {CalibrationStatus::DifferenceTooSmall, 0.0};
  }
  return {CalibrationStatus::Ok, difference / grams};
}

enum class CommandType : uint8_t {
  Empty,
  ToggleWeight,
  Tare,
  Calibrate,
  Status,
  ResetScale,
  Help,
  Unknown,
};

enum class CommandError : uint8_t {
  None,
  MissingArgument,
  InvalidArgument,
  NonPositiveArgument,
};

struct ParsedCommand {
  CommandType type;
  CommandError error;
  double grams;
};

inline bool commandSpace(char c) {
  return c == ' ' || c == '\t' || c == '\r' || c == '\n' || c == '\f' || c == '\v';
}

inline ParsedCommand parseCommandLine(const char *line) {
  if (line == nullptr) return {CommandType::Empty, CommandError::None, 0.0};
  const char *begin = line;
  while (*begin != '\0' && commandSpace(*begin)) ++begin;
  const char *end = begin;
  while (*end != '\0') ++end;
  while (end > begin && commandSpace(end[-1])) --end;
  if (begin == end) return {CommandType::Empty, CommandError::None, 0.0};

  if (end - begin == 1) {
    switch (*begin) {
      case 'w': return {CommandType::ToggleWeight, CommandError::None, 0.0};
      case 't': return {CommandType::Tare, CommandError::None, 0.0};
      case 'c': return {CommandType::Calibrate, CommandError::MissingArgument, 0.0};
      case 's': return {CommandType::Status, CommandError::None, 0.0};
      case 'x': return {CommandType::ResetScale, CommandError::None, 0.0};
      case '?': return {CommandType::Help, CommandError::None, 0.0};
      default: return {CommandType::Unknown, CommandError::None, 0.0};
    }
  }

  if (*begin != 'c' || !commandSpace(begin[1])) {
    return {CommandType::Unknown, CommandError::None, 0.0};
  }
  const char *argument = begin + 1;
  while (argument < end && commandSpace(*argument)) ++argument;
  if (argument == end) return {CommandType::Calibrate, CommandError::MissingArgument, 0.0};

  char *numberEnd = nullptr;
  double grams = std::strtod(argument, &numberEnd);
  if (numberEnd == argument) return {CommandType::Calibrate, CommandError::InvalidArgument, 0.0};
  while (numberEnd < end && commandSpace(*numberEnd)) ++numberEnd;
  if (numberEnd != end || !std::isfinite(grams)) {
    return {CommandType::Calibrate, CommandError::InvalidArgument, 0.0};
  }
  if (grams <= 0.0) return {CommandType::Calibrate, CommandError::NonPositiveArgument, grams};
  return {CommandType::Calibrate, CommandError::None, grams};
}

}  // namespace nomilog_scale

#endif
