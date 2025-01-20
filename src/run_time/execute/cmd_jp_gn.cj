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
import genex.global.{ CmdBase,CmdJpGN }
import genex.utile.{ U32string,initU32str,TextRange,pair }
import std.collection.{ ArrayList }
import std.math.{ floor }

public func cmdJpGn(rtPrm:run_timeParam,ncmd:CmdBase):Int64{
    let idMinMaxJp:Array<UInt64> = (ncmd as CmdJpGN).getOrThrow().data;
    
    var count:?Int64 = rtPrm.jumpTable.get(Int64(idMinMaxJp[0]));
    if(count.isNone()){//如果不存在，则初始化数量并跳跃回去执行
        //生成执行次数
        let gCount:Int64 = Int64(floor(rtPrm.random.randomIdx(UInt32(rtPrm.i)) * Float64(idMinMaxJp[2] - idMinMaxJp[1]) + Float64(idMinMaxJp[1])));
        if(gCount > 0){
            rtPrm.jumpTable.put(Int64(idMinMaxJp[0]),gCount - 1);
            return -Int64(idMinMaxJp[3]);
        }else{
            return 1;
        }
    }else{
        //如果存在，则对内部计数减少，等于0时跳出
        if(count == 0){
            rtPrm.jumpTable.remove(Int64(idMinMaxJp[0]));
            return 1;
        }else{
            rtPrm.jumpTable.put(Int64(idMinMaxJp[0]),count.getOrThrow() - 1);
            return -Int64(idMinMaxJp[3]);
        }
    }
}