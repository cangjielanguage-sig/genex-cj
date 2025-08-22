/**
 * Copyright 2025 RaoZiJun
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */
package genex.config

protected const C_CHAR_MAX:UInt32 = 0x10FFFF;

// 平台位数会影响支持的字节码类型，JS中位运算按照32bit范围进行
// 此处配置64时，可以成功解析并运行64位字节码，但若字节码中数据超过32位范围，则会出现预期外的问题
// 只要在规则文本中指定生成数量时不超过32位最大值范围，则32位和64位的生成结果基本都可以保证处于32位有效范围内
// 32位的最大值为 0xffffffff ，通常也不会一次生成如此大量的数据（因此建议各语言平台都以32位为支持的最基本字节码）
// 在 Cangjie（仓颉）语言中，配置此项请通过 cjpm.toml 进行，例如：
// [package]
//  compile-option = "--cfg \"PLATFORM_BIT=32\""
// 支持的值包括 32 和 64

protected type VMruntimeRANGE = Int64