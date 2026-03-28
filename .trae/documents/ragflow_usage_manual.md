# RAGFlow 使用手册

## 1. 系统要求

### 1.1 硬件要求

- **CPU**：至少 4 核
- **内存**：至少 16 GB
- **磁盘**：至少 50 GB
- **GPU**：可选，用于加速DeepDoc任务

### 1.2 软件要求

- **Docker**：版本 24.0.0 或更高
- **Docker Compose**：版本 v2.26.1 或更高
- **gVisor**：仅当需要使用代码执行器（sandbox）功能时需要

## 2. 安装与部署

### 2.1 Docker部署（推荐）

1. **克隆代码仓库**

   ```bash
   git clone https://github.com/infiniflow/ragflow.git
   cd ragflow
   ```

2. **进入Docker目录**

   ```bash
   cd docker
   ```

3. **启动服务**

   - 使用CPU执行DeepDoc任务：
     ```bash
     docker compose -f docker-compose.yml up -d
     ```

   - 使用GPU加速DeepDoc任务：
     ```bash
     sed -i '1i DEVICE=gpu' .env
     docker compose -f docker-compose.yml up -d
     ```

4. **检查服务状态**

   ```bash
   docker logs -f docker-ragflow-cpu-1
   ```

   当看到以下输出时，表示服务启动成功：
   ```
         ____   ___    ______ ______ __
        / __ \ /   |  / ____// ____// /____  _      __
       / /_/ // /| | / / __ / /_   / // __ \| | /| / /
      / _, _// ___ |/ /_/ // __/  / // /_/ /| |/ |/ /
     /_/ |_|/_/  |_|\____//_/    /_/ \____/ |__/|__/

    * Running on all addresses (0.0.0.0)
   ```

5. **访问RAGFlow**

   在浏览器中输入服务器IP地址（默认端口为80），即可访问RAGFlow的Web界面。

### 2.2 源码部署（开发环境）

1. **安装依赖工具**

   ```bash
   pipx install uv pre-commit
   ```

2. **克隆代码仓库并安装Python依赖**

   ```bash
   git clone https://github.com/infiniflow/ragflow.git
   cd ragflow/
   uv sync --python 3.10
   uv run download_deps.py
   pre-commit install
   ```

3. **启动依赖服务**

   ```bash
   docker compose -f docker/docker-compose-base.yml up -d
   ```

   在`/etc/hosts`文件中添加以下内容：
   ```
   127.0.0.1       es01 infinity mysql minio redis sandbox-executor-manager
   ```

4. **设置环境变量（如果无法访问HuggingFace）**

   ```bash
   export HF_ENDPOINT=https://hf-mirror.com
   ```

5. **安装jemalloc（如果系统没有）**

   - Ubuntu：
     ```bash
     sudo apt-get install libjemalloc-dev
     ```
   - CentOS：
     ```bash
     sudo yum install jemalloc
     ```
   - OpenSUSE：
     ```bash
     sudo zypper install jemalloc
     ```
   - macOS：
     ```bash
     sudo brew install jemalloc
     ```

6. **启动后端服务**

   ```bash
   source .venv/bin/activate
   export PYTHONPATH=$(pwd)
   bash docker/launch_backend_service.sh
   ```

7. **安装前端依赖**

   ```bash
   cd web
   npm install
   ```

8. **启动前端服务**

   ```bash
   npm run dev
   ```

9. **停止服务**

   ```bash
   pkill -f "ragflow_server.py|task_executor.py"
   ```

## 3. 系统配置

### 3.1 环境配置

主要配置文件包括：

- **.env**：系统基础设置，如`SVR_HTTP_PORT`、`MYSQL_PASSWORD`、`MINIO_PASSWORD`等
- **service_conf.yaml.template**：后端服务配置，包括LLM和嵌入模型设置
- **docker-compose.yml**：Docker容器编排配置

### 3.2 LLM配置

1. 在`service_conf.yaml.template`文件中，选择所需的LLM工厂并更新对应的API密钥：

   ```yaml
   user_default_llm:
     factory: openai
     model: gpt-4o
     api_key: YOUR_API_KEY
   ```

2. 支持的LLM工厂包括：
   - openai
   - google
   - anthropic
   - azure_openai
   - baidu
   -字节跳动
   - 智谱
   - 讯飞
   - 阿里
   - 华为

### 3.3 向量存储配置

RAGFlow默认使用Elasticsearch作为向量存储，也可以切换到Infinity：

1. 停止所有运行的容器：
   ```bash
   docker compose -f docker/docker-compose.yml down -v
   ```

2. 在`docker/.env`文件中设置`DOC_ENGINE`为`infinity`：
   ```
   DOC_ENGINE=infinity
   ```

3. 启动容器：
   ```bash
   docker compose -f docker-compose.yml up -d
   ```

## 4. 基本使用

### 4.1 知识库管理

1. **创建知识库**
   - 登录RAGFlow Web界面
   - 点击左侧导航栏的"知识库"
   - 点击"创建知识库"按钮
   - 填写知识库名称和描述
   - 点击"确认"按钮

2. **上传文档**
   - 进入知识库详情页
   - 点击"上传文档"按钮
   - 选择要上传的文件（支持Word、PDF、Excel、PowerPoint、图像、文本等格式）
   - 等待文档处理完成

3. **查看文档**
   - 在知识库详情页，可以查看已上传的文档列表
   - 点击文档名称，查看文档内容和分块情况

### 4.2 智能问答

1. **创建对话**
   - 点击左侧导航栏的"对话"
   - 点击"新建对话"按钮
   - 选择要使用的知识库
   - 点击"确认"按钮

2. **提问**
   - 在对话输入框中输入问题
   - 点击"发送"按钮
   - 等待系统生成回答
   - 查看回答结果和引用来源

3. **对话历史**
   - 在对话列表中，可以查看历史对话
   - 点击对话名称，继续之前的对话

### 4.3 Agent使用

1. **创建Agent**
   - 点击左侧导航栏的"Agent"
   - 点击"创建Agent"按钮
   - 选择Agent模板或从头创建
   - 配置Agent组件和工作流
   - 点击"保存"按钮

2. **运行Agent**
   - 进入Agent详情页
   - 点击"运行"按钮
   - 输入所需的参数
   - 查看Agent执行结果

3. **Agent模板**
   - RAGFlow提供多种预构建的Agent模板，如深度搜索、SEO博客生成、SQL助手等
   - 可以基于模板进行修改，创建自定义Agent

### 4.4 数据同步

1. **配置数据源**
   - 点击左侧导航栏的"数据源"
   - 点击"添加数据源"按钮
   - 选择数据源类型（Confluence、AWS S3、Discord、Google Drive等）
   - 填写数据源配置信息
   - 点击"保存"按钮

2. **同步数据**
   - 进入数据源详情页
   - 点击"同步"按钮
   - 等待数据同步完成
   - 查看同步结果

## 5. 高级功能

### 5.1 分块策略配置

1. **选择分块模板**
   - 上传文档时，可以选择不同的分块模板
   - 支持的模板包括：默认、论文、简历、表格、邮件等

2. **自定义分块策略**
   - 点击左侧导航栏的"数据流程"
   - 点击"创建数据流程"按钮
   - 配置分块策略和参数
   - 保存并应用到文档处理

### 5.2 模型管理

1. **添加模型**
   - 点击左侧导航栏的"模型"
   - 点击"添加模型"按钮
   - 选择模型类型和配置
   - 点击"保存"按钮

2. **模型测试**
   - 进入模型详情页
   - 点击"测试"按钮
   - 输入测试文本
   - 查看模型输出结果

### 5.3 系统管理

1. **用户管理**
   - 点击左侧导航栏的"系统" > "用户管理"
   - 可以添加、编辑和删除用户
   - 配置用户权限

2. **角色管理**
   - 点击左侧导航栏的"系统" > "角色管理"
   - 可以创建和编辑角色
   - 配置角色权限

3. **系统监控**
   - 点击左侧导航栏的"系统" > "监控"
   - 查看系统运行状态和性能指标

## 6. API使用

### 6.1 Python SDK

1. **安装SDK**

   ```bash
   pip install ragflow-sdk
   ```

2. **使用示例**

   ```python
   from ragflow_sdk import RAGFlow

   # 初始化客户端
   client = RAGFlow(
       base_url="http://localhost",
       api_key="YOUR_API_KEY"
   )

   # 创建知识库
   kb_id = client.create_knowledge_base("My Knowledge Base")

   # 上传文档
   client.upload_document(kb_id, "path/to/document.pdf")

   # 提问
   response = client.chat(kb_id, "What is RAGFlow?")
   print(response["answer"])
   ```

### 6.2 REST API

RAGFlow提供完整的RESTful API，支持以下操作：

- **知识库管理**：创建、获取、更新、删除知识库
- **文档管理**：上传、获取、删除文档
- **对话管理**：创建对话、发送消息、获取对话历史
- **Agent管理**：创建、运行、获取Agent
- **系统管理**：用户、角色、配置管理

详细API文档请参考官方文档。

## 7. 故障排除

### 7.1 常见问题

1. **服务启动失败**
   - 检查Docker容器状态：`docker ps -a`
   - 查看容器日志：`docker logs <container_id>`
   - 确保硬件资源满足要求

2. **文档处理失败**
   - 检查文档格式是否支持
   - 检查文档大小是否超过限制
   - 查看系统日志获取详细错误信息

3. **API调用失败**
   - 检查API密钥是否正确
   - 检查网络连接是否正常
   - 查看系统日志获取详细错误信息

4. **模型调用失败**
   - 检查模型API密钥是否正确
   - 检查模型服务是否可用
   - 查看系统日志获取详细错误信息

### 7.2 日志查看

- **后端服务日志**：`docker logs docker-ragflow-cpu-1`
- **Elasticsearch日志**：`docker logs docker-es01-1`
- **MySQL日志**：`docker logs docker-mysql-1`
- **Redis日志**：`docker logs docker-redis-1`
- **MinIO日志**：`docker logs docker-minio-1`

### 7.3 系统重置

如果遇到严重问题，可以重置系统：

1. 停止所有容器：
   ```bash
   docker compose -f docker/docker-compose.yml down -v
   ```

2. 重新启动容器：
   ```bash
   docker compose -f docker/docker-compose.yml up -d
   ```

## 8. 最佳实践

### 8.1 文档管理

- **分类存储**：根据文档类型和用途创建不同的知识库
- **定期更新**：定期同步和更新知识库内容
- **合理分块**：根据文档类型选择合适的分块策略
- **质量控制**：确保上传的文档质量，避免低质量内容

### 8.2 模型选择

- **根据任务选择**：根据具体任务选择合适的LLM模型
- **平衡成本和性能**：根据预算和性能需求选择模型
- **定期评估**：定期评估模型性能，及时调整

### 8.3 系统优化

- **资源配置**：根据实际需求配置系统资源
- **缓存设置**：合理配置缓存，提高系统性能
- **监控预警**：设置系统监控和预警机制
- **定期维护**：定期进行系统维护和优化

### 8.4 安全最佳实践

- **API密钥管理**：安全存储和管理API密钥
- **权限控制**：合理设置用户权限，避免权限过大
- **数据加密**：对敏感数据进行加密存储
- **审计日志**：开启审计日志，记录系统操作

## 9. 常见场景示例

### 9.1 企业知识库构建

1. **创建知识库**：创建"企业文档库"知识库
2. **上传文档**：上传企业政策、流程、产品文档等
3. **配置分块**：选择适合文档类型的分块策略
4. **测试问答**：测试系统对企业文档的理解和回答能力
5. **部署应用**：将知识库集成到企业内部系统

### 9.2 客户支持系统

1. **创建知识库**：创建"产品支持"知识库
2. **上传文档**：上传产品手册、常见问题、故障排除指南等
3. **配置Agent**：创建客服Agent，集成检索和生成功能
4. **测试Agent**：测试Agent对客户问题的回答能力
5. **部署服务**：将Agent部署为客服机器人

### 9.3 研究助手

1. **创建知识库**：创建"研究文献"知识库
2. **上传文档**：上传研究论文、报告、数据集等
3. **配置Agent**：创建研究助手Agent，集成文献检索和分析功能
4. **测试Agent**：测试Agent对研究问题的回答和分析能力
5. **使用助手**：使用Agent辅助研究工作，生成研究报告

## 10. 总结

RAGFlow是一款功能强大的开源RAG引擎，融合了先进的RAG技术与Agent能力，为企业和开发者提供了一个高效、灵活的AI系统构建平台。通过本手册的指导，您应该能够成功安装、配置和使用RAGFlow，构建适合自己需求的AI系统。

如果您在使用过程中遇到问题，可以参考官方文档或加入社区寻求帮助。RAGFlow团队和社区将持续改进和更新系统，为用户提供更好的体验和功能。