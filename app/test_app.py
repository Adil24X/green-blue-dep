import os, unittest
from app import app
class AppTests(unittest.TestCase):
    def setUp(self): self.client = app.test_client(); os.environ.pop('HEALTH_FAIL', None)
    def test_root(self): self.assertEqual(self.client.get('/').status_code, 200)
    def test_health_ok(self): self.assertEqual(self.client.get('/health').status_code, 200)
    def test_health_failure(self):
        os.environ['HEALTH_FAIL'] = 'true'
        try: self.assertEqual(self.client.get('/health').status_code, 503)
        finally: os.environ.pop('HEALTH_FAIL', None)
if __name__ == '__main__': unittest.main()
