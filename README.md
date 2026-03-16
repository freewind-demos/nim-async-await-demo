# Nim 异步编程演示

## 简介

本项目展示 Nim 的异步编程支持，包括 async/await、Future、并发任务等。

## 基本原理

Nim 的异步基于 Future 概念，支持：
- 异步过程 (async procedures)
- 并发执行
- 高性能 I/O 操作

## 启动和使用

```bash
nim c -r asyncdemo.nim
```

## 教程

### 异步基础

```nim
proc asyncOperation*(): Future[string] {.async.} =
  await sleepAsync(100.milliseconds)
  result = "完成"
```

### 并发任务

```nim
# 并行执行多个任务
let f1 = processData(1)
let f2 = processData(2)
await all([f1, f2])
```

### 超时处理

```nim
# 设置超时
try:
  await withTimeout(someOperation(), 5.seconds)
except TimeoutError:
  echo "操作超时"
```

## 关键代码

1. 使用 `{.async.}` 标记异步过程
2. 使用 `await` 等待 Future 完成
3. 支持 `all()` 并行等待多个 Future

## 总结

Nim 异步编程特点：
- 简洁的 async/await 语法
- 高性能事件循环
- 良好的错误处理
- 支持异步文件 I/O、网络操作等
