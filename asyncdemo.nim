# Nim 异步编程演示
# 展示 Nim 的 async/await 和并发编程能力

import std/[asyncdispatch, asyncnet, httpclient, times, random, strutils]

# ==================== 基础异步函数 ====================

# 异步延时
proc asyncDelay*(ms: int): Future[void] {.async.} =
  await sleepAsync(ms)

# 异步计算
proc asyncCompute*(id: int, duration: int): Future[string] {.async.} =
  echo "任务 " & $id & " 开始..."
  await sleepAsync(duration)
  result = "任务 " & $id & " 完成"

# 模拟异步 API 调用
proc fetchUserData*(userId: int): Future[string] {.async.} =
  await sleepAsync(rand(500))
  result = """{"id": """ & $userId & """, "name": "User""" & $userId & """}"""

# ==================== 并发执行 ====================

# 并行执行多个任务
proc runParallel*(): Future[void] {.async.} =
  echo "=== 并行执行测试 ==="

  let f1 = asyncCompute(1, 200)
  let f2 = asyncCompute(2, 100)
  let f3 = asyncCompute(3, 150)

  # 等待所有任务完成
  let results = await all([f1, f2, f3])

  echo "所有任务完成: "
  for r in results:
    echo "  - ", r

# 顺序执行
proc runSequential*(): Future[void] {.async.} =
  echo "\n=== 顺序执行测试 ==="

  let r1 = await asyncCompute(1, 200)
  let r2 = await asyncCompute(2, 100)
  let r3 = await asyncCompute(3, 150)

  echo r1
  echo r2
  echo r3

# ==================== 错误处理 ====================

# 异步错误处理
proc errorHandlingExample*(): Future[void] {.async.} =
  echo "\n=== 异步错误处理 ==="

  proc failingAsync(): Future[string] {.async.} =
    await sleepAsync(100)
    raise newException(ValueError, "异步错误!")

  try:
    discard await failingAsync()
  except ValueError as e:
    echo "捕获错误: ", e.msg
  except:
    echo "未知错误"

# ==================== 异步序列 ====================

# 处理异步序列
proc asyncMapExample*(): Future[void] {.async.} =
  echo "\n=== 异步映射测试 ==="

  let userIds = @[1, 2, 3, 4, 5]

  # 顺序映射
  for id in userIds:
    let data = await fetchUserData(id)
    echo "用户: ", data

  # 并行映射
  var futures: seq[Future[string]]
  for id in userIds:
    futures.add(fetchUserData(id))

  let results = await all(futures)
  echo "所有用户: "
  for r in results:
    echo "  ", r


# ==================== 回调式异步 ====================

# 使用回调而非 await
proc callbackStyle*(): void =
  echo "\n=== 回调式异步 ==="

  proc callback(resp: string) =
    echo "回调收到: ", resp

  # 模拟异步操作
  proc asyncOp(cb: proc(s: string)) {.async.} =
    await sleepAsync(100)
    cb("完成")

  # 异步调度（不等待完成）
  asyncOp(callback).callback = proc (f: Future[void]) =
    echo "异步操作完成"


# ==================== 测试入口 ====================

proc main* {.async.} =
  await runParallel()
  await runSequential()
  await errorHandlingExample()
  await asyncMapExample()
  callbackStyle()

  echo "\n=== 所有测试完成 ==="


when isMainModule:
  waitFor main()
