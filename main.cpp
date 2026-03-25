#include <QCoreApplication>
#include <QDebug>
#include <stdio.h>
#include <iostream>
#include <unistd.h>

using std::cout;
using std::endl;

int main(int argc, char *argv[]) {
    QCoreApplication a(argc, argv);

    // 将 stdout/stderr 重定向到同一个日志文件（共享文件描述符，避免偏移冲突）
    freopen("/tmp/rk3588_app.log", "w", stdout);
    dup2(fileno(stdout), fileno(stderr));
    // 关闭缓冲，确保 tail -f 能实时看到输出
    setvbuf(stdout, NULL, _IONBF, 0);
    setvbuf(stderr, NULL, _IONBF, 0);
    
    // 打印测试信息
    qDebug() << "==================================================";
    qDebug() << "Success! Qt5 Core is perfectly working on RK3588!";
    qDebug() << "==================================================";
    int var_test  = 10;
    for (int i = 0; i < 3; i++)
    {
        var_test -= 1;
        cout << "var_test = " << var_test << endl;
    }
    printf("hello,rk3588!!!\n");
    fflush(stdout);
    cout << "hello, cout" << std::endl;


    return 0;
}