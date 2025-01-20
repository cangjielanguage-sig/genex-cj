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
import std.math.{ floor }
import std.collection.{ ArrayList }

public class cBase64{
    public static func encode(data:Array<Byte>):String{
        let dataByte:Int64 = data.size
        //编码表
        const encodTable:String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        //返回值
        var strEncode:ArrayList<Rune> = ArrayList<Rune>()
        let tmp:Array<Byte> = [0u8,0u8,0u8,0u8]
        var lineLen:Int64 = 0i64
        var idx:Int64 = 0
        for(i in 0..Int64(floor(Float64(dataByte) / 3.0))){
            tmp[1] = data[idx]
            idx++
            tmp[2] = data[idx]
            idx++
            tmp[3] = data[idx]
            idx++
            strEncode.append(Rune(encodTable[Int64(tmp[1] >> 2)]))
            strEncode.append(Rune(encodTable[Int64(((tmp[1] << 4) | (tmp[2] >> 4)) & 0x3F)]))
            strEncode.append(Rune(encodTable[Int64(((tmp[2] << 2) | (tmp[3] >> 6)) & 0x3F)]))
            strEncode.append(Rune(encodTable[Int64(tmp[3] & 0x3F)]))
            lineLen += 4
            if(lineLen == 76) {
                strEncode.appendAll("\r\n".toRuneArray());
                lineLen = 0;
            }
        }
        //对剩余数据进行编码
        let mod:Int64 = dataByte % 3;
        if(mod == 1){
            tmp[1] = data[idx]
            idx++
            strEncode.append(Rune(encodTable[Int64((tmp[1] & 0xFC) >> 2)]))
            strEncode.append(Rune(encodTable[Int64(((tmp[1] & 0x03) << 4))]))
            strEncode.appendAll("==".toRuneArray());
        }
        else if(mod == 2){
            tmp[1] = data[idx]
            idx++
            tmp[2] = data[idx]
            idx++
            strEncode.append(Rune(encodTable[Int64((tmp[1] & 0xFC) >> 2)]))
            strEncode.append(Rune(encodTable[Int64(((tmp[1] & 0x03) << 4) | ((tmp[2] & 0xF0) >> 4))]))
            strEncode.append(Rune(encodTable[Int64(((tmp[2] & 0x0F) << 2))]))
            strEncode.append(r'=');
        }

        return String(strEncode)
    } 
    public static func decode(data:String):Array<Byte>{
        let dataByte:Int64 = data.size
        //解码表
        const decodeTable:VArray<UInt8,$123> = [
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            62, // '+'
            0, 0, 0,
            63, // '/'
            52, 53, 54, 55, 56, 57, 58, 59, 60, 61, // '0'-'9'
            0, 0, 0, 0, 0, 0, 0,
            0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12,
            13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, // 'A'-'Z'
            0, 0, 0, 0, 0, 0,
            26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38,
            39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51 // 'a'-'z'
        ]
        //返回值
        let strDecode:ArrayList<Byte> = ArrayList<Byte>()
        var nValue:Int64;
        var i:Int64= 0;
        var idx = 0;

        while(i < dataByte){
            if(Rune(data[idx]) != r'\r' && Rune(data[idx]) != r'\n'){
                nValue = Int64(decodeTable[Int64(data[idx])]) << 18
                idx++
                nValue += Int64(decodeTable[Int64(data[idx])]) << 12
                idx++
                strDecode.append(UInt8((nValue & 0x00FF0000) >> 16))
                if (Rune(data[idx]) != r'='){
                    nValue += Int64(decodeTable[Int64(data[idx])]) << 6
                    idx++
                    strDecode.append(UInt8((nValue & 0x0000FF00) >> 8))
                    if (Rune(data[idx]) != r'='){
                        nValue += Int64(decodeTable[Int64(data[idx])])
                        idx++
                        strDecode.append(UInt8(nValue & 0x000000FF));
                    }
                }
                i += 4;
            }else{
                idx++
                i++
            }
        }
        return strDecode.toArray()
    } 
}