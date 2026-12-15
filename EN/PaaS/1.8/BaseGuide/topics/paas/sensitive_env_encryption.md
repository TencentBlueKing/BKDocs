# Sensitive Environment Variable Encryption

## Overview

After the **Sensitive Environment Variable Encryption** feature is enabled, the platform stores and displays sensitive environment variables injected into containers in encrypted form. This includes database passwords supplied by add-ons and custom environment variables marked as sensitive. It prevents sensitive information from appearing in plaintext on platform pages and in configuration records.

When an application starts, the platform also injects the information required for decryption. Applications built with the BlueKing Go or Python development framework are decrypted automatically, so business code can continue to read environment variables as usual without changes.

This feature changes only how sensitive variables are transferred when the container starts and how they are handled on the platform. It does not change variable names, how business code reads them, or the environments in which they take effect. After changing an environment variable or the feature setting, redeploy the application for the new configuration to be injected into running containers.

## Before You Start

- Only environment variables that the platform recognizes or that are marked as sensitive are encrypted. Other environment variables are unaffected.
- Encryption protects variables while they are stored and displayed. Applications still need plaintext values at runtime, so follow the principle of least privilege and do not print sensitive variables in logs, exception messages, or debugging output.
- `BKPAAS_ENCRYPT_SECRET_KEY` and `BKPAAS_ENCRYPTED_ENV_KEYS` are internal environment variables injected by the platform for decryption. Do not modify, override, or output their values in your application.
- Applications that do not use a BlueKing development framework must decrypt the variables themselves. Decryption must run at the application entry point before any sensitive variable is read. Otherwise, package-level variables, initialization code, or dependencies may receive ciphertext.

> Tip: If this feature is not enabled, or the application has no sensitive variables to decrypt, the examples below return immediately and do not affect application startup.

## Python Decryption Example

```python
import os

from blue_krill.encrypt.handler import EncryptHandler
from blue_krill.encoding import force_bytes

CIPHER_PREFIX = "bkpaas_enc$"


def decrypt_encrypted_environment():
    """Decrypt PaaS-injected encrypted environment variables in place.

    This function must be called first at the application entry point so that all
    subsequent os.environ.get calls receive plaintext values.
    """
    key = os.environ.get("BKPAAS_ENCRYPT_SECRET_KEY")
    encrypted_keys = os.environ.get("BKPAAS_ENCRYPTED_ENV_KEYS", "")
    if not key or not encrypted_keys:
        return  # Encryption is not enabled on the platform; no action is needed.

    handler = EncryptHandler(secret_key=force_bytes(key))
    for name in encrypted_keys.split(","):
        name = name.strip()
        if not name:
            continue
        raw = os.environ.get(name, "")
        if raw.startswith(CIPHER_PREFIX):
            os.environ[name] = handler.decrypt(raw[len(CIPHER_PREFIX):])
```

For WSGI, ASGI, or other Python applications, call `decrypt_encrypted_environment()` before loading framework configuration such as Django or Flask, and before importing business modules that may read environment variables.

## Go Decryption Example

> Tip: If an existing `init()` function or package-level variable reads a sensitive variable before `main()`, defer that read until after `DecryptEncryptedEnvironment()` is called, or move the decryption call into the earliest `init()` function.

```go
package main

import (
    "crypto/cipher"
    "encoding/base64"
    "fmt"
    "log"
    "os"
    "strings"

    "github.com/emmansun/gmsm/sm4"
    "github.com/fernet/fernet-go"
)

const (
    paasEncryptSecretKeyEnv = "BKPAAS_ENCRYPT_SECRET_KEY" // Decryption key injected by the platform
    paasEncryptedEnvKeysEnv = "BKPAAS_ENCRYPTED_ENV_KEYS" // Comma-separated names of variables to decrypt
    paasCipherPrefix        = "bkpaas_enc$"               // PaaS ciphertext prefix
    fernetCipherPrefix      = "bkcrypt$"                  // Fernet algorithm prefix
    sm4CTRCipherPrefix      = "sm4ctr$"                   // SM4-CTR algorithm prefix
)

// DecryptEncryptedEnvironment decrypts PaaS-injected encrypted environment
// variables in place. It must be called first at the application entry point
// so that all subsequent os.Getenv calls receive plaintext values.
func DecryptEncryptedEnvironment() error {
    secretKey := os.Getenv(paasEncryptSecretKeyEnv)
    encryptedKeys := os.Getenv(paasEncryptedEnvKeysEnv)
    if secretKey == "" || encryptedKeys == "" {
        return nil // Encryption is not enabled on the platform; no action is needed.
    }

    for _, name := range strings.Split(encryptedKeys, ",") {
        name = strings.TrimSpace(name)
        if name == "" {
            continue
        }

        raw := os.Getenv(name)
        if !strings.HasPrefix(raw, paasCipherPrefix) {
            continue // Skip values that were not encrypted by the platform.
        }

        plaintext, err := decryptEncryptedValue(secretKey, strings.TrimPrefix(raw, paasCipherPrefix))
        if err != nil {
            return fmt.Errorf("decrypt environment variable %s: %w", name, err)
        }
        if err := os.Setenv(name, plaintext); err != nil {
            return fmt.Errorf("set decrypted environment variable %s: %w", name, err)
        }
    }
    return nil
}

// decryptEncryptedValue selects a decryption algorithm by ciphertext prefix,
// matching the PaaS platform's EncryptHandler.
func decryptEncryptedValue(secretKey, payload string) (string, error) {
    switch {
    case strings.HasPrefix(payload, fernetCipherPrefix):
        return decryptFernet(secretKey, payload)
    case strings.HasPrefix(payload, sm4CTRCipherPrefix):
        return decryptSM4CTR(secretKey, payload)
    default:
        return payload, nil // Preserve historical ciphertext with no prefix.
    }
}

func decryptFernet(secretKey, payload string) (string, error) {
    key, err := fernet.DecodeKey(secretKey)
    if err != nil {
        return "", fmt.Errorf("decode Fernet key: %w", err)
    }
    token := []byte(strings.TrimPrefix(payload, fernetCipherPrefix))
    plaintext := fernet.VerifyAndDecrypt(token, 0, []*fernet.Key{key})
    if plaintext == nil {
        return "", fmt.Errorf("invalid Fernet token")
    }
    return string(plaintext), nil
}

func decryptSM4CTR(secretKey, payload string) (string, error) {
    if len(secretKey) < sm4.BlockSize {
        return "", fmt.Errorf("invalid PaaS SM4 encryption secret key")
    }
    ciphertextWithIV, err := base64.StdEncoding.DecodeString(strings.TrimPrefix(payload, sm4CTRCipherPrefix))
    if err != nil {
        return "", fmt.Errorf("decode SM4-CTR token: %w", err)
    }
    if len(ciphertextWithIV) < sm4.BlockSize {
        return "", fmt.Errorf("invalid SM4-CTR token length")
    }
    block, err := sm4.NewCipher([]byte(secretKey[:sm4.BlockSize]))
    if err != nil {
        return "", fmt.Errorf("initialize SM4 cipher: %w", err)
    }
    plaintext := make([]byte, len(ciphertextWithIV)-sm4.BlockSize)
    cipher.NewCTR(block, ciphertextWithIV[:sm4.BlockSize]).XORKeyStream(plaintext, ciphertextWithIV[sm4.BlockSize:])
    return string(plaintext), nil
}

func main() {
    // Important: decrypt before reading any sensitive environment variables.
    if err := DecryptEncryptedEnvironment(); err != nil {
        log.Fatalf("decrypt encrypted environment failed: %v", err)
    }

    // Business code can now read the plaintext values as usual.
    // dbPassword := os.Getenv("DB_PASSWORD")
    // _ = dbPassword
}
```

## Troubleshooting

If an application reads a value beginning with `bkpaas_enc$` after startup, the decryption logic was probably not run or ran too late. Confirm that the application uses a BlueKing development framework that supports this feature. Otherwise, make sure the decryption function is called before configuration loading, package initialization, and business code. If decryption fails, allow the application to fail during startup with error context, but never print the ciphertext or decryption key in the error message.
