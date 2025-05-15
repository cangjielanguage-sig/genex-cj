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
package genex.compiler.lex
import genex.utile.{ Char32,U32string,initU32str,parse16 }
import std.collection.{ ArrayList }

public enum TokenType {
    | GE_ADD             // +
    | GE_MUL             // *
    | GE_QUE             // ?
    | GE_DOT             // .
    | GE_MBL             // [
    | GE_MBR             // ]
    | GE_BRL             // (
    | GE_BRR             // )
    | GE_LBL             // {
    | GE_LBR             // }
    | GE_OR              // |
    | GE_XOR             // ^
    | GE_COM             // ,
    | GE_SUB             // -
    | GE_TIL             // ~
    | GE_ABL             // <
    | GE_ABR             // >
    | GE_IDw             // \w [A-Za-z0-9_]
    | GE_IDW             // \W [^A-Za-z0-9_]
    | GE_IDd             // \d [0-9]
    | GE_IDD             // \D [^0-9]
    | GE_IDs             // \s 空白字符[\f\n\r\t\v]
    | GE_IDS             // \S 非空白字符[^\f\n\r\t\v]
    | GE_STRR            // 范围字符串(表示仅在此范围内挑选某个字符，“[]”内触发)
    | GE_STR             // 字符串
    | GE_NUM             // 数值
    | GE_ERROR           // ERROR

    public const static func e2Num(tk:TokenType):UInt8{
        return match (tk) {
            case GE_ADD => 0u8
            case GE_MUL => 1u8
            case GE_QUE => 2u8
            case GE_DOT => 3u8
            case GE_MBL => 4u8
            case GE_MBR => 5u8
            case GE_BRL => 6u8
            case GE_BRR => 7u8
            case GE_LBL => 8u8
            case GE_LBR => 9u8
            case GE_OR => 10u8
            case GE_XOR => 11u8
            case GE_COM => 12u8
            case GE_SUB => 13u8
            case GE_TIL => 14u8
            case GE_ABL => 15u8
            case GE_ABR => 16u8
            case GE_IDw => 17u8
            case GE_IDW => 18u8
            case GE_IDd => 19u8
            case GE_IDD => 20u8
            case GE_IDs => 21u8
            case GE_IDS => 22u8
            case GE_STRR => 23u8
            case GE_STR => 24u8
            case GE_NUM => 25u8
            case _ => 26u8
        }
    }
    public const static func num2e(num:UInt8):TokenType{
        return match (num) {
            case 0u8 => GE_ADD
            case 1u8 => GE_MUL
            case 2u8 => GE_QUE
            case 3u8 => GE_DOT
            case 4u8 => GE_MBL
            case 5u8 => GE_MBR
            case 6u8 => GE_BRL
            case 7u8 => GE_BRR
            case 8u8 => GE_LBL
            case 9u8 => GE_LBR
            case 10u8 => GE_OR
            case 11u8 => GE_XOR
            case 12u8 => GE_COM
            case 13u8 => GE_SUB
            case 14u8 => GE_TIL
            case 15u8 => GE_ABL
            case 16u8 => GE_ABR
            case 17u8 => GE_IDw
            case 18u8 => GE_IDW
            case 19u8 => GE_IDd
            case 20u8 => GE_IDD
            case 21u8 => GE_IDs
            case 22u8 => GE_IDS
            case 23u8 => GE_STRR
            case 24u8 => GE_STR
            case 25u8 => GE_NUM
            case _ => GE_ERROR
        }
    }
    public operator func ==(right:TokenType):Bool{
        return e2Num(this) == e2Num(right);
    }
    public operator func !=(right:TokenType):Bool{
        return e2Num(this) != e2Num(right);
    }
}

public enum LexInputState {
    | Literal   //字面量
    | Escape    //转义字符
    | Escape16  //转义16进制
    | Initial   //输出开始

    public const static func e2Num(e:LexInputState):UInt8{
        return match (e) {
            case Literal => 0u8
            case Escape => 1u8
            case Escape16 => 2u8
            case _ => 3u8
        }
    }
    public const static func num2e(num:UInt8):LexInputState{
        return match (num) {
            case 0u8 => Literal
            case 1u8 => Escape
            case 2u8 => Escape16
            case _ => Initial
        }
    }
    public operator func ==(right:LexInputState):Bool{
        return e2Num(this) == e2Num(right);
    }
}

public class Token {
    public var tkType:TokenType
    public var str:U32string
    public var pos:UInt64

    public init(tkType: TokenType, str: U32string, pos:UInt64) {
        this.tkType = tkType
        this.str = str
        this.pos = pos
    }
    public init(){
        this.tkType = TokenType.GE_ERROR
        this.str = initU32str()
        this.pos = 0
    }
}

const SY_ADD_BIT:UInt32 = 0b00000000000000000000000000000001 // +
const SY_MUL_BIT:UInt32 = 0b00000000000000000000000000000010 // *
const SY_QUE_BIT:UInt32 = 0b00000000000000000000000000000100 // ?
const SY_DOT_BIT:UInt32 = 0b00000000000000000000000000001000 // .
const SY_MBL_BIT:UInt32 = 0b00000000000000000000000000010000 // [
const SY_MBR_BIT:UInt32 = 0b00000000000000000000000000100000 // ]
const SY_BRL_BIT:UInt32 = 0b00000000000000000000000001000000 // (
const SY_BRR_BIT:UInt32 = 0b00000000000000000000000010000000 // )
const SY_LBL_BIT:UInt32 = 0b00000000000000000000000100000000 // { //
const SY_LBR_BIT:UInt32 = 0b00000000000000000000001000000000 // }
const SY_OR_BIT :UInt32 = 0b00000000000000000000010000000000 // |
const SY_XOR_BIT:UInt32 = 0b00000000000000000000100000000000 // ^
const SY_COM_BIT:UInt32 = 0b00000000000000000001000000000000 // ,
const SY_SUB_BIT:UInt32 = 0b00000000000000000010000000000000 // -
const SY_TIL_BIT:UInt32 = 0b00000000000000000100000000000000 // ~
const SY_ABL_BIT:UInt32 = 0b00000000000000001000000000000000 // <
const SY_ABR_BIT:UInt32 = 0b00000000000000010000000000000000 // >
const SY_NUM_BIT:UInt32 = 0b00000000000000100000000000000000 // num
const SY_ID__BIT:UInt32 = 0b00000000000001000000000000000000 // 特殊转义字符(\w \W \d \D \s \S)
const DEFAULT_SYMBOL_CFG:UInt32 = (
    SY_ADD_BIT | SY_MUL_BIT | SY_QUE_BIT | SY_DOT_BIT | SY_MBL_BIT |
    SY_MBR_BIT | SY_BRL_BIT | SY_BRR_BIT | SY_LBL_BIT | SY_LBR_BIT |
    SY_OR_BIT  | SY_ABL_BIT | SY_ABR_BIT | SY_ID__BIT
)
const MBL_EXT_MODE:UInt32 = (SY_SUB_BIT | SY_XOR_BIT | SY_MBL_BIT | SY_MBR_BIT | SY_ID__BIT) // [ 扩展模式启动（启动时只有 “-” “^” "[" "]" "特殊转义字符" 类型的Token会被产出）
const LBL_EXT_MODE:UInt32 = (SY_NUM_BIT | SY_COM_BIT | SY_LBL_BIT | SY_LBR_BIT | SY_TIL_BIT) // { 扩展模式启动（启动时只有 “数值” “,” "{" “}” “~” 类型的Token会被产出）
const ABL_EXT_MODE:UInt32 = (SY_COM_BIT | SY_ABL_BIT | SY_ABR_BIT) // < 扩展模式启动（启动时只有 “," "<" “>” 类型的Token会被产出）


const GLB_CHARS:VArray<Char32,$17> = [
    0x2Bu32,    //+
    0x2Au32,    //*
    0x3Fu32,    //?
    0x2Eu32,    //.
    0x5Bu32,    //[
    0x5Du32,    //]
    0x28u32,    //(
    0x29u32,    //)
    0x7Bu32,    //{
    0x7Du32,    //}
    0x7Cu32,    //|
    0x5Eu32,    //^
    0x2Cu32,    //,
    0x2Du32,    //-
    0x7Eu32,    //~
    0x3Cu32,    //<
    0x3Eu32     //>
]
const GLB_ESCAPE:VArray<Char32,$6> = [
    0x77u32,    //w
    0x57u32,    //W
    0x64u32,    //d
    0x44u32,    //D
    0x73u32,    //s
    0x53u32     //S
]

/// @brief 获取单个字符的Token索引
/// @param   symbol 单个字符
/// @return  对应 TokenType 顺序的索引值
func getSingleSymbolToken(symbol:Char32):Option<UInt8>{
    for(i in 0..GLB_CHARS.size){
        if(symbol == GLB_CHARS[i]){
            return Some(UInt8(i))
        }
    }
    return Option<UInt8>.None
}

/// @brief 获取转义字符
/// @param   symbol 被转义的字符
/// @return  返回转义后的字符
func getEscapeStr(symbol:Char32):Option<Char32>{
    return match (symbol) {
        case 0x6E => Some(0x0Au32)//'n' -> \n
        case 0x74 => Some(0x09u32)//'t' -> \t
        case 0x5C => Some(0x5Cu32)//'\' -> \\
        case 0x72 => Some(0x0Du32)//'r' -> \r
        case 0x76 => Some(0x0Bu32)//'v' -> \v
        case 0x66 => Some(0x0Cu32)//'f' -> \f
        case _ => { =>
            for(i in 0..GLB_CHARS.size){
                if(symbol == GLB_CHARS[i]){
                    return Some(symbol)
                }
            }
            return Option<UInt32>.None
        }()
    }
}

/// @brief 获取转义字符对应的Token索引
/// @param   symbol 被转义的字符
/// @return  对应 TokenType 顺序的索引值
func getEscapeToken(symbol:Char32):Option<UInt8>{
    for(i in 0..GLB_ESCAPE.size){
        if(symbol == GLB_ESCAPE[i]){
            return Some(UInt8(i + GLB_CHARS.size))
        }
    }
    return Option<UInt8>.None
}

/// @brief 判断输入字符是否位16进制组成字符
/// @param   char 被处理的字符
/// @retval  true; false;
func isHexChar(char:Char32):Bool{
    if(
        (char >= 48/*'0'*/ && char <= 57/*'9'*/) ||
        (char >= 65/*'A'*/ && char <= 70/*'F'*/) ||
        (char >= 97/*'a'*/ && char <= 102/*'f'*/)
    ){
        return true
    }
    return false
}

public class Lexer{
    private var state:LexInputState = LexInputState.Initial;
    private let cache:U32string  = initU32str();
    private var isNum:Bool = false;
    private let tks:ArrayList<Token> = ArrayList<Token>();
    private var symbolTable:UInt32 = DEFAULT_SYMBOL_CFG;
    private var sigChar:Bool = false;
    private var escNum:UInt8 = 0;
    private var cache16:String = "";

    public func reset(){
        this.state = LexInputState.Initial;
        this.cache.clear()
        this.isNum = false;
        this.tks.clear();
        this.symbolTable = DEFAULT_SYMBOL_CFG;
        this.sigChar = false;
        this.escNum = 0;
        this.cache16 = "";
    }

    private func isSymbolToken(symbolTokenIdx:?UInt8):Bool{
        if(symbolTokenIdx.isNone()){
            return false
        }else{
            let nowBit:UInt32 = 0b1 << symbolTokenIdx.getOrThrow();
            return ((this.symbolTable & nowBit) != 0) && 
                (
                    //若是 ^ 则有额外要求，上一个Token必须是 "["
                    nowBit != SY_XOR_BIT || (
                        this.tks[this.tks.size - 1].tkType == TokenType.GE_MBL
                    )
                );
        }
        
    }

    private func pushNewToken(v:Token){
        this.sigChar = false;
        this.tks.add(v);
    }

    public func getTokens():Array<Token>{
        return this.tks.toArray();
    }

    public func pushChar(pos:UInt64,nowct:?Char32,nextct:?Char32/* 若为结尾则值为\0 */){
        if(nowct.isNone()){
            return
        }
        if(this.state == LexInputState.Initial){
            let retv:Option<UInt8> = getSingleSymbolToken(nowct.getOrThrow());
            if(!retv.isNone()){
                this.symbolTable = match (TokenType.num2e(retv.getOrThrow())) {
                    case TokenType.GE_LBL => LBL_EXT_MODE;
                    case TokenType.GE_MBL => MBL_EXT_MODE;
                    case TokenType.GE_ABL => ABL_EXT_MODE;
                    case TokenType.GE_LBR => DEFAULT_SYMBOL_CFG;
                    case TokenType.GE_MBR => DEFAULT_SYMBOL_CFG;
                    case TokenType.GE_ABR => DEFAULT_SYMBOL_CFG;
                    case _ => this.symbolTable//()
                }
            }
            
            if(this.isSymbolToken(retv)){
                var nowtoken:Token = Token();
                nowtoken.pos = pos;
                nowtoken.str.add(nowct.getOrThrow());
                nowtoken.tkType = TokenType.num2e(retv.getOrThrow());
                this.pushNewToken(nowtoken);
                // *普通特殊符号直接输出
                //putwchar_t(nowct);
                if(nowct == 0x2Du32/*'-'*/){
                    this.sigChar = true;
                }
                return;
            }
            this.cache.clear();
            this.isNum = true;
            this.state = LexInputState.Literal;
        }

        if(this.state == LexInputState.Literal){
            if(nowct == 0x5Cu32/*'\\'*/){
                if(nextct == 0x78u32/*'x'*/){
                    this.cache16 = "";
                    this.escNum = 0;
                    this.state = LexInputState.Escape16;
                }else{
                    this.state = LexInputState.Escape;
                }
                this.isNum = false;
                return;
            }else{
                if(nowct.getOrThrow() < 48u32/*'0'*/ || nowct.getOrThrow() > 57u32/*'9'*/){
                    this.isNum = false
                }
                this.cache.add(nowct.getOrThrow());
            }
        }else if(this.state == LexInputState.Escape){
            let tmp:Option<Char32> = getEscapeStr(nowct.getOrThrow());
            if(!tmp.isNone()){
                // *普通转义字符
                this.cache.add(tmp.getOrThrow());
            }else{
                let tk:Option<UInt8> = getEscapeToken(nowct.getOrThrow());
                if(!tk.isNone()){
                    if((this.symbolTable & SY_ID__BIT) != 0){//允许为特殊转义字符
                        if(this.cache.size != 0){
                            var nowtoken:Token = Token();
                            nowtoken.pos = pos;
                            nowtoken.str.add(all:this.cache);
                            if(this.isNum){
                                nowtoken.tkType = TokenType.GE_NUM;
                            }else{
                                if(this.symbolTable == MBL_EXT_MODE){
                                    //"[]"内生成的都是范围字符串token
                                    nowtoken.tkType = TokenType.GE_STRR;
                                }else{
                                    nowtoken.tkType = TokenType.GE_STR;
                                }
                            }
                            this.pushNewToken(nowtoken);
                            // *普通文本直接输出
                        }
                        var nowtoken:Token = Token();
                        nowtoken.pos = pos;
                        nowtoken.str.add(nowct.getOrThrow());
                        nowtoken.tkType = TokenType.num2e(tk.getOrThrow());
                        this.pushNewToken(nowtoken);
                        // *普通特殊符号直接输出
                        this.state = LexInputState.Initial;
                        return;
                    }else{
                        // 转义字符做普通字符串处理
                        this.cache.add(0x5Cu32/*'\\'*/);
                        this.cache.add(nowct.getOrThrow());
                    }
                }
            }
            this.state = LexInputState.Literal;
        }else if(this.state == LexInputState.Escape16){
            if(this.cache16.size == 0 && nowct == 0x78/*'x'*/){
                if(nextct.isNone() || !isHexChar(nextct.getOrThrow())/*'\0'*/){
                    this.cache.add(0x0/*'\0'*/);
                    this.state = LexInputState.Literal;
                }
            }else{
                this.escNum++;
                this.cache16 += String([Rune(nowct.getOrThrow())]);
                if(nextct.isNone() || !isHexChar(nextct.getOrThrow())/*'\0'*/ || this.escNum == 8/*0xFFFFFFFF最大值*/){
                    this.cache.add(UInt32(parse16(this.cache16).getOrThrow()));
                    this.state = LexInputState.Literal;
                }
            }
        }

        //通用执行部分
        if(
            this.state == LexInputState.Literal && (
                nextct.isNone()/*'\0'*/ || //遇到 \0
                (nowct != 0x5Cu32/*'\\'*/ && this.isSymbolToken(getSingleSymbolToken(nextct.getOrThrow()))) || //或者遇到符号
                (this.sigChar && this.cache.size == 1) // 或者单字符模式
            )
        ){
            
            var nowtoken:Token = Token();
            nowtoken.pos = pos;
            nowtoken.str = this.cache.clone();
            if(this.isNum && (this.symbolTable & SY_NUM_BIT) != 0){// 是数值 且 在扩展模式下才能生成NUM类型Token
                nowtoken.tkType = TokenType.GE_NUM;
                this.pushNewToken(nowtoken);
            }else{
                if(this.symbolTable == MBL_EXT_MODE){
                    //"[]"内生成的都是范围字符串token
                    nowtoken.tkType = TokenType.GE_STRR;
                }else{
                    nowtoken.tkType = TokenType.GE_STR;
                }
                if(nextct == 0x2D/*'-'*/){
                    if(this.cache.size > 1){
                        nowtoken.str = this.cache.slice(0..=this.cache.size - 1 : 1);
                        this.pushNewToken(nowtoken);
                    }
                    nowtoken.str.clear()
                    nowtoken.str.add(this.cache[this.cache.size - 1]);
                    this.pushNewToken(nowtoken);
                }else{
                    this.pushNewToken(nowtoken);
                }
            }
            
            // *普通文本直接输出
            this.state = LexInputState.Initial;
            return;
        }
    }
}