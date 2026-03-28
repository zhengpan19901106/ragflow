# RAGFlow 技术架构分析报告

## 1. 模块依赖图

```mermaid
graph TD
    subgraph 前端层
        Web[Web 前端] --> API[API 服务]
    end

    subgraph 核心服务层
        API --> Admin[Admin 服务]
        API --> Agent[Agent 服务]
        API --> RAG[RAG 核心]
        API --> DeepDoc[DeepDoc 文档处理]
        API --> GraphRAG[GraphRAG 图结构]
        API --> AgenticReasoning[Agentic Reasoning]
    end

    subgraph 存储层
        RAG --> Elasticsearch[Elasticsearch]
        RAG --> OpenSearch[OpenSearch]
        RAG --> Infinity[Infinity 向量库]
        RAG --> MinIO[MinIO 对象存储]
        RAG --> MySQL[MySQL 数据库]
        RAG --> Redis[Redis 缓存]
    end

    subgraph 工具层
        Agent --> Tools[工具集成]
        Tools --> WebSearch[网页搜索]
        Tools --> CodeExec[代码执行]
        Tools --> FileOps[文件操作]
    end

    subgraph 外部服务
        RAG --> LLM[大语言模型]
        RAG --> Embedding[嵌入模型]
    end

    Docker[Docker 容器] --> API
    Docker --> MySQL
    Docker --> Elasticsearch
    Docker --> OpenSearch
    Docker --> Infinity
    Docker --> MinIO
    Docker --> Redis
```

## 2. 技术栈与版本清单

### 2.1 后端技术栈

| 类别 | 技术/框架 | 版本 | 用途 |
|------|-----------|------|------|
| 语言 | Python | >=3.10,<3.13 | 核心后端开发 |
| Web 框架 | Flask | 3.0.3 | API 服务 |
| Web 框架 | Quart | 0.20.0 | 异步 API 服务 |
| 数据库 | MySQL | 8.0.39 | 关系型数据存储 |
| 搜索引擎 | Elasticsearch | 8.11.3 | 全文搜索 |
| 搜索引擎 | OpenSearch | 2.19.1 | 全文搜索 |
| 向量库 | Infinity | v0.6.5 | 向量存储 |
| 对象存储 | MinIO | RELEASE.2025-06-13T11-33-47Z | 文件存储 |
| 缓存 | Valkey (Redis) | 8 | 缓存服务 |
| 容器 | Docker | - | 容器化部署 |
| 编排 | Docker Compose | - | 服务编排 |

### 2.2 前端技术栈

| 类别 | 技术/框架 | 版本 | 用途 |
|------|-----------|------|------|
| 语言 | TypeScript | ^5.0.3 | 前端开发 |
| 框架 | React | ^18.2.0 | 前端框架 |
| UI 库 | Ant Design | ^5.12.7 | UI 组件 |
| 构建工具 | Umi | ^4.0.90 | 前端构建 |
| 样式 | Tailwind CSS | ^3 | 样式框架 |
| 状态管理 | Zustand | ^4.5.2 | 状态管理 |
| 网络请求 | Axios | ^1.12.0 | HTTP 请求 |
| 表单处理 | React Hook Form | ^7.56.4 | 表单管理 |

### 2.3 核心依赖库

| 类别 | 库 | 版本 | 用途 |
|------|-----|------|------|
| LLM 集成 | OpenAI | >=1.45.0 | OpenAI 模型集成 |
| LLM 集成 | Anthropic | 0.34.1 | Claude 模型集成 |
| LLM 集成 | Cohere | 5.6.2 | Cohere 模型集成 |
| LLM 集成 | DashScope | 1.20.11 | 阿里通义千问集成 |
| 文档处理 | PDFPlumber | 0.10.4 | PDF 解析 |
| 文档处理 | python-docx | >=1.1.2,<2.0.0 | Word 文档解析 |
| 文档处理 | OpenCV | 4.10.0.84 | 图像处理 |
| 嵌入模型 | infinity-emb | >=0.0.66,<0.0.67 | 嵌入模型 |
| 工具集成 | Selenium | 4.22.0 | 网页爬取 |
| 工具集成 | DuckDuckGo Search | >=7.2.0,<8.0.0 | 搜索引擎 |

## 3. 启动流程时序图

```mermaid
sequenceDiagram
    participant User as 用户
    participant Docker as Docker Compose
    participant MySQL as MySQL
    participant Redis as Redis
    participant MinIO as MinIO
    participant ES as Elasticsearch
    participant Infinity as Infinity
    participant RAGFlow as RAGFlow 服务
    participant Nginx as Nginx

    User->>Docker: docker-compose up
    Docker->>MySQL: 启动 MySQL
    Docker->>Redis: 启动 Redis
    Docker->>MinIO: 启动 MinIO
    Docker->>ES: 启动 Elasticsearch
    Docker->>Infinity: 启动 Infinity
    
    MySQL-->>Docker: 健康检查通过
    Redis-->>Docker: 健康检查通过
    MinIO-->>Docker: 健康检查通过
    ES-->>Docker: 健康检查通过
    Infinity-->>Docker: 健康检查通过
    
    Docker->>RAGFlow: 启动 RAGFlow 服务
    RAGFlow->>MySQL: 连接数据库
    RAGFlow->>Redis: 连接缓存
    RAGFlow->>MinIO: 连接对象存储
    RAGFlow->>ES: 连接搜索引擎
    RAGFlow->>Infinity: 连接向量库
    
    RAGFlow-->>Docker: 服务启动完成
    Docker->>Nginx: 启动 Nginx
    Nginx->>RAGFlow: 配置反向代理
    
    Nginx-->>User: 服务就绪
```

## 4. 各服务核心作用

### 4.1 核心服务

| 服务 | 核心作用 | 关键功能 |
|------|---------|----------|
| API 服务 | 提供 RESTful API 接口 | 处理前端请求，协调各模块工作 |
| Admin 服务 | 管理后台功能 | 用户管理、权限控制、系统监控 |
| Agent 服务 | 智能代理功能 | 任务调度、工具调用、自主决策 |
| RAG 核心 | 检索增强生成 | 文档检索、相关性排序、答案生成 |
| DeepDoc | 深度文档理解 | 多格式文档解析、结构化提取 |
| GraphRAG | 图结构知识管理 | 实体关系提取、图结构存储 |
| Agentic Reasoning | 智能推理 | 复杂任务分解、多步骤推理 |

### 4.2 存储服务

| 服务 | 核心作用 | 关键功能 |
|------|---------|----------|
| MySQL | 关系型数据存储 | 用户数据、系统配置、业务数据 |
| Elasticsearch/OpenSearch | 全文搜索引擎 | 文档检索、关键词搜索 |
| Infinity | 向量数据库 | 向量存储、相似度搜索 |
| MinIO | 对象存储服务 | 文档文件存储、版本管理 |
| Redis | 缓存服务 | 会话管理、热点数据缓存 |

### 4.3 外部服务

| 服务 | 核心作用 | 关键功能 |
|------|---------|----------|
| 大语言模型 | 生成智能回答 | 文本生成、对话交互 |
| 嵌入模型 | 文本向量化 | 语义表示、相似度计算 |
| 工具集成 | 扩展功能 | 网页搜索、代码执行、数据获取 |

## 5. 微服务架构特点

1. **模块化设计**：各服务职责明确，边界清晰，便于独立开发和部署
2. **松耦合**：服务间通过 API 通信，降低依赖关系
3. **可扩展性**：支持水平扩展，可根据负载调整服务实例
4. **高可用性**：服务健康检查和自动重启机制
5. **容器化部署**：使用 Docker 容器化，环境一致性好
6. **弹性伸缩**：支持根据需求动态调整资源
7. **服务发现**：通过 Docker 网络实现服务间通信
8. **配置管理**：环境变量和配置文件分离，便于不同环境部署

## 6. 技术架构优势

1. **性能优化**：使用向量数据库和搜索引擎提高检索效率
2. **灵活性**：支持多种存储后端（Elasticsearch/OpenSearch）
3. **可定制性**：模块化设计便于功能扩展和定制
4. **安全性**：容器隔离和网络隔离提高安全性
5. **可观测性**：健康检查和日志管理便于监控
6. **多模型支持**：集成多种大语言模型，灵活选择
7. **多格式文档处理**：支持多种文档格式的深度理解

## 7. 部署建议

1. **生产环境**：建议使用 Kubernetes 进行容器编排，提高可靠性和扩展性
2. **存储配置**：根据数据量和访问模式调整存储服务配置
3. **资源分配**：根据实际负载调整各服务的资源限制
4. **监控告警**：部署 Prometheus 和 Grafana 进行监控
5. **备份策略**：定期备份数据库和重要数据
6. **安全加固**：配置网络隔离、访问控制和加密传输

## 8. 总结

RAGFlow 采用现代化的微服务架构，结合了多种先进技术，提供了强大的检索增强生成能力。其模块化设计和容器化部署方式使得系统具有良好的可扩展性和可维护性。通过集成多种存储后端和大语言模型，RAGFlow 能够适应不同场景的需求，为用户提供智能、高效的文档理解和问答服务。