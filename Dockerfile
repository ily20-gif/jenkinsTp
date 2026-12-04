FROM python:3.10-slim
RUN pip install --upgrade pip "setuptools>=78.1.1" wheel
WORKDIR /app
COPY . /app
RUN pip install -r requirements.txt
CMD ["python", "src/app.py"]
