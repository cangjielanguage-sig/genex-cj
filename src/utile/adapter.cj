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
import std.collection.{ ArrayList,HashMap }
import std.core.{ Greater,Less }

// 适配 字符串相关代码

// @brief UTF-32 字符串
public type U32string = ArrayList<UInt32>
protected func initU32str():U32string {
    return ArrayList<UInt32>([])
}
protected type Char32 = UInt32
protected type Char = Int8

protected func split(str:U32string,delimiter:Char32):Array<U32string>{
    let vec:ArrayList<U32string> = ArrayList<U32string>();
    var start:Int64 = 0;  
    var end:Int64 = 0;

    var idx:Int64 = 0
    for(element in str){
        if(element == delimiter){
            end = idx;
            vec.add(str.slice(start..end))
            start = idx + 1;
        }
        idx++
    }
    if(start < str.size){
        vec.add(str.slice(start..str.size))
    }
    return vec.toArray();
}
/**
* @brief 将UTF-32字符串转换为UTF-8
* @param str U32字符串
* @return 仓颉字符串
* @exception 若处于仓颉无法处理的范围将抛出异常
*/
public func u32string2String(str:U32string):String{
    var tmp:String = "";
    for(element in str){
        tmp += String(Rune(element))
    }
    return tmp;
}
/**
* @brief 将仓颉字符串转换为UTF-32
* @param str 仓颉字符串
* @return U32字符串
*/
public func string2U32string(str:String):U32string{
    let tmp:U32string = initU32str();
    for(e in str.toRuneArray()){
        tmp.add(UInt32(e));
    }
    return tmp;
}
protected func parse16(hex:String):Option<UInt64>{
    var result:UInt64 = 0;
    let hexDigitMap:HashMap<Rune, UInt64> = HashMap<Rune, UInt64>([
        (r"0", 0), (r"1", 1), (r"2", 2),(r"3", 3), (r"4", 4), (r"5", 5),(r"6", 6), (r"7", 7), (r"8", 8),
        (r"9", 9), (r"A", 10), (r"B", 11),(r"C", 12), (r"D", 13), (r"E", 14),(r"F", 15),
        (r"a", 10), (r"b", 11),(r"c", 12), (r"d", 13), (r"e", 14),(r"f", 15)
    ])
    
    for(e in hex.toRuneArray()){
        let digit:Option<UInt64> = hexDigitMap.get(e)
        if (!digit.isNone()) {
            // 将当前字符转换为对应的数值，并累加到结果中
            result = result * 16 + digit.getOrThrow();
        } else {
            return Option<UInt64>.None;
        }
    }
    return result;
}
protected func uIntToU32Str(int:UInt64):U32string{
    let arr:U32string = initU32str()
    for(utf8Char in int.toString().toRuneArray()){
        arr.add(UInt32(utf8Char))
    }
    return arr
}

// 适配 数值运算相关代码
protected func max<T>(lv:T,rv:T):T where T <: Greater<T>{
    if(lv > rv){
        return lv
    }else{
        return rv
    }
}
protected func min<T>(lv:T,rv:T):T where T <: Less<T>{
    if(lv < rv){
        return lv
    }else{
        return rv
    }
}


