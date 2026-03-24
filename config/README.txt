Portable configuration
======================

Version 1 policy
----------------

- Cloud API usage is the supported default.
- Local large-model packaging is out of scope for v1.
- Production API keys must never be baked into the portable artifact.

Required settings
-----------------

Edit config/.env and provide values for:

- COPAW_HOST
- COPAW_PORT
- COPAW_WORKING_DIR
- COPAW_SECRET_DIR
- DASHSCOPE_API_KEY (or another supported provider key you wire in later)

Startup validation checklist
----------------------------

Before launch, the portable runtime should confirm:

- config/.env is readable
- the selected port is free
- the working and secret directories resolve inside the portable tree
- the configured API key is either present or intentionally deferred to in-app setup

Support policy
--------------

- Windows x64 only for v1
- Browser-based local UI
- No host Python required
