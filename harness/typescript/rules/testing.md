# TypeScript Testing

> Extends ../common/rules/testing.md

## Framework

- **Jest** for unit and integration tests. `ts-jest` or `vitest` are acceptable
  alternatives — match whatever the project already uses (Vite/React projects
  like smarshmallow often pair naturally with **Vitest**).
- **React Testing Library** for component tests (not Enzyme).
- NestJS (corn): Jest is the default; use `@nestjs/testing` `Test.createTestingModule`
  for module/provider tests.

## Test File Location

- Co-located `<name>.test.ts` / `<component>.test.tsx` next to the source, OR
- A sibling `__tests__/` directory.

Pick one convention per project and keep it consistent.

## Patterns

```typescript
// Unit test
describe('calculateTotal', () => {
  it('sums line items with tax', () => {
    const result = calculateTotal({ subtotal: 100, taxRate: 0.1 })
    expect(result).toBe(110)
  })

  it('throws on a negative subtotal', () => {
    expect(() => calculateTotal({ subtotal: -1, taxRate: 0.1 }))
      .toThrow(/subtotal/i)
  })
})

// Component test (React Testing Library)
import { render, screen, fireEvent } from '@testing-library/react'

it('shows an error when email is empty on submit', () => {
  render(<LoginForm />)
  fireEvent.click(screen.getByRole('button', { name: /submit/i }))
  expect(screen.getByText(/email is required/i)).toBeInTheDocument()
})
```

## Coverage

```bash
jest --coverage          # or: vitest run --coverage
# Minimum: 80% lines, functions, branches
```

Follow the TDD loop in the common testing rule: write the failing test first,
implement the minimum to pass, then refactor.
