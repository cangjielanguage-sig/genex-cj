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
package genex.global

protected enum VM_CMD{
    | CMD_UNKNOWN

    | CMD_PUSH_STR                           //入栈 字符串入栈(字符串以base64编码)
    | CMD_PUSH_RANGE                         //入栈 范围(用于生成指定范围内的字符)
    | CMD_PUSH_NRANGE                        //入栈 范围(数值范围)
    | CMD_GENERATE                           //生成 根据前面的内容生成一次文本
    | CMD_GN_S                               //生成 根据生成数量的限定和前面的内容生成内容(生成后重新入栈)
    | CMD_JUMP                               //跳跃指定条数指令
    | CMD_JP_R                               //随机跳跃指定指令或不跳跃
    | CMD_JP_GN                              //根据ID和范围初始化随机量，并前向跳跃指定步数，次数耗尽后不再向前跳跃
    | CMD_CALL                               //调用一个注册函数，并且传入参数（若函数未在运行时中注册，则不会生成任何数据）
    | CMD_STK_MERGE_S                        //栈合并开始标志
    | CMD_STK_MERGE_E                        //栈合并结束标志，开始合并范围内的内容

    | CMD_MAX

    protected const static func e2num(e:VM_CMD):UInt8{
        return match (e) {
            case CMD_UNKNOWN => 0
            case CMD_PUSH_STR => 1
            case CMD_PUSH_RANGE => 2
            case CMD_PUSH_NRANGE => 3
            case CMD_GENERATE => 4
            case CMD_GN_S => 5
            case CMD_JUMP => 6
            case CMD_JP_R => 7
            case CMD_JP_GN => 8
            case CMD_CALL => 9
            case CMD_STK_MERGE_S => 10
            case CMD_STK_MERGE_E => 11
            case CMD_MAX => 0xff
        }
    }
    protected const static func num2e(e:UInt8):VM_CMD{
        return match (e) {
            case 0 => CMD_UNKNOWN
            case 1 => CMD_PUSH_STR
            case 2 => CMD_PUSH_RANGE
            case 3 => CMD_PUSH_NRANGE
            case 4 => CMD_GENERATE
            case 5 => CMD_GN_S
            case 6 => CMD_JUMP
            case 7 => CMD_JP_R
            case 8 => CMD_JP_GN
            case 9 => CMD_CALL
            case 10 => CMD_STK_MERGE_S
            case 11 => CMD_STK_MERGE_E
            case _ => CMD_MAX
        }
    }
    protected operator func ==(right:VM_CMD):Bool{
        return e2num(this) == e2num(right);
    }
};