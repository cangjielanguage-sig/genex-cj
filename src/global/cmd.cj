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
import genex.utile.{ cBase64,U32string,initU32str,TextRange,pair,split }
import std.collection.{ ArrayList }
import std.convert.{ Parsable }


const SEPARATOR:String = '~' //分隔符

//初始化端序值 1:小端序 2:大端序
const ENDIAN:UInt8 = if(((0x04030201 & 0b11111111_00000000_00000000_00000000) == 0x01)){
    1u8/*小端序*/
}else{
    2u8/*大端序*/
}
@When[PLATFORM_BIT == "64"]
const PlatformBit:Bool = true
@When[PLATFORM_BIT == "32"]
const PlatformBit:Bool = false

//端序反转
func reversalWordOrder(data:Array<Byte>,worldLen:Int64):Option<Array<Byte>>{
    if(data.size % worldLen != 0){
        return Option<Array<Byte>>.None;
    }
    let newData:Array<Byte> = data.clone();

    let stepLen:Int64 = data.size / worldLen;
    let worldStepLen:Int64 =  worldLen / 2;
    for(i in 0..stepLen){
        let start:Int64 = i * worldLen;
        for(j in 0..worldStepLen){
            let tmp:Byte = newData[start + j];
            newData[start + j] = newData[start + worldLen - j - 1];
            newData[start + worldLen - j - 1] = tmp;
        }
    }
    return newData;
}
func unicodeToByteArr(unicodeStr: U32string/* 32位无符号整形 */): Array<Byte> {
    let result:Array<Byte> = Array<Byte>(unicodeStr.size * 4,repeat:0);
    for(i in 0..unicodeStr.size){
        let u32v:UInt32 = unicodeStr[i];
        if(ENDIAN == 1/* 小端序 保留 */){
            result[i * 4] = UInt8((u32v & 0b11111111_00000000_00000000_00000000) >> 24);
            result[i * 4 + 1] = UInt8((u32v & 0b00000000_11111111_00000000_00000000) >> 16);
            result[i * 4 + 2] = UInt8((u32v & 0b00000000_00000000_11111111_00000000) >> 8);
            result[i * 4 + 3] = UInt8(u32v & 0b00000000_00000000_00000000_11111111);
        }else{//大端序->转小端序
            result[i * 4] = UInt8(u32v & 0b00000000_00000000_00000000_11111111);
            result[i * 4 + 1] = UInt8((u32v & 0b00000000_00000000_11111111_00000000) >> 8);
            result[i * 4 + 2] = UInt8((u32v & 0b00000000_11111111_00000000_00000000) >> 16);
            result[i * 4 + 3] = UInt8((u32v & 0b11111111_00000000_00000000_00000000) >> 24);
        }
    }
    return result;
}
func byteArrToUnicode(data: Array<Byte>): U32string {
    let result:U32string = initU32str();
    for(i in 0..data.size:4){
        if(ENDIAN == 2/* 大端序 保留 */){
            result.add(
                UInt32(data[i]) << 24 | UInt32(data[i + 1]) << 16 | UInt32(data[i + 2]) << 8 | UInt32(data[i + 3])
            );
        }else{//小端序->转大端序
            result.add(
                UInt32(data[i]) | UInt32(data[i + 1]) << 8 | UInt32(data[i + 2]) << 16 | UInt32(data[i + 3]) << 24
            );
        }
    }
    return result;
}
@When[PLATFORM_BIT == "64"]
func uInt64ToByteArr(unicodeStr: UInt64): Array<Byte> {
    var result:Array<Byte> = Array<Byte>(8,repeat:0);
    if(ENDIAN == 1/* 小端序 保留 */){
        result[0] = UInt8((unicodeStr & 0b11111111_00000000_00000000_00000000_00000000_00000000_00000000_00000000) >> 56);
        result[1] = UInt8((unicodeStr & 0b00000000_11111111_00000000_00000000_00000000_00000000_00000000_00000000) >> 48);
        result[2] = UInt8((unicodeStr & 0b00000000_00000000_11111111_00000000_00000000_00000000_00000000_00000000) >> 40);
        result[3] = UInt8((unicodeStr & 0b00000000_00000000_00000000_11111111_00000000_00000000_00000000_00000000) >> 32);
        result[4] = UInt8((unicodeStr & 0b00000000_00000000_00000000_00000000_11111111_00000000_00000000_00000000) >> 24);
        result[5] = UInt8((unicodeStr & 0b00000000_00000000_00000000_00000000_00000000_11111111_00000000_00000000) >> 16);
        result[6] = UInt8((unicodeStr & 0b00000000_00000000_00000000_00000000_00000000_00000000_11111111_00000000) >> 8);
        result[7] = UInt8(unicodeStr & 0b00000000_00000000_00000000_00000000_00000000_00000000_00000000_11111111);
    }else{//大端序->小端序
        result[0] = UInt8(unicodeStr & 0b00000000_00000000_00000000_00000000_00000000_00000000_00000000_11111111);
        result[1] = UInt8((unicodeStr & 0b00000000_00000000_00000000_00000000_00000000_00000000_11111111_00000000) >> 8);
        result[2] = UInt8((unicodeStr & 0b00000000_00000000_00000000_00000000_00000000_11111111_00000000_00000000) >> 16);
        result[3] = UInt8((unicodeStr & 0b00000000_00000000_00000000_00000000_11111111_00000000_00000000_00000000) >> 24);
        result[4] = UInt8((unicodeStr & 0b00000000_00000000_00000000_11111111_00000000_00000000_00000000_00000000) >> 32);
        result[5] = UInt8((unicodeStr & 0b00000000_00000000_11111111_00000000_00000000_00000000_00000000_00000000) >> 40);
        result[6] = UInt8((unicodeStr & 0b00000000_11111111_00000000_00000000_00000000_00000000_00000000_00000000) >> 48);
        result[7] = UInt8((unicodeStr & 0b11111111_00000000_00000000_00000000_00000000_00000000_00000000_00000000) >> 56);
    }
    return result;
}
@When[PLATFORM_BIT == "32"]
func uInt64ToByteArr(unicodeStr: UInt64): Array<Byte> {
    let result:Array<Byte> = Array<Byte>(4,repeat:0);
    if(ENDIAN == 1/* 小端序 保留 */){
        result[0] = UInt8((unicodeStr & 0b11111111_00000000_00000000_00000000) >> 24);
        result[1] = UInt8((unicodeStr & 0b00000000_11111111_00000000_00000000) >> 16);
        result[2] = UInt8((unicodeStr & 0b00000000_00000000_11111111_00000000) >> 8);
        result[3] = UInt8(unicodeStr & 0b00000000_00000000_00000000_11111111);
    }else{//大端序->小端序
        result[0] = UInt8(unicodeStr & 0b00000000_00000000_00000000_11111111);
        result[1] = UInt8((unicodeStr & 0b00000000_00000000_11111111_00000000) >> 8);
        result[2] = UInt8((unicodeStr & 0b00000000_11111111_00000000_00000000) >> 16);
        result[3] = UInt8((unicodeStr & 0b11111111_00000000_00000000_00000000) >> 24);
    }
    return result;
}
@When[PLATFORM_BIT == "64"]
func byteArrToUInt64(data:Array<Byte>):UInt64{
    return if(ENDIAN == 2/* 大端序 保留 */){
        UInt64(data[0]) << 56 | UInt64(data[1]) << 48 | UInt64(data[2]) << 40 | UInt64(data[3]) << 32 | UInt64(data[4]) << 24 | UInt64(data[5]) << 16 | UInt64(data[6]) << 8 | UInt64(data[7]);
    }else{//大端序->转小端序
        UInt64(data[0]) | UInt64(data[1]) << 8 | UInt64(data[2]) << 16 | UInt64(data[3]) << 24 | UInt64(data[4]) << 32 | UInt64(data[5]) << 40 | UInt64(data[6]) << 48 | UInt64(data[7]) << 56;
    }
}
@When[PLATFORM_BIT == "32"]
func byteArrToUInt64(data:Array<Byte>):UInt64{
    return if(ENDIAN == 2/* 大端序 保留 */){
        UInt64(data[0]) << 24 | UInt64(data[1]) << 16 | UInt64(data[2]) << 8 | UInt64(data[3]);
    }else{//大端序->转小端序
        UInt64(data[0]) | UInt64(data[1]) << 8 | UInt64(data[2]) << 16 | UInt64(data[3]) << 24;
    }
}

open protected class CmdBase{
    protected let cmdType:VM_CMD;
    protected init(tp:VM_CMD){
        this.cmdType = tp;
    }
    protected open func convert2str():String{
        return this.getType2Str() + "~";
    };
    protected func getType2Str():String{
        return cBase64.encode([VM_CMD.e2num(this.cmdType)])[0..2];
    }
};

// ---- PUSH_STR
protected class CmdPushStr <: CmdBase{
    protected init(str:U32string){
        super(VM_CMD.CMD_PUSH_STR);
        this.data = str;
    }

    protected let data:U32string;

    protected func convert2str():String{
        return this.getType2Str() + "~" + cBase64.encode(unicodeToByteArr(this.data)) + "~";
    }
};
// ---- PUSH_RANGE
protected class CmdPushRange <: CmdBase{
    protected init(trg:TextRange){
        super(VM_CMD.CMD_PUSH_RANGE);
        this.data = trg;
    };

    protected let data:TextRange;

    protected func convert2str():String{
        return this.getType2Str() + "~" + cBase64.encode(unicodeToByteArr(this.data.range2str())) + "~";
    }
};
// ---- PUSH_NRANGE
protected class CmdPushNRange <: CmdBase{
    protected init(low:UInt32,high:UInt32){
        super(VM_CMD.CMD_PUSH_NRANGE)
        this.data = (low,high);
    }

    protected let data:pair;

    protected func convert2str():String{
        return this.getType2Str() + "~" + cBase64.encode(uInt64ToByteArr(UInt64(this.data[0]))) + "~" + cBase64.encode(uInt64ToByteArr(UInt64(this.data[1]))) + "~";
    }
};
// ---- CMD_GN_S
protected class CmdGnS <: CmdBase{
    protected init(low:UInt32,high:UInt32){
        super(VM_CMD.CMD_GN_S)
        this.data = (low,high);
    }

    protected let data:pair;

    protected func convert2str():String{
        return this.getType2Str() + "~" + cBase64.encode(uInt64ToByteArr(UInt64(this.data[0]))) + "~" + cBase64.encode(uInt64ToByteArr(UInt64(this.data[1]))) + "~";
    }
};
// ---- CMD_JUMP
protected class CmdJump <: CmdBase{
    protected init(jump:UInt64){
        super(VM_CMD.CMD_JUMP)
        this.data = jump;
    }

    protected let data:UInt64;

    protected func convert2str():String{
        return this.getType2Str() + "~" + cBase64.encode(uInt64ToByteArr(this.data)) + "~";
    }
};
// ---- CMD_JP_R
protected class CmdJpR <: CmdBase{
    protected init(jump:UInt64){
        super(VM_CMD.CMD_JP_R)
        this.data = jump;
    }

    protected let data:UInt64;

    protected func convert2str():String{
        return this.getType2Str() + "~" + cBase64.encode(uInt64ToByteArr(this.data)) + "~";
    }
};
// ---- CMD_JP_GN
protected class CmdJpGN <: CmdBase{
    protected init(id:UInt64,min:UInt64,max:UInt64,front:UInt64){
        super(VM_CMD.CMD_JP_GN)
        this.data = [id,min,max,front]
    }

    protected let data:Array<UInt64>;

    protected func convert2str():String{
        return this.getType2Str() + "~" + 
            cBase64.encode(uInt64ToByteArr(this.data[0])) + "~" + 
            cBase64.encode(uInt64ToByteArr(this.data[1])) + "~" + 
            cBase64.encode(uInt64ToByteArr(this.data[2])) + "~" + 
            cBase64.encode(uInt64ToByteArr(this.data[3])) + "~";
    }
};
// ---- PUSH_CALL
protected class CmdCall <: CmdBase{
    protected init(trg:Array<U32string>){
        super(VM_CMD.CMD_CALL)
        let tmpArr:ArrayList<U32string> = ArrayList<U32string>()
        for(e in trg){
            tmpArr.add(e.clone())
        }
        this.data = tmpArr.toArray()
    }

    protected let data:Array<U32string>;

    protected func convert2str():String{
        let tmp:U32string = initU32str();
        for (element in this.data) {
            tmp.add(all:element)
            tmp.add(0x2C/*','*/)
        }
        return this.getType2Str() + "~" + cBase64.encode(unicodeToByteArr(tmp)) + "~";
    }
};

public class CmdManager{
    private let vCmd:ArrayList<CmdBase> = ArrayList<CmdBase>();
    protected init(){
    }
    protected init(strCode:String){
        this.setStr2Data(strCode);
    }

    protected func replace(idx:Int64,cmd:CmdBase){
        this.vCmd[idx] = cmd;
    }
    protected func insert(idx:Int64,cmd:CmdBase){
        this.vCmd.add(cmd,at:idx)
    }
    protected func append(cmd:CmdBase){
        this.vCmd.add(cmd);
    }
    protected func pop(){
        this.vCmd.remove(at:this.vCmd.size - 1);
    }
    protected func remove(idx:Int64){
        this.vCmd.remove(at:idx);
    }
    protected func clear(){
        this.vCmd.clear()
    }
    protected func len():Int64{
        return this.vCmd.size;
    }

    protected func back():CmdBase{
        return this.vCmd[this.vCmd.size - 1];
    }
    protected func get(idx:Int64):CmdBase{
        return this.vCmd[idx];
    }

    protected func getData2Str():String{
        var data:String = "";
        for(e in vCmd){
            data += e.convert2str();
        }
        //data.pop_back();//最后一个一定是 '~'，所以可以省略，不影响分割
        return CmdManager.compress(data);
    }
    protected func setStr2Data(strCode:String){
        this.clear();
        let list:ArrayList<String>;
        var data:String = strCode;
        data = CmdManager.decompression(data);
        list = ArrayList<String>(data.split('~'));//分割文本
        if(list[list.size - 1] == ""){
            list.remove(at:list.size - 1);
        }

        let len:Int64 = list.size;
        var i:Int64 = 0;
        while(i < len){
            list[i] += "==";
            let data:Array<Byte> = cBase64.decode(list[i]);
            var cmdType:VM_CMD = VM_CMD.num2e(data[0]);
            
            if(
                cmdType == VM_CMD.CMD_STK_MERGE_S ||
                cmdType == VM_CMD.CMD_STK_MERGE_E ||
                cmdType == VM_CMD.CMD_GENERATE
            ){
                vCmd.add(CmdBase(cmdType));
            }else if(
                cmdType == VM_CMD.CMD_PUSH_STR
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr:Option<Array<Byte>> = reversalWordOrder(data0,4);
                    if(!cacptr.isNone()){
                        vCmd.add(CmdPushStr(byteArrToUnicode(cacptr.getOrThrow())));
                    }
                }else{
                    vCmd.add(CmdPushStr(byteArrToUnicode(data0)));
                }
                i++;
            }else if(
                cmdType == VM_CMD.CMD_PUSH_RANGE
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr:Option<Array<Byte>> = reversalWordOrder(data0,4);
                    if(!cacptr.isNone()){
                        let tmpObj = TextRange();
                        tmpObj.str2range(byteArrToUnicode(cacptr.getOrThrow()));
                        vCmd.add(CmdPushRange(tmpObj));
                    }
                }else{
                    let tmpObj = TextRange();
                    tmpObj.str2range(byteArrToUnicode(data0));
                    vCmd.add(CmdPushRange(tmpObj));
                }
                i++;
            }else if(
                cmdType == VM_CMD.CMD_PUSH_NRANGE
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                let data1:Array<Byte> = cBase64.decode(list[i + 2]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr0:Option<Array<Byte>> = reversalWordOrder(data0,if(PlatformBit){8}else{4});
                    let cacptr1:Option<Array<Byte>> = reversalWordOrder(data1,if(PlatformBit){8}else{4});
                    if(!cacptr0.isNone() && !cacptr1.isNone()){
                        let v1 = byteArrToUInt64(cacptr0.getOrThrow());
                        let value1 = UInt32(byteArrToUInt64(cacptr0.getOrThrow()));
                        let value2 = UInt32(byteArrToUInt64(cacptr1.getOrThrow()))
                        let tmp:CmdPushNRange = CmdPushNRange(value1,value2)
                        vCmd.add(tmp);
                    }
                }else{
                    vCmd.add(CmdPushNRange(UInt32(byteArrToUInt64(data0)),UInt32(byteArrToUInt64(data1))));
                }
                i+=2;
            }else if(
                cmdType == VM_CMD.CMD_GN_S
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                let data1:Array<Byte> = cBase64.decode(list[i + 2]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr0:Option<Array<Byte>> = reversalWordOrder(data0,if(PlatformBit){8}else{4});
                    let cacptr1:Option<Array<Byte>> = reversalWordOrder(data1,if(PlatformBit){8}else{4});
                    if(!cacptr0.isNone() && !cacptr1.isNone()){
                        let v1 = byteArrToUInt64(cacptr0.getOrThrow());
                        let value1 = UInt32(byteArrToUInt64(cacptr0.getOrThrow()));
                        let value2 = UInt32(byteArrToUInt64(cacptr1.getOrThrow()))
                        let tmp:CmdGnS = CmdGnS(value1,value2)
                        vCmd.add(tmp);
                    }
                }else{
                    vCmd.add(CmdGnS(UInt32(byteArrToUInt64(data0)),UInt32(byteArrToUInt64(data1))));
                }
                i+=2;
            }else if(
                cmdType == VM_CMD.CMD_JUMP
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr:Option<Array<Byte>> = reversalWordOrder(data0,if(PlatformBit){8}else{4});
                    if(!cacptr.isNone()){
                        vCmd.add(CmdJump(byteArrToUInt64(cacptr.getOrThrow())));
                    }
                }else{
                    vCmd.add(CmdJump(byteArrToUInt64(data0)));
                }
                i++;
            }else if(
                cmdType == VM_CMD.CMD_JP_R
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr:Option<Array<Byte>> = reversalWordOrder(data0,if(PlatformBit){8}else{4});
                    if(!cacptr.isNone()){
                        vCmd.add(CmdJpR(byteArrToUInt64(cacptr.getOrThrow())));
                    }
                }else{
                    vCmd.add(CmdJpR(byteArrToUInt64(data0)));
                }
                i++;
            }else if(
                cmdType == VM_CMD.CMD_JP_GN
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                let data1:Array<Byte> = cBase64.decode(list[i + 2]);
                let data2:Array<Byte> = cBase64.decode(list[i + 3]);
                let data3:Array<Byte> = cBase64.decode(list[i + 4]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr0:Option<Array<Byte>> = reversalWordOrder(data0,if(PlatformBit){8}else{4});
                    let cacptr1:Option<Array<Byte>> = reversalWordOrder(data1,if(PlatformBit){8}else{4});
                    let cacptr2:Option<Array<Byte>> = reversalWordOrder(data2,if(PlatformBit){8}else{4});
                    let cacptr3:Option<Array<Byte>> = reversalWordOrder(data3,if(PlatformBit){8}else{4});
                    if(!cacptr0.isNone() && !cacptr1.isNone() && !cacptr2.isNone() && !cacptr3.isNone()){
                        vCmd.add(CmdJpGN(byteArrToUInt64(cacptr0.getOrThrow()),byteArrToUInt64(cacptr1.getOrThrow()),byteArrToUInt64(cacptr2.getOrThrow()),byteArrToUInt64(cacptr3.getOrThrow())));
                    }
                }else{
                    vCmd.add(CmdJpGN(byteArrToUInt64(data0),byteArrToUInt64(data1),byteArrToUInt64(data2),byteArrToUInt64(data3)));
                }
                i+=4;
            }else if(
                cmdType == VM_CMD.CMD_CALL
            ){
                let data0:Array<Byte> = cBase64.decode(list[i + 1]);
                if(ENDIAN == 2/*当前为大端序，将小端序编码翻转回大端序*/){
                    let cacptr:Option<Array<Byte>> = reversalWordOrder(data0,4);
                    if(!cacptr.isNone()){
                        vCmd.add(CmdCall(split(byteArrToUnicode(cacptr.getOrThrow()),0x2C/*','*/)));
                    }
                }else{
                    vCmd.add(CmdCall(split(byteArrToUnicode(data0),0x2C/*','*/)));
                }
                i++;
            }
            i++;
        }
    }

    // 压缩
    private static func compress(data:String):String{
        var lastChar:Rune = r'\0';
        var count:Int64 = 0;
        var isET:Int64 = 0;
        var jumpO:Bool = false;
        let dataTmp:ArrayList<Rune> = ArrayList(data.toRuneArray());
        for(i in (dataTmp.size - 1)..0:-1){
            if(dataTmp[i] == r'=' && i + 1 < dataTmp.size && dataTmp[i+1] == r'+'){
                dataTmp.remove(i..i+2);
                dataTmp.add(r'*', at:i)
                isET = 2;
                jumpO = true;
            }else if(dataTmp[i] == r'=' && i + 1 < dataTmp.size && dataTmp[i+1] == r'~'){
                dataTmp.remove(i..i+2);
                dataTmp.add(r'+', at:i)
                isET = 1;
                jumpO = true;
            }else{
                if(lastChar == dataTmp[i]){
                    count++;
                }else{
                    if(count > 0){
                        count++;
                        let tmp:String = String(lastChar) + "^" + count.toString() + 
                            if(isET == 1){";"}else{if(isET == 2){"!"}else{"|"}}
                        if(tmp.size < count){
                            dataTmp.remove(
                                (i + 1)..(
                                    (i + 1) + 
                                    if(isET != 0){
                                        count + 1
                                    }else{
                                        count
                                    }
                                )
                            )
                            dataTmp.add(all:tmp.toRuneArray(),at:i + 1)
                        }
                    }
                    lastChar = dataTmp[i];
                    count = 0;
                    //Q若刚好在字符串开头处重复不处理？
                    //A指令决定不可能出现这种情况。
                    if(jumpO){
                        jumpO = false;
                    }else{
                        isET = 0;
                    }
                }
            }
        }
        return String(dataTmp);
    }
    //解压缩
    private static func decompression(data:String):String{
        var dec:Bool = false;
        var count:Int64 = 0;
        var num:String = "";
        var postfix:String = "";
        let dataTmp:ArrayList<Rune> = ArrayList<Rune>(data.toRuneArray());
        for(i in (dataTmp.size - 1)..0:-1){
            if(dataTmp[i] == r'+'){
                dataTmp.remove(at:i)
                dataTmp.add(at:i,all:[r'=',r'~'])
            }else if(dataTmp[i] == r'*'){
                dataTmp.remove(at:i)
                dataTmp.add(at:i,all:[r'=',r'=',r'~'])
            }else if(dataTmp[i] == r';'){
                dec = true;
                postfix = "=~";
            }else if(dataTmp[i] == r'!'){
                dec = true;
                postfix = "==~";
            }else if(dataTmp[i] == r'|'){
                dec = true;
            }else if(dec){
                count++;
                if(dataTmp[i] >= r'0' && dataTmp[i] <= r'9'){
                    num = String(dataTmp[i]) + num;
                }else{
                    let rnum:Int64 = Int64.parse(num) - 1;
                    let rstr:String = String(Array<Rune>(rnum,repeat:dataTmp[i - 1]));
                    dataTmp.remove(i..(i + count + 1))
                    dataTmp.add(at:i, all:(rstr + postfix).toRuneArray())
                    dec = false;postfix = "";
                    count = 0;
                    num = "";
                }
            }
        }
        return String(dataTmp);
    }
}