package genexTest
import std.unittest.*
import std.unittest.testmacro.*

import genex.compiler.lex.*
import genex.utile.{ RcgRandom,cBase64,TextRange,string2U32string,u32string2String,U32string,initU32str }
import std.collection.{ ArrayList }
import genex.global.{CmdBase,VM_CMD,CmdManager}
import genex.compiler.{ GenexC }
import genex.runtime.{ GenexR }
import genex.runtime.type_ptr.{TypePtr }


@Test
func TestCall(): Int64 {
    // 将GenexC编译为字节码
    let gc:GenexC = GenexC("([a-z];){1}{3}____<rand>{12~89}");
    // 判断是否存在错误
    if(gc.getError().size == 0){
        // 获取文本字节码
        let code = gc.getStrCode();
        // 输出文本字节码
        println(gc.getStrCode());
        // 向运行时注册全局方法
        GenexR.registerFun("rand",{stk:ArrayList<TypePtr>,param:ArrayList<U32string>,randomFun:(idx:Int64)->Float64=>
            return string2U32string("Test")
        })
        // 获取运行时
        let gr:GenexR = GenexR(gc.getStrCode());
        // 输出结果
        println(u32string2String(gr.generate()))
    }
    return 0
}

main(): Int64 {
    TestCall()
    return 0
}