# RAGFlow 检索增强技术分析报告

## 1. 多路召回实现

### 1.1 核心实现

RAGFlow 在 `rag/nlp/search.py` 中的 `search` 方法实现了多路召回，具体包括：

```python
def search(self, req, idx_names: str | list[str],
           kb_ids: list[str],
           emb_mdl=None,
           highlight: bool | list | None = None,
           rank_feature: dict | None = None
           ):
    # ...
    matchText, keywords = self.qryr.question(qst, min_match=0.3)
    if emb_mdl is None:
        matchExprs = [matchText]
        res = self.dataStore.search(src, highlightFields, filters, matchExprs, orderBy, offset, limit,
                                    idx_names, kb_ids, rank_feature=rank_feature)
    else:
        matchDense = self.get_vector(qst, emb_mdl, topk, req.get("similarity", 0.1))
        q_vec = matchDense.embedding_data
        src.append(f"q_{len(q_vec)}_vec")

        fusionExpr = FusionExpr("weighted_sum", topk, {"weights": "0.05,0.95"})
        matchExprs = [matchText, matchDense, fusionExpr]

        res = self.dataStore.search(src, highlightFields, filters, matchExprs, orderBy, offset, limit,
                                    idx_names, kb_ids, rank_feature=rank_feature)
    # ...
```

### 1.2 技术特点

1. **双路召回**：
   - **文本召回**：通过 `matchText` 实现关键词匹配
   - **向量召回**：通过 `matchDense` 实现语义相似度匹配

2. **融合策略**：
   - 使用 `FusionExpr` 进行加权融合，权重配置为 `"0.05,0.95"`
   - 支持通过 `vector_similarity_weight` 参数调整权重

3. **召回优化**：
   - 如果首次召回结果为空，会自动降低 `min_match` 值并重新尝试
   - 调整向量相似度阈值为 0.17，提高召回率

## 2. 相似度检索实现

### 2.1 核心实现

RAGFlow 在 `rag/nlp/search.py` 中的 `rerank` 方法实现了相似度检索：

```python
def rerank(self, sres, query, tkweight=0.3,
           vtweight=0.7, cfield="content_ltks",
           rank_feature: dict | None = None
           ):
    _, keywords = self.qryr.question(query)
    vector_size = len(sres.query_vector)
    vector_column = f"q_{vector_size}_vec"
    zero_vector = [0.0] * vector_size
    ins_embd = []
    for chunk_id in sres.ids:
        vector = sres.field[chunk_id].get(vector_column, zero_vector)
        if isinstance(vector, str):
            vector = [get_float(v) for v in vector.split("\t")]
        ins_embd.append(vector)
    if not ins_embd:
        return [], [], []

    # 构建文本特征
    ins_tw = []
    for i in sres.ids:
        content_ltks = list(OrderedDict.fromkeys(sres.field[i][cfield].split()))
        title_tks = [t for t in sres.field[i].get("title_tks", "").split() if t]
        question_tks = [t for t in sres.field[i].get("question_tks", "").split() if t]
        important_kwd = sres.field[i].get("important_kwd", [])
        tks = content_ltks + title_tks * 2 + important_kwd * 5 + question_tks * 6
        ins_tw.append(tks)

    # 计算特征得分
    rank_fea = self._rank_feature_scores(rank_feature, sres)

    # 计算混合相似度
    sim, tksim, vtsim = self.qryr.hybrid_similarity(sres.query_vector,
                                                    ins_embd,
                                                    keywords,
                                                    ins_tw, tkweight, vtweight)

    return sim + rank_fea, tksim, vtsim
```

### 2.2 技术特点

1. **混合相似度计算**：
   - 结合关键词相似度和向量相似度
   - 支持通过权重参数调整两种相似度的比重

2. **特征增强**：
   - 对不同文本部分赋予不同权重：标题 * 2，重要关键词 * 5，问题 * 6
   - 考虑页面排名等特征得分

3. **相似度阈值**：
   - 通过 `similarity_threshold` 参数控制最小相似度阈值
   - 默认值为 0.2，低于此值的结果会被过滤

## 3. 关键字检索实现

### 3.1 核心实现

RAGFlow 在 `rag/nlp/search.py` 中的多个方法实现了关键字检索：

```python
# 提取查询关键词
def search(self, req, idx_names: str | list[str], kb_ids: list[str], emb_mdl=None, highlight: bool | list | None = None, rank_feature: dict | None = None):
    # ...
    matchText, keywords = self.qryr.question(qst, min_match=0.3)
    # ...

# 计算关键词相似度
def rerank(self, sres, query, tkweight=0.3, vtweight=0.7, cfield="content_ltks", rank_feature: dict | None = None):
    # ...
    _, keywords = self.qryr.question(query)
    # ...
    ins_tw = []
    for i in sres.ids:
        content_ltks = list(OrderedDict.fromkeys(sres.field[i][cfield].split()))
        title_tks = [t for t in sres.field[i].get("title_tks", "").split() if t]
        question_tks = [t for t in sres.field[i].get("question_tks", "").split() if t]
        important_kwd = sres.field[i].get("important_kwd", [])
        tks = content_ltks + title_tks * 2 + important_kwd * 5 + question_tks * 6
        ins_tw.append(tks)
    # ...

# 使用重排模型时的关键词相似度计算
def rerank_by_model(self, rerank_mdl, sres, query, tkweight=0.3, vtweight=0.7, cfield="content_ltks", rank_feature: dict | None = None):
    _, keywords = self.qryr.question(query)
    # ...
    tksim = self.qryr.token_similarity(keywords, ins_tw)
    # ...
```

### 3.2 技术特点

1. **关键词提取**：
   - 通过 `self.qryr.question` 方法从查询中提取关键词
   - 支持设置最小匹配度 `min_match`

2. **关键词权重**：
   - 对不同位置的关键词赋予不同权重
   - 重要关键词权重最高，其次是问题和标题

3. **关键词匹配**：
   - 通过 `token_similarity` 计算关键词相似度
   - 结合向量相似度形成混合相似度

## 4. 重排实现

### 4.1 核心实现

RAGFlow 实现了两种重排方式：

#### 4.1.1 内部重排

```python
def rerank(self, sres, query, tkweight=0.3, vtweight=0.7, cfield="content_ltks", rank_feature: dict | None = None):
    # ...
    sim, tksim, vtsim = self.qryr.hybrid_similarity(sres.query_vector, ins_embd, keywords, ins_tw, tkweight, vtweight)
    return sim + rank_fea, tksim, vtsim
```

#### 4.1.2 模型重排

```python
def rerank_by_model(self, rerank_mdl, sres, query, tkweight=0.3, vtweight=0.7, cfield="content_ltks", rank_feature: dict | None = None):
    _, keywords = self.qryr.question(query)
    # ...
    tksim = self.qryr.token_similarity(keywords, ins_tw)
    vtsim, _ = rerank_mdl.similarity(query, [remove_redundant_spaces(" ".join(tks)) for tks in ins_tw])
    # ...
    return tkweight * np.array(tksim) + vtweight * vtsim + rank_fea, tksim, vtsim
```

### 4.2 重排模型集成

RAGFlow 在 `rag/llm/rerank_model.py` 中集成了多种重排模型：

1. **JinaRerank**：使用 Jina AI 的重排模型
2. **XInferenceRerank**：使用 XInference 部署的重排模型
3. **OpenAI_APIRerank**：使用 OpenAI API 兼容的重排模型
4. **CoHereRerank**：使用 Cohere 的重排模型
5. **SILICONFLOWRerank**：使用 SiliconFlow 的重排模型
6. **BaiduYiyanRerank**：使用百度文心一言的重排模型
7. **VoyageRerank**：使用 Voyage AI 的重排模型

### 4.3 技术特点

1. **多模型支持**：
   - 集成多种主流重排模型
   - 统一的接口设计，方便切换

2. **混合重排策略**：
   - 结合关键词相似度和重排模型得分
   - 支持通过权重参数调整

3. **特征增强**：
   - 考虑页面排名等特征
   - 对不同文本部分赋予不同权重

## 5. 检索流程整合

### 5.1 完整检索流程

```python
def retrieval(self, question, embd_mdl, tenant_ids, kb_ids, page, page_size, similarity_threshold=0.2,
              vector_similarity_weight=0.3, top=1024, doc_ids=None, aggs=True,
              rerank_mdl=None, highlight=False,
              rank_feature: dict | None = {PAGERANK_FLD: 10}):
    # 1. 构建检索请求
    RERANK_LIMIT = math.ceil(64/page_size) * page_size if page_size>1 else 1
    req = {"kb_ids": kb_ids, "doc_ids": doc_ids, "page": math.ceil(page_size*page/RERANK_LIMIT), "size": RERANK_LIMIT,
           "question": question, "vector": True, "topk": top,
           "similarity": similarity_threshold,
           "available_int": 1}

    # 2. 执行多路召回
    sres = self.search(req, [index_name(tid) for tid in tenant_ids],
                       kb_ids, embd_mdl, highlight, rank_feature=rank_feature)

    # 3. 执行重排
    if rerank_mdl and sres.total > 0:
        sim, tsim, vsim = self.rerank_by_model(rerank_mdl,
                                               sres, question, 1 - vector_similarity_weight,
                                               vector_similarity_weight,
                                               rank_feature=rank_feature)
    else:
        lower_case_doc_engine = os.getenv('DOC_ENGINE', 'elasticsearch')
        if lower_case_doc_engine in ["elasticsearch","opensearch"]:
            # ElasticSearch doesn't normalize each way score before fusion.
            sim, tsim, vsim = self.rerank(
                sres, question, 1 - vector_similarity_weight, vector_similarity_weight,
                rank_feature=rank_feature)
        else:
            # Don't need rerank here since Infinity normalizes each way score before fusion.
            sim = [sres.field[id].get("_score", 0.0) for id in sres.ids]
            sim = [s if s is not None else 0. for s in sim]
            tsim = sim
            vsim = sim

    # 4. 排序和过滤
    sim_np = np.array(sim, dtype=np.float64)
    idx = np.argsort(sim_np * -1)  # 降序排序
    filtered_count = (sim_np >= similarity_threshold).sum()
    ranks["total"] = int(filtered_count)

    # 5. 构建结果
    for i in idx:
        if np.float64(sim[i]) < similarity_threshold:
            break
        # ... 构建返回结果 ...

    return ranks
```

### 5.2 技术特点

1. **端到端检索流程**：
   - 从查询处理到结果返回的完整流程
   - 支持分页、排序、过滤等功能

2. **智能阈值处理**：
   - 根据相似度阈值过滤结果
   - 自动计算符合阈值的结果数量

3. **存储引擎适配**：
   - 根据不同的存储引擎（Elasticsearch、OpenSearch、Infinity）采用不同的处理策略
   - 对 Infinity 等已经在存储层进行融合的引擎，跳过重复的重排步骤

## 6. 技术优势

1. **多模态检索**：
   - 支持文本、向量等多种检索方式
   - 灵活的融合策略

2. **可扩展性**：
   - 模块化设计，易于添加新的检索方式
   - 支持多种重排模型的集成

3. **性能优化**：
   - 批量处理和分页机制
   - 智能阈值调整

4. **可配置性**：
   - 支持通过参数调整检索策略
   - 权重、阈值等参数可配置

## 7. 代码优化建议

1. **性能优化**：
   - 考虑使用缓存机制减少重复计算
   - 对大规模检索结果采用更高效的排序算法

2. **功能增强**：
   - 增加更多的检索方式，如知识图谱检索
   - 支持更复杂的融合策略

3. **可观测性**：
   - 增加检索过程的详细日志
   - 提供检索性能的监控指标

4. **代码质量**：
   - 增加单元测试覆盖
   - 优化代码结构，提高可读性

## 8. 总结

RAGFlow 的检索增强技术实现了完整的多路召回、相似度检索、关键字检索和重排功能，通过灵活的融合策略和多模型支持，提供了高质量的检索结果。其核心优势在于：

1. **多路召回**：结合文本和向量检索，提高召回率
2. **混合相似度**：综合考虑关键词和语义相似度
3. **多模型重排**：支持多种先进的重排模型
4. **可配置性**：通过参数调整适应不同场景
5. **存储引擎适配**：针对不同存储引擎优化检索策略

这些技术的实现使得 RAGFlow 能够在各种场景下提供准确、相关的检索结果，为后续的回答生成提供高质量的上下文信息。