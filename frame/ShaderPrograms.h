// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "SlangKitCompiler.h"

#include <string>
#include <vector>

namespace anari_webgpu {

std::vector<std::string> shaderProgramNames();

slangkit::Program shaderProgram(const std::string &name);

} // namespace anari_webgpu
