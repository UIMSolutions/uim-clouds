# UIM Clouds

The default DUB library exports only the object storage port. Pick a provider
explicitly. The default build and memory tests require no cloud credentials,
network services or external D packages.

| DUB suffix | Directory | Status |
| --- | --- | --- |
| :core | core | ObjectStore contract |
| :http | http | Shared URI helpers and JSON response handling |
| :testing | testing | In-memory test fixture |
| :aws | aws | Experimental AWS client |
| :azure | azure | Experimental Azure client |
| :gcp | gcp | Experimental Google Cloud client |
| :sap-btp | btp | Experimental SAP BTP client |
| :google-distributedcloud | gdc | Experimental Google Distributed Cloud client |

The provider clients predate ObjectStore. They do not yet implement it.
CI checks the layout, builds the default library and tests the memory fixture,
HTTP helpers and five individual provider packages with DMD and LDC. Provider
builds resolve vibe-http via DUB. Tests make no live requests. Non-2xx
responses and malformed JSON raise exceptions. Empty success bodies yield
JSON null. XML responses (including AWS EC2 Query) need a separate decoder.
Do not use the experimental clients with production credentials.

## Offline verification

With DUB, a D compiler and Python 3 installed, run from the repository root:

```sh
python3 tools/check_packages.py
dub describe --skip-registry=all
dub build --skip-registry=all
dub test --root=http --skip-registry=all
dub test --root=testing --skip-registry=all
```

Applications depend on narrow ports and inject an implementation at startup.
The memory fixture isolates data by instance. It does not enforce security
domains. Keep authorization and credential provisioning outside the fixture.

## Migration notes

The root previously requested missing docker, kubernetes, lxc, namespaces
and podman packages. They had no DUB package directories in this revision.
The BTP and distributed cloud package names remain unchanged.

The legacy UIMSolutions repositories cloud-aws, cloud-azure and uim-cloud
contain placeholder D modules. Their manifests identify unrelated packages
(uim-postgres or uim-html). No executable or template is imported here.
The provider modules have no UIM Framework imports, so the obsolete direct
dependency was removed. Re-evaluate reuse when implementing concrete ports.
