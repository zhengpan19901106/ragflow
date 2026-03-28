# RAGflow安装问题修复计划

## 问题分析
用户在执行`docker compose up -d`命令时遇到了以下错误：
1. 无法拉取mysql:8.0.39镜像
2. 无法拉取valkey/valkey:8镜像
3. 无法拉取elasticsearch:8.11.3镜像
4. 无法解析quay.io和registry-1.docker.io域名
5. 连接超时错误

这些错误表明用户在尝试拉取Docker镜像时遇到了网络问题，可能是由于网络连接问题、DNS解析问题或者是网络代理设置问题。

## 实施计划

### [ ] 任务1：检查网络连接和Docker服务状态
- **Priority**: P0
- **Depends On**: None
- **Description**: 
  - 检查网络连接是否正常
  - 检查Docker服务是否运行正常
  - 测试DNS解析是否正常
- **Success Criteria**:
  - 网络连接正常
  - Docker服务运行正常
  - 能够解析Docker镜像仓库域名
- **Test Requirements**:
  - `programmatic` TR-1.1: 能够ping通docker.io
  - `programmatic` TR-1.2: Docker服务状态为running

### [ ] 任务2：配置Docker国内镜像源
- **Priority**: P0
- **Depends On**: 任务1
- **Description**:
  - 修改Docker配置，添加国内镜像源
  - 重启Docker服务以应用配置
- **Success Criteria**:
  - Docker配置了国内镜像源
  - Docker服务重启成功
- **Test Requirements**:
  - `programmatic` TR-2.1: Docker配置文件包含国内镜像源
  - `programmatic` TR-2.2: Docker服务重启成功

### [ ] 任务3：修改RAGflow配置使用国内镜像
- **Priority**: P1
- **Depends On**: 任务2
- **Description**:
  - 修改.env文件，使用国内镜像源
  - 确保所有镜像都使用国内可访问的源
- **Success Criteria**:
  - .env文件中的镜像源已更新为国内源
  - 所有服务的镜像都能从国内源拉取
- **Test Requirements**:
  - `programmatic` TR-3.1: .env文件中的镜像源已更新
  - `programmatic` TR-3.2: 能够成功拉取修改后的镜像

### [ ] 任务4：手动拉取关键镜像
- **Priority**: P1
- **Depends On**: 任务3
- **Description**:
  - 手动拉取之前失败的镜像
  - 验证镜像拉取是否成功
- **Success Criteria**:
  - 所有关键镜像都已成功拉取
  - 镜像状态正常
- **Test Requirements**:
  - `programmatic` TR-4.1: 手动拉取mysql镜像成功
  - `programmatic` TR-4.2: 手动拉取valkey镜像成功
  - `programmatic` TR-4.3: 手动拉取elasticsearch镜像成功

### [ ] 任务5：重新启动RAGflow服务
- **Priority**: P0
- **Depends On**: 任务4
- **Description**:
  - 执行docker compose up -d命令
  - 检查服务启动状态
  - 验证所有服务是否正常运行
- **Success Criteria**:
  - 所有服务启动成功
  - 服务运行状态正常
- **Test Requirements**:
  - `programmatic` TR-5.1: docker compose up -d命令执行成功
  - `programmatic` TR-5.2: 所有服务状态为running
  - `programmatic` TR-5.3: 能够访问RAGflow web界面

## 实施步骤详解

### 任务1：检查网络连接和Docker服务状态
1. 检查网络连接：执行`ping docker.io`命令
2. 检查Docker服务状态：执行`docker info`命令
3. 测试DNS解析：执行`nslookup docker.io`命令

### 任务2：配置Docker国内镜像源
1. 找到Docker配置文件：
   - Windows: `%USERPROFILE%\.docker\daemon.json`
   - macOS/Linux: `~/.docker/daemon.json`
2. 添加国内镜像源配置
3. 重启Docker服务

### 任务3：修改RAGflow配置使用国内镜像
1. 修改.env文件中的镜像源
2. 确保所有服务都使用国内可访问的镜像源

### 任务4：手动拉取关键镜像
1. 手动拉取mysql镜像：`docker pull mysql:8.0.39`
2. 手动拉取valkey镜像：`docker pull valkey/valkey:8`
3. 手动拉取elasticsearch镜像：`docker pull elasticsearch:8.11.3`
4. 手动拉取minio镜像：`docker pull quay.io/minio/minio:RELEASE.2025-06-13T11-33-47Z`

### 任务5：重新启动RAGflow服务
1. 执行`docker compose up -d`命令
2. 执行`docker ps`命令检查服务状态
3. 访问RAGflow web界面验证服务是否正常运行

## 预期结果
通过以上步骤，用户应该能够成功安装并运行RAGflow服务，所有Docker镜像都能正常拉取，服务能够正常启动和运行。