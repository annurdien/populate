import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

// Macro implementations build for the host, so the corresponding module is not available when cross-compiling. Cross-compiled tests may still make use of the macro itself in end-to-end tests.
#if canImport(PopulateMacrosMacros)
import PopulateMacrosMacros

let testMacros: [String: Macro.Type] = [
    "Prefilled": PrefilledMacro.self,
]
#endif

final class PopulateMacrosTests: XCTestCase {
    func testPrefilledMacro() throws {
        #if canImport(PopulateMacrosMacros)
        assertMacroExpansion(
            """
            @Prefilled
            struct Sample { let name: String; let count: Int? }
            """,
            expandedSource: """
            struct Sample { let name: String; let count: Int? 

                public static func mock() -> Self {
                    .init(name: "sample", count: nil)
                }

                public static func prefilled() -> Self {
                    .init(name: "sample", count: nil)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testPrefilledMacroFillOptionals() throws {
        #if canImport(PopulateMacrosMacros)
        assertMacroExpansion(
            """
            @Prefilled(fillOptionals: true)
            struct Sample2 { let name: String?; let active: Bool? }
            """,
            expandedSource: """
            struct Sample2 { let name: String?; let active: Bool? 

                public static func mock() -> Self {
                    .init(name: "sample", active: false)
                }

                public static func prefilled() -> Self {
                    .init(name: "sample", active: false)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testPrefilledMacroWithNestedOptionalStruct() throws {
        #if canImport(PopulateMacrosMacros)
        assertMacroExpansion(
            """
            struct Inner { let value: Int = 0; let label: String? = nil }
            @Prefilled
            struct Container { let inner: Inner? }
            """,
            expandedSource: """
            struct Inner { let value: Int = 0; let label: String? = nil 
            }
            struct Container { let inner: Inner? 

                public static func mock() -> Self {
                    .init(inner: nil)
                }

                public static func prefilled() -> Self {
                    .init(inner: nil)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testPrefilledMacroWithNestedOptionalStructFilled() throws {
        #if canImport(PopulateMacrosMacros)
        assertMacroExpansion(
            """
            struct Inner { let value: Int = 0; let label: String? = nil }
            @Prefilled(fillOptionals: true)
            struct Container2 { let inner: Inner? }
            """,
            expandedSource: """
            struct Inner { let value: Int = 0; let label: String? = nil 
            }
            struct Container2 { let inner: Inner? 

                public static func mock() -> Self {
                    .init(inner: nil)
                }

                public static func prefilled() -> Self {
                    .init(inner: nil)
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testArrayPopulation() throws {
        #if canImport(PopulateMacrosMacros)
        assertMacroExpansion(
            """
            @Prefilled
            struct Numbers { let values: [Int] }
            @Prefilled(fillOptionals: true)
            struct MaybeStrings { let texts: [String]? }
            """,
            expandedSource: """
            struct Numbers { let values: [Int] 

                public static func mock() -> Self {
                    .init(values: [0, 0, 0])
                }

                public static func prefilled() -> Self {
                    .init(values: [0, 0, 0])
                }
            }
            struct MaybeStrings { let texts: [String]? 

                public static func mock() -> Self {
                    .init(texts: ["sample", "sample", "sample"])
                }

                public static func prefilled() -> Self {
                    .init(texts: ["sample", "sample", "sample"])
                }
            }
            """,
            macros: testMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }
}
