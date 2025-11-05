FROM python:3.12
WORKDIR /app
COPY . .
RUN pip install -r requirments.txt
EXPOSE 5000
ENTRYPOINT ["python3","app.py"]