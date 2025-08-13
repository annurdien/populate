/// Attached macro that generates static factory methods `mock()` and `prefilled()` for a struct / class.
/// The factories return an instance populated with placeholder values derived from the stored properties.
///
/// Basic usage:
/// ```swift
/// @Prefilled
/// struct User { let id: Int; let name: String; let nickname: String? }
/// // Synthesized:
/// // static func mock() -> Self { .init(id: 0, name: "sample", nickname: nil) }
/// ```
///
/// Filling optionals:
/// By default, optional properties are set to `nil`. Pass `fillOptionals: true` to populate them with placeholders.
/// ```swift
/// @Prefilled(fillOptionals: true)
/// struct Flags { let title: String?; let enabled: Bool? }
/// // mock(): title = "sample", enabled = false
/// ```
///
/// Placeholder rules (non-optional or when `fillOptionals: true`):
/// - String -> "sample"
/// - Int / UInt family -> 0
/// - Float / Double family -> 0.0
/// - Bool -> false
/// - Other types -> `.init()` (must have an accessible default initializer) or `nil` if optional and `fillOptionals` is false
///
/// Nested types:
/// Add `@Prefilled` to nested structs if you also want their own factories. The parent macro does not recursively populate nested objects with their own mocks (they will be `nil` if optional / `.init()` if non-optional).
///
/// Limitations / Notes:
/// - Multi-binding declarations like `let a: Int, b: Int` are skipped.
/// - Computed properties are ignored.
/// - For custom non-primitive types without default initializers you may need to extend the generated factories manually.
@attached(member, names: named(mock), named(prefilled))
public macro Prefilled(fillOptionals: Bool = false) = #externalMacro(module: "PopulateMacrosMacros", type: "PrefilledMacro")
