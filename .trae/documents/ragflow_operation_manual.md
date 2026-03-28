# RAGflow 运维手册

## 1. 系统架构

### 1.1 服务组件

| 服务名称 | 容器名称 | 主要功能 | 端口映射 |
|---------|---------|---------|----------|
| RAGflow主服务 | docker-ragflow-cpu-1 | 核心应用服务 | 80, 443, 9380-9382 |
| MySQL | docker-mysql-1 | 数据存储 | 5455:3306 |
| Elasticsearch | docker-es01-1 | 向量存储和搜索 | 1200:9200 |
| Redis | docker-redis-1 | 缓存和队列 | 6379:6379 |
| MinIO | docker-minio-1 | 对象存储 | 9000-9001:9000-9001 |

### 1.2 网络架构
- 使用Docker桥接网络：`docker_ragflow`
- 服务间通过容器名称通信
- 外部通过端口映射访问服务

## 2. 服务管理

### 2.1 启动服务

**操作步骤：**
1. 打开PowerShell终端
2. 导航到RAGflow的docker目录
   ```powershell
   cd D:\RAG\ragflow\docker
   ```
3. 启动所有服务
   ```powershell
   docker-compose up -d
   ```
4. 等待服务启动完成（约10-15秒）

**验证命令：**
```powershell
# 检查服务状态
docker ps

# 查看RAGflow主服务日志
docker logs docker-ragflow-cpu-1 --tail 30
```

### 2.2 停止服务

**操作步骤：**
1. 打开PowerShell终端
2. 导航到RAGflow的docker目录
   ```powershell
   cd D:\RAG\ragflow\docker
   ```
3. 停止所有服务
   ```powershell
   docker-compose down
   ```

**验证命令：**
```powershell
# 检查服务状态
docker ps
```

### 2.3 重启服务

**完整重启流程：**
1. 停止所有服务
   ```powershell
   docker-compose down
   ```
2. 启动所有服务
   ```powershell
   docker-compose up -d
   ```
3. 验证服务状态
   ```powershell
   docker ps
   ```

**重启单个服务：**
```powershell
# 重启RAGflow主服务
docker-compose restart ragflow-cpu

# 重启MySQL
docker-compose restart mysql

# 重启Elasticsearch
docker-compose restart es01

# 重启Redis
docker-compose restart redis

# 重启MinIO
docker-compose restart minio
```

## 3. 日志管理

### 3.1 查看容器日志

**RAGflow主服务日志：**
```powershell
# 查看最新50行
docker logs docker-ragflow-cpu-1 --tail 50

# 实时查看日志
docker logs -f docker-ragflow-cpu-1

# 查看特定时间段的日志
docker logs docker-ragflow-cpu-1 --since "2026-03-25T10:00:00" --until "2026-03-25T11:00:00"

# 搜索错误信息
docker logs docker-ragflow-cpu-1 | Select-String "ERROR"
```

**其他服务日志：**
```powershell
# 查看MySQL日志
docker logs docker-mysql-1 --tail 50

# 查看Elasticsearch日志
docker logs docker-es01-1 --tail 50

# 查看Redis日志
docker logs docker-redis-1 --tail 50

# 查看MinIO日志
docker logs docker-minio-1 --tail 50
```

### 3.2 查看应用日志文件

**进入容器查看日志文件：**
```powershell
# 进入RAGflow容器
docker exec -it docker-ragflow-cpu-1 bash

# 查看日志目录
ls -la /ragflow/logs

# 查看具体日志文件
cat /ragflow/logs/ragflow.log

# 搜索日志文件中的错误
grep "ERROR" /ragflow/logs/ragflow.log
```

### 3.3 导出日志

**导出日志到文件：**
```powershell
# 导出RAGflow主服务日志
docker logs docker-ragflow-cpu-1 > ragflow-logs.txt

# 导出所有服务日志
docker-compose -f "D:\RAG\ragflow\docker\docker-compose.yml" logs > all-services-logs.txt
```

## 4. 故障排查

### 4.1 常见问题及解决方案

**1. 服务启动失败**
- **症状**：docker ps 显示服务状态异常
- **排查命令**：
  ```powershell
  # 查看服务日志
  docker logs docker-ragflow-cpu-1
  
  # 检查端口占用
  netstat -ano | findstr :80
  netstat -ano | findstr :9380
  ```
- **解决方案**：
  - 检查端口是否被占用
  - 检查Docker Desktop是否正常运行
  - 检查系统资源是否充足

**2. API连接错误**
- **症状**：前端显示无法连接服务器
- **排查命令**：
  ```powershell
  # 测试API连接
  Invoke-WebRequest -Uri http://localhost:9380/v1/user/info -UseBasicParsing
  
  # 检查RAGflow服务状态
  docker ps | findstr ragflow
  ```
- **解决方案**：
  - 确认RAGflow主服务已启动
  - 检查网络配置
  - 重启RAGflow服务

**3. 模型API连接错误**
- **症状**：模型调用失败，显示连接错误
- **排查命令**：
  ```powershell
  # 测试本地模型API连接
  docker exec -it docker-ragflow-cpu-1 curl -v http://host.docker.internal:8088/v1/models
  ```
- **解决方案**：
  - 确认本地模型服务已启动
  - 检查模型API地址配置
  - 尝试使用 `host.docker.internal` 代替具体IP

**4. 数据库连接错误**
- **症状**：服务无法连接到MySQL
- **排查命令**：
  ```powershell
  # 查看MySQL日志
  docker logs docker-mysql-1 --tail 50
  
  # 测试MySQL连接
  docker exec -it docker-mysql-1 mysql -u root -p
  ```
- **解决方案**：
  - 检查MySQL服务状态
  - 确认数据库密码配置正确
  - 重启MySQL服务

### 4.2 网络故障排查

**检查网络连通性：**
```powershell
# 检查容器间网络连接
docker exec -it docker-ragflow-cpu-1 ping mysql
 docker exec -it docker-ragflow-cpu-1 ping es01
 docker exec -it docker-ragflow-cpu-1 ping redis
 docker exec -it docker-ragflow-cpu-1 ping minio

# 检查容器到主机网络连接
docker exec -it docker-ragflow-cpu-1 ping host.docker.internal
```

**检查网络配置：**
```powershell
# 查看Docker网络
 docker network ls

# 查看网络详情
 docker network inspect docker_ragflow
```

## 5. 性能优化

### 5.1 资源配置优化

**调整Docker容器资源限制：**
1. 编辑 `docker-compose.yml` 文件
2. 添加资源限制配置：
   ```yaml
   services:
     ragflow-cpu:
       deploy:
         resources:
           limits:
             cpus: "4"
             memory: "8G"
   ```

### 5.2 数据库优化

**MySQL优化：**
```powershell
# 进入MySQL容器
docker exec -it docker-mysql-1 bash

# 连接MySQL
mysql -u root -p

# 查看当前配置
SHOW VARIABLES LIKE 'max_connections';
SHOW VARIABLES LIKE 'innodb_buffer_pool_size';
```

### 5.3 Elasticsearch优化

**调整Elasticsearch内存：**
1. 编辑 `docker-compose-base.yml` 文件
2. 添加环境变量：
   ```yaml
   services:
     es01:
       environment:
         - ES_JAVA_OPTS=-Xms4g -Xmx4g
   ```

### 5.4 缓存优化

**Redis缓存配置：**
1. 编辑 `docker-compose-base.yml` 文件
2. 调整Redis配置：
   ```yaml
   services:
     redis:
       command: redis-server --requirepass ${REDIS_PASSWORD} --maxmemory 512mb --maxmemory-policy allkeys-lru
   ```

## 6. 安全管理

### 6.1 密码管理

**修改默认密码：**
1. 编辑 `.env` 文件
2. 修改以下密码配置：
   ```env
   # MySQL密码
   MYSQL_PASSWORD=your_strong_password
   
   # Redis密码
   REDIS_PASSWORD=your_strong_password
   
   # MinIO密码
   MINIO_PASSWORD=your_strong_password
   
   # Elasticsearch密码
   ELASTIC_PASSWORD=your_strong_password
   ```

### 6.2 访问控制

**限制API访问：**
1. 配置Nginx反向代理
2. 添加访问控制规则

### 6.3 日志安全

**定期清理日志：**
```powershell
# 清理容器日志
docker exec -it docker-ragflow-cpu-1 rm -f /ragflow/logs/*.log

# 清理Docker日志
docker system prune -f
```

## 7. 备份与恢复

### 7.1 数据备份

**MySQL数据库备份：**
```powershell
# 备份MySQL数据库
docker exec -it docker-mysql-1 mysqldump -u root -p rag_flow > ragflow-db-backup.sql

# 复制备份文件到主机
docker cp docker-mysql-1:/ragflow-db-backup.sql D:\RAG\backups\
```

**Elasticsearch数据备份：**
```powershell
# 创建备份目录
docker exec -it docker-es01-1 mkdir -p /backup

# 执行备份
docker exec -it docker-es01-1 curl -X PUT "http://localhost:9200/_snapshot/my_backup" -H "Content-Type: application/json" -d '{
  "type": "fs",
  "settings": {
    "location": "/backup"
  }
}'

# 复制备份到主机
docker cp docker-es01-1:/backup D:\RAG\backups\
```

### 7.2 数据恢复

**MySQL数据库恢复：**
```powershell
# 复制备份文件到容器
docker cp D:\RAG\backups\ragflow-db-backup.sql docker-mysql-1:/

# 恢复数据库
docker exec -it docker-mysql-1 mysql -u root -p rag_flow < /ragflow-db-backup.sql
```

## 8. 升级与更新

### 8.1 版本升级

**升级RAGflow版本：**
1. 停止所有服务
   ```powershell
   docker-compose down
   ```
2. 修改 `.env` 文件中的 `RAGFLOW_IMAGE` 版本
   ```env
   RAGFLOW_IMAGE=swr.cn-north-4.myhuaweicloud.com/infiniflow/ragflow:v0.23.0
   ```
3. 启动服务
   ```powershell
   docker-compose up -d
   ```

### 8.2 配置更新

**更新配置文件：**
1. 编辑 `service_conf.yaml.template` 文件
2. 重启RAGflow服务
   ```powershell
   docker-compose restart ragflow-cpu
   ```

## 9. 日常维护

### 9.1 定期检查

**日常检查任务：**
```powershell
# 检查服务状态
docker ps

# 检查系统资源使用情况
docker stats

# 检查日志中的错误
docker logs docker-ragflow-cpu-1 | Select-String "ERROR"

# 检查磁盘空间
docker system df
```

### 9.2 定期清理

**清理任务：**
```powershell
# 清理Docker缓存
docker system prune -f

# 清理未使用的镜像
docker image prune -f

# 清理容器日志
docker exec -it docker-ragflow-cpu-1 find /ragflow/logs -name "*.log" -type f -exec truncate -s 0 {} \;
```

### 9.3 监控设置

**设置监控：**
1. 使用Prometheus和Grafana监控Docker容器
2. 配置告警机制
3. 定期检查系统健康状态

## 10. 常见问题处理

### 10.1 服务无法启动

**问题描述**：执行 `docker-compose up -d` 后，服务无法正常启动

**解决方案**：
1. 检查Docker Desktop是否运行
2. 检查端口是否被占用
3. 查看服务日志获取详细错误信息
4. 尝试清理Docker缓存后重新启动

### 10.2 API响应缓慢

**问题描述**：API请求响应时间长

**解决方案**：
1. 检查系统资源使用情况
2. 优化数据库查询
3. 增加Redis缓存配置
4. 检查网络连接

### 10.3 模型调用失败

**问题描述**：模型API调用失败，显示连接错误

**解决方案**：
1. 检查模型服务是否运行
2. 验证模型API地址配置
3. 测试模型API连接
4. 检查网络连通性

### 10.4 数据同步问题

**问题描述**：数据不同步或丢失

**解决方案**：
1. 检查数据库连接
2. 验证Elasticsearch状态
3. 检查MinIO存储
4. 恢复从备份

## 11. 紧急响应

### 11.1 紧急停止

**紧急停止所有服务：**
```powershell
docker-compose down --timeout 10
```

### 11.2 故障恢复

**快速恢复流程：**
1. 停止所有服务
2. 清理Docker缓存
3. 启动服务
4. 验证服务状态
5. 测试核心功能

### 11.3 应急联系

**技术支持：**
- RAGflow官方文档：https://ragflow.io/docs
- GitHub Issues：https://github.com/infiniflow/ragflow/issues
- 社区论坛：https://ragflow.io/community

## 12. 附录

### 12.1 常用命令速查

| 操作 | 命令 |
|------|------|
| 启动所有服务 | `docker-compose up -d` |
| 停止所有服务 | `docker-compose down` |
| 查看服务状态 | `docker ps` |
| 查看RAGflow日志 | `docker logs docker-ragflow-cpu-1` |
| 重启单个服务 | `docker-compose restart [service]` |
| 进入容器 | `docker exec -it [container] bash` |
| 清理Docker缓存 | `docker system prune -f` |

### 12.2 环境变量配置

**关键环境变量：**
- `RAGFLOW_IMAGE`：RAGflow镜像版本
- `DOC_ENGINE`：文档引擎类型（elasticsearch/opensearch/infinity）
- `DEVICE`：设备类型（cpu/gpu）
- `MYSQL_PASSWORD`：MySQL密码
- `REDIS_PASSWORD`：Redis密码
- `MINIO_PASSWORD`：MinIO密码
- `ELASTIC_PASSWORD`：Elasticsearch密码

### 12.3 服务访问地址

| 服务 | 访问地址 |
|------|----------|
| RAGflow web界面 | http://localhost |
| API服务 | http://localhost:9380 |
| MinIO控制台 | http://localhost:9001 |
| Elasticsearch | http://localhost:1200 |
| MySQL | localhost:5455 |
| Redis | localhost:6379 |

## 13. 版本信息

- **文档版本**：v1.0
- **创建日期**：2026-03-25
- **适用版本**：RAGflow v0.22.1+
- **维护责任人**：系统管理员

---

**注意**：本手册将根据RAGflow版本更新而定期修订，请确保使用与当前部署版本匹配的运维指南。