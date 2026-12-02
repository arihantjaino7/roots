from fastapi.testclient import TestClient
from main import app
client = TestClient(app)
def test_retrieval_english():
    body = client.post('/ask', json={'question': 'How do I share an experience?', 'language': 'en'}).json()
    assert body['matched'] and 'review' in body['answer'] and body['sources']
def test_hindi_and_unknown():
    assert 'मिट्टी' in client.post('/ask', json={'question': 'मिट्टी की जाँच', 'language': 'hi'}).json()['answer']
    assert not client.post('/ask', json={'question': 'What pesticide dose?', 'language': 'en'}).json()['matched']
def test_validation():
    assert client.post('/ask', json={'question': '', 'language': 'en'}).status_code == 422
    assert client.post('/ask', json={'question': 'hello', 'language': 'xx'}).status_code == 422
