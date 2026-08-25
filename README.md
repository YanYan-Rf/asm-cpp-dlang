1. 编译 FASM 汇编为 Windows 64位目标文件 (.obj):
   fasm hpclib.asm hpclib.obj

2.编译C++/D文件



 1-编译 C++ 代码并与 .obj 目标文件直接链接:
   




	按 Win 键打开开始菜单。

	搜索并打开：x64 Native Tools Command Prompt for VS 2022（或中文版 VS 2022 的 x64 本机工具命令提示符）。

	用 cd 命令切换到您的项目目录再运行编译指令。
	



	cl /O2 main.cpp hpclib.obj


  2-编译 Dlang 代码并与 .obj 目标文件直接链接:
  
	dmd -m64 -O -inline main.d hpclib.obj




3. 运行测试程序:
   main.exe
