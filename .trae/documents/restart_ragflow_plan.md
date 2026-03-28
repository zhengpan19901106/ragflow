# RAGflow 启停操作指引

## 1. 停止RAGflow服务

### 操作步骤
1. **打开命令行终端**
2. **导航到RAGflow的docker目录**
   ```powershell
   cd D:\RAG\ragflow\docker
   ```
3. **停止所有RAGflow相关容器**
   ```powershell
   docker-compose down
   ```

### 验证步骤
1. **检查容器状态**
   ```powershell
   docker ps
   ```
   - 预期结果: 没有RAGflow相关的容器在运行

2. **检查命令执行状态**
   - 预期结果: 命令返回退出码0，无错误信息

### 常见问题处理
- 如果遇到权限错误，确保以管理员身份运行命令行
- 如果容器无法停止，可以尝试使用 `docker-compose down --force` 强制停止

## 2. 启动RAGflow服务

### 操作步骤
1. **打开命令行终端**
2. **导航到RAGflow的docker目录**
   ```powershell
   cd D:\RAG\ragflow\docker
   ```
3. **启动所有RAGflow相关容器**
   ```powershell
   docker-compose up -d
   ```
4. **等待服务启动完成**
   - 启动过程约需10-15秒，数据库服务可能需要更长时间

### 验证步骤
1. **检查容器状态**
   ```powershell
   docker ps
   ```
   - 预期结果: 所有RAGflow相关容器都在运行，状态为 "Up"

2. **检查服务日志**
   ```powershell
   docker logs docker-ragflow-cpu-1 --tail 50
   ```
   - 预期结果: 日志中没有严重错误信息

### 常见问题处理
- 如果遇到端口冲突，检查是否有其他服务占用了相同端口
- 如果服务启动失败，检查Docker Desktop是否正常运行

## 3. 验证RAGflow服务运行状态

### 操作步骤
1. **访问RAGflow web界面**
   - 在浏览器中打开: http://localhost

2. **测试API连接**
   ```powershell
   Invoke-WebRequest -Uri http://localhost:9380/v1/user/info -UseBasicParsing
   ```
   - 预期结果: 返回401未授权错误（正常行为，因为未提供认证信息）

3. **进入模型设置页面**
   - 在web界面中导航至: 用户设置 > 模型提供商

### 验证标准
- ✅ RAGflow web界面正常加载
- ✅ API服务响应正常
- ✅ 模型设置页面可以正常访问和配置

## 4. 查看服务状态和日志

### 查看所有服务状态
```powershell
docker ps
```

### 查看RAGflow主服务日志
```powershell
docker logs docker-ragflow-cpu-1
```

### 查看特定服务日志
```powershell
# 查看MySQL日志
docker logs docker-mysql-1

# 查看Elasticsearch日志
docker logs docker-es01-1

# 查看Redis日志
docker logs docker-redis-1

# 查看MinIO日志
docker logs docker-minio-1
```

## 5. 重启单个服务

### 重启RAGflow主服务
```powershell
docker-compose restart ragflow-cpu
```

### 重启其他服务
```powershell
# 重启MySQL
docker-compose restart mysql

# 重启Elasticsearch
docker-compose restart es01

# 重启Redis
docker-compose restart redis

# 重启MinIO
docker-compose restart minio
```

## 6. 服务访问地址

| 服务名称 | 访问地址 |
|---------|----------|
| RAGflow web界面 | http://localhost |
| API服务 | http://localhost:9380 |
| MinIO控制台 | http://localhost:9001 |
| Elasticsearch | http://localhost:1200 |
| MySQL | localhost:5455 |
| Redis | localhost:6379 |

## 7. 故障排查

### 常见问题及解决方案

1. **无法连接到Docker**
   - 确保Docker Desktop已启动
   - 检查Docker服务是否正常运行

2. **服务启动失败**
   - 检查端口是否被占用
   - 查看服务日志获取详细错误信息

3. **API连接错误**
   - 确认RAGflow主服务已启动
   - 检查网络配置是否正确

4. **模型API连接错误**
   - 检查模型API地址是否正确
   - 确认本地API服务已启动
   - 尝试使用 `host.docker.internal` 代替具体IP地址

## 8. 最佳实践

1. **定期备份**
   - 定期备份重要数据和配置

2. **监控服务状态**
   - 定期检查服务运行状态
   - 设置监控告警

3. **更新维护**
   - 定期更新RAGflow版本
   - 及时修复安全漏洞

4. **资源管理**
   - 根据系统资源调整Docker容器的内存和CPU限制
   - 监控系统资源使用情况

## 9. 紧急停止

如果遇到严重问题需要紧急停止所有服务，可以使用以下命令：

```powershell
docker-compose down --timeout 10
```

## 10. 完整重启流程

1. **停止所有服务**
   ```powershell
   docker-compose down
   ```

2. **清理Docker缓存（可选）**
   ```powershell
   docker system prune -f
   ```

3. **启动所有服务**
   ```powershell
   docker-compose up -d
   ```

4. **验证服务状态**
   ```powershell
   docker ps
   ```

5. **测试API连接**
   ```powershell
   Invoke-WebRequest -Uri http://localhost:9380/v1/user/info -UseBasicParsing
   ```

6. **访问web界面**
   - 打开 http://localhost 确认服务正常