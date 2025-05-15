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
package genex.runtime.execute
import genex.runtime.param.{ runtimeParam }
import genex.runtime.fun_mgr.{ FunType }
import genex.runtime.type_ptr.{ TypePtr,PType }
import genex.global.{ CmdBase,CmdCall }
import genex.utile.{ U32string,initU32str,TextRange,pair }
import std.collection.{ ArrayList }
import std.math.{ floor }

public func cmdGenerate(rtPrm:runtimeParam,ncmd:CmdBase):Int64{
    let tPtr:TypePtr = rtPrm.stack[rtPrm.stack.size - 1];rtPrm.stack.remove(at:rtPrm.stack.size - 1);//获取栈顶内容

    let gStrData:U32string = initU32str();

    if(tPtr.ptype == PType.P_U32string/*STR*/){
        let dataPtr:U32string = (tPtr.ptr as U32string).getOrThrow();
        gStrData.add(all:dataPtr);
    }else if(tPtr.ptype == PType.P_TextRange/*textRange*/){
        let dataPtr:TextRange = (tPtr.ptr as TextRange).getOrThrow();
        if(!dataPtr.isNull(rtPrm.MaxChar)){
            gStrData.add(dataPtr.getRangeChar(rtPrm.MaxChar,{idx:Int64=>
                return rtPrm.random.randomIdx(UInt32(idx + 1 + rtPrm.i));
            }));
        }
    }else if(tPtr.ptype == PType.P_NumRange/*NumRange*/){
        let dataPtr:(UInt32,UInt32) = (tPtr.ptr as pair).getOrThrow();
        let min:Float32 = Float32(dataPtr[0])
        let max:Float32 = Float32(dataPtr[1])
        for(utf8Char in UInt32(floor(Float32(rtPrm.random.randomIdx(UInt32(rtPrm.i))) * (max - min) + min)).toString().toRuneArray()){
            gStrData.add(UInt32(utf8Char))
        }
    }
    
    rtPrm.stack.add(TypePtr(PType.P_U32string,gStrData));//新生成的结果也要置入栈中
    return 1;
}