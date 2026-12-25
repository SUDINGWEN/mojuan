FROM python:3.12-slim

WORKDIR /app

# 源码、网页和题库都打包在 mojuan-app.zip 中（保留 examlib/、web/、data/ 的目录结构）。
COPY mojuan-app.zip /tmp/mojuan-app.zip
RUN python -c "import zipfile; zipfile.ZipFile('/tmp/mojuan-app.zip').extractall('/app')" \
    && rm -f /tmp/mojuan-app.zip

RUN pip install --no-cache-dir -r requirements.txt

# Render / Koyeb 之类会注入 PORT；容器内默认监听 0.0.0.0
ENV MOJUAN_HOST=0.0.0.0
ENV PORT=8777
# 可选：
#   MOJUAN_PASSWORD=your-password   打开网页时的访问口令（公网强烈建议设）
#   MOJUAN_AI_API_KEY / MOJUAN_AI_BASE_URL / MOJUAN_AI_MODEL   AI 接口（不设则用 data/settings.json 或本地要点解析）
#   MOJUAN_DATA_DIR=/data           有持久盘时把数据放挂载卷（没有就用镜像里自带的 /app/data）

EXPOSE 8777
CMD ["python", "server.py", "--no-browser", "--host", "0.0.0.0"]

# 本地 Docker：
#   docker build -t mojuan .
#   docker run -d --name mojuan -p 8777:8777 -e MOJUAN_PASSWORD=your-password \
#     --restart unless-stopped mojuan
# 有持久盘时再加： -v /srv/mojuan-data:/data -e MOJUAN_DATA_DIR=/data
