import base64
import time
import urllib.parse
import rsa
import json
from dotenv import load_dotenv
import os

load_dotenv()


private_key_path = os.getenv('PRIVATE_KEY_PATH')
key_pair_id = os.getenv('KEY_PAIR_ID')
resource_url = os.getenv('RESOURCE_URL')

expire_time = int(time.time()) + 31536000  # URL expires in 1 hour

# --- 1. Define custom policy (no whitespace) ---
policy = {
    "Statement": [{
        # "Resource": resource_url,
        "Condition": {
            "DateLessThan": {"AWS:EpochTime": expire_time}
        }
    }]
}

# Minify JSON (remove spaces)
policy_json = json.dumps(policy, separators=(',', ':'))

# --- 2. Sign the policy with RSA SHA-1 ---
with open(private_key_path, "rb") as pk_file:
    content = pk_file.read()
    private_key = rsa.PrivateKey.load_pkcs1(content)

# Sign using SHA-1
signature = rsa.sign(policy_json.encode("utf-8"), private_key, "SHA-1")

# --- 3. Base64 encode and make URL-safe ---
def url_safe_base64(b):
    return base64.b64encode(b).decode("utf-8")\
        .replace('+', '-')\
        .replace('=', '_')\
        .replace('/', '~')

signature_encoded = url_safe_base64(signature)
policy_encoded = url_safe_base64(policy_json.encode("utf-8"))

# --- 4. Construct signed URL ---
signed_url = (
    f"{resource_url}"
    f"?Policy={urllib.parse.quote(policy_encoded)}"
    f"&Signature={urllib.parse.quote(signature_encoded)}"
    f"&Key-Pair-Id={key_pair_id}"
)

print("Signed URL:")
print(signed_url)
