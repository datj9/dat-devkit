# Python Testing

> Extends ../common/rules/testing.md

## Framework

- **pytest** with **pytest-cov** for coverage.
- Add framework plugins as needed (e.g. `pytest-asyncio` for async code,
  `pytest-django` if a Django app is involved).
- **factory_boy** is fine for building test fixtures/objects.

## Test Markers

Mark every test by the I/O it touches so suites can be run selectively:

- `@pytest.mark.unit` — no database or network I/O.
- `@pytest.mark.integration` — hits a database, external service, or filesystem.

## Test File Location

Mirror the source tree: `src/api/orders.py` → `tests/api/test_orders.py`.

## Patterns

```python
@pytest.mark.unit
def test_calculate_total_sums_with_tax():
    result = calculate_total(subtotal=100, tax_rate=0.1)
    assert result == 110.0


@pytest.mark.unit
def test_calculate_total_rejects_negative_subtotal():
    with pytest.raises(ValueError, match="subtotal"):
        calculate_total(subtotal=-1, tax_rate=0.1)


@pytest.mark.integration
def test_order_endpoint_returns_401_for_unauthenticated(api_client):
    response = api_client.get('/api/v1/orders/')
    assert response.status_code == 401
```

Use fixtures for shared setup; prefer `factory_boy` factories over hand-built
dicts for domain objects.

## Coverage

```bash
pytest --cov=. --cov-report=term-missing
pytest --cov=. --cov-fail-under=80
```

Follow the TDD loop in the common testing rule: failing test first, minimal
implementation to pass, then refactor.
