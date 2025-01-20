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
package genex.run_time.execute
import genex.run_time.param.{ run_timeParam }
import genex.run_time.fun_mgr.{ FunType }
import genex.run_time.type_ptr.{ TypePtr,PType }
import genex.global.{ CmdBase,CmdGnS }
import genex.utile.{ U32string,initU32str,TextRange,pair }
import std.collection.{ ArrayList }
import std.math.{ floor }

public func cmdGnS(rtPrm:run_timeParam,ncmd:CmdBase):Int64{
    let tPtr:TypePtr = rtPrm.stack[rtPrm.stack.size - 1];rtPrm.stack.remove(rtPrm.stack.size - 1);//获取栈顶内容

    let minMax:pair = (ncmd as CmdGnS).getOrThrow().data;
    let gCount:Int64 = Int64(floor(rtPrm.random.randomIdx(UInt32(rtPrm.i)) * Float64(minMax[1] - minMax[0]) + Float64(minMax[0])));

    let gStrData:U32string = initU32str();

    if(tPtr.ptype == PType.P_U32string/*STR*/){
        let dataPtr:U32string = (tPtr.ptr as U32string).getOrThrow();
        if(dataPtr.size > 0){// 仅循环生成非空字符串，空串无需处理
            for(i in 0..gCount){
                gStrData.appendAll(dataPtr)
            }
        }
    }else if(tPtr.ptype == PType.P_TextRange/*textRange*/){
        let dataPtr:TextRange = (tPtr.ptr as TextRange).getOrThrow();
        if(!dataPtr.isNull(rtPrm.MaxChar)){
            for(i in 0..gCount){
                gStrData.append(dataPtr.getRangeChar(rtPrm.MaxChar,{idx:Int64=>
                    return rtPrm.random.randomIdx(UInt32(idx + 1 + rtPrm.i + i));
                }));
            }
        }
    }

    rtPrm.stack.append(TypePtr(PType.P_U32string,gStrData));//新生成的结果也要置入栈中
    return 1;
}