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
package genex.compiler.generate
import genex.compiler.parser_param.{ ASTParam }
import genex.compiler.ast.{ Node,Expression,NodeType,NodeLLR,NodeBLR,ENodeLLRMode }
import genex.utile.{ U32string }
import genex.global.{ VM_CMD,CmdBase,CmdGnS,CmdJpGN,CmdPushNRange }
import std.collection.{ ArrayList }

public func generateLlr(astp:ASTParam,nd:Node,step:Int64):Unit{
    let nNode:NodeLLR = (nd as NodeLLR).getOrThrow();

    match(nNode.mod){
        case ENodeLLRMode.Comma =>{=>
            // {,} 模式
            let tmp:VM_CMD = astp.cmdObj.back().cmdType;
            if(!nNode.lv.isNone() && nNode.lv.getOrThrow().getType() == NodeType.NODE_BLR){
                let tmpBRL:NodeBLR = (nNode.lv.getOrThrow() as NodeBLR).getOrThrow();
                if(tmp == VM_CMD.CMD_STK_MERGE_E){
                    //删除原有的生成指令（仅删除默认生成的单次指令，若前面不是则保留）
                    //如果前面是自动生成的CMD_JP_GN指令，则替代之
                    astp.cmdObj.replace(astp.cmdObj.len() - 2,
                        CmdJpGN(
                            UInt64(tmpBRL.blrCountID),
                            UInt64(nNode.minLen),UInt64(nNode.maxLen),UInt64(astp.cmdObj.len() - tmpBRL.blrStartLen - 3)
                        )
                    );
                }else{
                    // 错误，BRL后跟范围限定时，必定为CMD_STK_MERGE_E
                }
            }else{
                //删除原有的生成指令（仅删除默认生成的单次指令，若前面不是则保留）
                //如果前面是自动生成的CMD_GENERATE指令，则替代之
                if(tmp == VM_CMD.CMD_GENERATE){
                    astp.cmdObj.pop();
                }
                //对前部分生成的内容进行反复
                astp.cmdObj.append(CmdGnS(UInt32(nNode.minLen),UInt32(nNode.maxLen)));
            }
        }()
        case ENodeLLRMode.Tilde =>{=>
            // {~} 模式
            //数值范围入栈
            astp.cmdObj.append(CmdPushNRange(UInt32(nNode.minLen),UInt32(nNode.maxLen)));
            //生成一次前面的内容
            astp.cmdObj.append(CmdBase(VM_CMD.CMD_GENERATE));
        }()
    }
    
}