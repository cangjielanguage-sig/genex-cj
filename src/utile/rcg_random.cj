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
package genex.utile

@OverflowWrapping//高位截断注解
private func rcgFun(seed:UInt32,index:UInt32,multiplier!:UInt32 = 1664525,increment!:UInt32 = 1013904223/*,modulus!:UInt32 = 0b01111111_11111111_11111111_11111111u32*/):Float64{
    var tmp:UInt32 = (seed + index) * (3081726954u32 + index) & 0b01111111_11111111_11111111_11111111u32;
    let num0:UInt32 = (tmp + ((1032547698u32 * index) << (index % 24u32)) * multiplier + increment) & 0b01111111_11111111_11111111_11111111u32;
    tmp = num0 * multiplier + increment;
    tmp = tmp & 0b01111111_11111111_11111111_11111111u32;
    return Float64(tmp) /*% modulus*/;
}

protected class RcgRandom{
    private let  seed:UInt32;
    private var idx:Int32 = -1;
    private let max:UInt32 = 0b01111111_11111111_11111111_11111111u32

    protected init() {
        this.seed = 0
    }
    protected init(seed:UInt32) {
        this.seed = seed
    }

    protected func random():Float64{
        this.idx++;
        let tmp:Float64 = rcgFun(seed,UInt32(idx)) / Float64(max);
        if(tmp > 0.995){
            return 1.0
        }else if(tmp < 0.01){
            return 0.0
        }else{
            return tmp;
        }
    }

    protected func setIdx(idxValue:UInt32):Bool{
        if(idxValue == 0){
            this.idx = -1i32;
        }else{
            this.idx = Int32(idxValue) - 1i32;
        }
        return true
    }

    protected func reset(){
        this.idx = -1;
    }

    protected func randomIdx(idxValue:UInt32):Float64{
        let tmp:Float64 = rcgFun(seed,idxValue) / Float64(max);
        if(tmp > 0.995){
            return 1.0
        }else if(tmp < 0.01){
            return 0.0
        }else{
            return tmp;
        }
    }
}