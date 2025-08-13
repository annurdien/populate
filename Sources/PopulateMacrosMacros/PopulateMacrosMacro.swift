import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

@main
struct PopulateMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        PrefilledMacro.self
    ]
}

/// Generates `mock()` and `prefilled()` static factory methods with naive placeholder values
/// based on the stored properties of a struct or class the macro is attached to.
public struct PrefilledMacro: MemberMacro {
    struct Property {
        let name: TokenSyntax
        let type: TypeSyntax
        let optional: Bool
    }
    
    public static func expansion(
        of node: AttributeSyntax, providingMembersOf decl: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        var fillOptionals = false
        if let argumentList = node.arguments?.as(LabeledExprListSyntax.self) {
            for arg in argumentList {
                if arg.label?.text == "fillOptionals" {
                    if let boolLit = arg.expression.as(BooleanLiteralExprSyntax.self) {
                        fillOptionals = boolLit.literal.text == "true"
                    }
                }
            }
        }
        let memberBlock: MemberBlockSyntax
        switch Syntax(decl).kind {
        case .structDecl:
            memberBlock = decl.as(StructDeclSyntax.self)!.memberBlock
        case .classDecl:
            memberBlock = decl.as(ClassDeclSyntax.self)!.memberBlock
        default:
            return []
        }
        
        let variableDecls = memberBlock.members
            .compactMap { $0.decl.as(VariableDeclSyntax.self) }
            .filter { decl in
                guard decl.bindings.count == 1, let binding = decl.bindings.first else {
                    return false
                }
                return binding.accessorBlock == nil
            }
        
        func defaultExpr(for type: TypeSyntax, isOptional: Bool) -> ExprSyntax {
            let text = type.trimmedDescription
            
            func scalarPlaceholder(_ base: String) -> String {
                switch base {
                case "String": return "\"sample\""
                case "Int", "Int8", "Int16", "Int32", "Int64": return "0"
                case "UInt", "UInt8", "UInt16", "UInt32", "UInt64": return "0"
                case "Double", "Float", "Float32", "Float64": return "0.0"
                case "Bool": return "false"
                default:
                    return ".init()"
                }
            }
            
            func arrayPlaceholder(_ elementType: String, container: String?) -> String {
                var baseElem = elementType.trimmingCharacters(in: .whitespacesAndNewlines)
                if baseElem.hasSuffix("?") { baseElem.removeLast() }
                let primitives: Set<String> = [
                    "String", "Int", "Int8", "Int16", "Int32", "Int64", "UInt", "UInt8", "UInt16",
                    "UInt32", "UInt64", "Double", "Float", "Float32", "Float64", "Bool",
                ]
                if primitives.contains(baseElem) {
                    let p = scalarPlaceholder(baseElem)
                    return "[\(p), \(p), \(p)]"
                }
                if let container, container == baseElem { return "[]" }
                return "[\(baseElem).mock(), \(baseElem).mock(), \(baseElem).mock()]"
            }
            
            // Extract if array
            let isArray = text.hasPrefix("[") && text.hasSuffix("]")
            var elementType: String? = nil
            if isArray {
                // naive extraction between [ and ]
                elementType = String(text.dropFirst().dropLast()).trimmingCharacters(
                    in: .whitespacesAndNewlines)
            }
            
            let containerName: String? = {
                if let s = decl.as(StructDeclSyntax.self) { return s.name.text }
                if let c = decl.as(ClassDeclSyntax.self) { return c.name.text }
                return nil
            }()
            
            if isOptional {
                if !fillOptionals { return "nil" }
                
                var base = text
                if base.hasSuffix("?") { base.removeLast() }
                if base.hasPrefix("[") && base.hasSuffix("]") {
                    // optional array -> filled with 3 elements
                    let elemT = elementType ?? "Any"
                    return ExprSyntax(
                        stringLiteral: arrayPlaceholder(elemT, container: containerName))
                }
                let scalar = scalarPlaceholder(base)
                if scalar == ".init()" { return "nil" }
                return ExprSyntax(stringLiteral: scalar)
            }
            
            if isArray, let elemT = elementType {
                return ExprSyntax(stringLiteral: arrayPlaceholder(elemT, container: containerName))
            }
            return ExprSyntax(stringLiteral: scalarPlaceholder(text))
        }
        
        var props: [Property] = []
        for varDecl in variableDecls {
            guard let binding = varDecl.bindings.first,
                  let identPattern = binding.pattern.as(IdentifierPatternSyntax.self),
                  let typeAnn = binding.typeAnnotation
            else { continue }
            let type = typeAnn.type
            if let opt = type.as(OptionalTypeSyntax.self) {
                props.append(
                    Property(name: identPattern.identifier, type: opt.wrappedType, optional: true))
            } else if type.trimmedDescription.hasSuffix("?") {
                props.append(Property(name: identPattern.identifier, type: type, optional: true))
            } else {
                props.append(Property(name: identPattern.identifier, type: type, optional: false))
            }
        }
        
        func buildFactory(named name: String) -> DeclSyntax {
            let entries = props.map { prop -> String in
                let expr = defaultExpr(for: prop.type, isOptional: prop.optional)
                return "\(prop.name): \(expr)"
            }.joined(separator: ", ")
            return "public static func \(raw: name)() -> Self {\n    .init(\(raw: entries))\n}"
        }
        
        return [buildFactory(named: "mock"), buildFactory(named: "prefilled")]
    }
}
