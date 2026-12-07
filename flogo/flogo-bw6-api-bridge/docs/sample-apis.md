# Sample APIs

The Marketplace entry installs seven sample APIs in the catalog, ordered from a one-operation greeting API to an
API with 20 operations. Each is a valid Swagger 2.0 definition in JSON. Each level adds API constructs to the level
before it.

| API | Level | Paths / operations | Definitions | Adds |
|---|---|---|---|---|
| `bridge-message-api` | 1: trivial | 1 / 1 | 2 | `POST /message`: `{"user": "..."}` → `{"message": "Hello ..."}` |
| `bridge-message-methods-api` | 1: trivial | 1 / 5 | 2 | `GET` and `DELETE /message?user=...`, and `POST`, `PUT` and `PATCH /message` with `{"user": "..."}`, all → `{"message": "..."}` |
| `bridge-customer-api` | 2: simple | 2 / 2 | 4 | A path parameter, a nested object (`Address`), an enum, `email` and `date-time` formats, 400 and 404 error responses |
| `bridge-order-api` | 3: moderate | 3 / 5 | 10 | `GET`, `POST`, `PUT` and `DELETE`, shared parameters, request and response headers (`X-Correlation-ID`, `Location`), paging, arrays of objects, a shared enum, 201, 204, 409 and 422 |
| `bridge-inventory-api` | 4: complex | 6 / 10 | 12 | A `basePath`, API-key security, `PATCH`, optimistic locking (`If-Match`, `ETag`, 412), shared responses, `allOf`, an `additionalProperties` map, `readOnly`, `pattern` |
| `bridge-payment-api` | 5: very complex | 6 / 8 | 22 | OAuth2 with scopes per operation, `Idempotency-Key`, polymorphism (`discriminator` with `allOf` subtypes), money in minor units (`int64`), 202, 402 and 429 with `Retry-After`, cursor paging, action sub-resources (capture, cancel, refund) |
| `bridge-logistics-api` | 6: extreme | 14 / 20 | 45 | OAuth2 or an API key, multipart file upload, binary downloads (PDF, PNG), polymorphic tracking events, nested GeoJSON arrays, asynchronous batch jobs (202 with `Location`), webhooks, `x-` vendor extensions |

## Which sample APIs bridge end to end

The bridges send `{"user": "..."}` and reply `{"message": "..."}` (see
[The API contract](index.md#the-api-contract)). Only the two Message APIs follow that contract.

| | `bridge-message-api`, `bridge-message-methods-api` | The other five |
|---|---|---|
| Flogo app (`--only flogo`) | ✓ | ✓ Designed and built, with one flow per operation. Only the `POST` of the first path is bridged, with the `{"user": "..."}` sample payload instead of the schema of the API. |
| BW6 app | ✓ | ✗ The scripts stop before the design, with an error that names the missing field |
| Local test and TIBCO Platform deployment | ✓ | ✗ They need both apps |

!!! tip "See how Flogo implements a complex API"
    Run a bridge template with one of the other five APIs, then run `./run-bridge.sh --only flogo`. The Flogo app
    implements every operation of the API as a flow that you can open in Visual Studio Code.

## Notes for your own APIs

The sample APIs were tested with the Flogo design CLI of the Visual Studio Code extension, the Flogo app build CLI
1.1.1 and BW6 6.12. All seven import in both products. Keep these points in mind for the APIs that you bridge:

- **Recursive schemas**: the Flogo design CLI cannot import a schema that refers to itself, such as a `Location`
  with `children` of type `Location`. The Logistics API uses a separate `LocationSummary` for the children.
- **Array query parameters**: the BW6 Swagger import rejects the whole API when a query parameter has
  `type: array`. The sample APIs use a string with a comma-separated list instead.
- **Numeric bounds**: give a number both a `minimum` and a `maximum`. With only one of them, the BW6 schema has an
  invalid or a missing bound.
- **Patterns**: BW6 copies a `pattern` into its XML schema as is. An XML schema pattern always matches the whole
  value, and `^` and `$` are ordinary characters in it, so leave them out.
- **Base path**: the Flogo REST trigger serves the paths without the `basePath`, for example `/shipments` instead of
  `/logistics/v3/shipments`.
