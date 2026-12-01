@testable import ReerCodable
import Testing
import Foundation

@Codable
struct EscapedKeywordModel: Equatable {
    var `class`: Int?
    var `type`: Int?
    var `default`: Int?
    var `protocol`: Int?
    var name: Int?
    var `plain`: Int?
}

@Codable
struct EscapedKeywordRequired {
    var `class`: Int
}

@Codable
struct EscapedKeywordWithCodingKey {
    @CodingKey("class")
    var `class`: Int?
}

@Codable
@SnakeCase
struct EscapedKeywordSnakeCase {
    var `class`: Int?
}

@Codable
enum EscapedKeywordStringEnum: String {
    case `default`
    case normal
}

@Codable
enum EscapedKeywordEnum: Equatable {
    case `default`
    case normal
}

@Codable
enum EscapedKeywordAssociatedEnum: Equatable {
    case `class`(`default`: Int)
}

@Codable
@SnakeCase
enum EscapedKeywordSnakeCaseEnum: Equatable {
    case `class`
}

@Codable
enum EscapedKeywordCodingCaseEnum: Equatable {
    @CodingCase(match: .string("k"), values: [.label("class", keys: "cls")])
    case `kind`(`class`: Int)
}

extension TestReerCodable {
    @Test
    func escapedIdentifierDefaultKeys() throws {
        let json = """
        {"class":1,"type":2,"default":3,"protocol":5,"name":6,"plain":7}
        """.data(using: .utf8)!

        let model = try JSONDecoder().decode(EscapedKeywordModel.self, from: json)
        #expect(model.`class` == 1)
        #expect(model.`type` == 2)
        #expect(model.`default` == 3)
        #expect(model.`protocol` == 5)
        #expect(model.name == 6)
        #expect(model.`plain` == 7)

        let dict = try JSONEncoder().encode(model).stringAnyDictionary
        #expect(dict.int("class") == 1)
        #expect(dict.int("type") == 2)
        #expect(dict.int("default") == 3)
        #expect(dict.int("protocol") == 5)
        #expect(dict.int("name") == 6)
        #expect(dict.int("plain") == 7)
        #expect(dict?.keys.contains("`class`") != true)
    }

    @Test
    func escapedIdentifierRequiredAndCodingKey() throws {
        let required = try JSONDecoder().decode(
            EscapedKeywordRequired.self,
            from: #"{"class":1}"#.data(using: .utf8)!
        )
        #expect(required.`class` == 1)
        #expect(try JSONEncoder().encode(required).stringAnyDictionary.int("class") == 1)

        let tagged = try JSONDecoder().decode(
            EscapedKeywordWithCodingKey.self,
            from: #"{"class":1}"#.data(using: .utf8)!
        )
        #expect(tagged.`class` == 1)
        #expect(try JSONEncoder().encode(tagged).stringAnyDictionary.int("class") == 1)
    }

    @Test
    func escapedIdentifierWithCaseStyle() throws {
        let model = try JSONDecoder().decode(
            EscapedKeywordSnakeCase.self,
            from: #"{"class":1}"#.data(using: .utf8)!
        )
        #expect(model.`class` == 1)
        #expect(try JSONEncoder().encode(model).stringAnyDictionary.int("class") == 1)
    }

    @Test
    func escapedIdentifierEnumKeys() throws {
        #expect(String(data: try JSONEncoder().encode([EscapedKeywordStringEnum.default]), encoding: .utf8) == #"["default"]"#)
        #expect(try JSONDecoder().decode([EscapedKeywordStringEnum].self, from: #"["default"]"#.data(using: .utf8)!) == [.default])

        #expect(String(data: try JSONEncoder().encode([EscapedKeywordEnum.default]), encoding: .utf8) == #"["default"]"#)
        #expect(try JSONDecoder().decode([EscapedKeywordEnum].self, from: #"["default"]"#.data(using: .utf8)!) == [.default])

        #expect(String(data: try JSONEncoder().encode([EscapedKeywordSnakeCaseEnum.class]), encoding: .utf8) == #"["class"]"#)
        #expect(try JSONDecoder().decode([EscapedKeywordSnakeCaseEnum].self, from: #"["class"]"#.data(using: .utf8)!) == [.class])

        let associated = EscapedKeywordAssociatedEnum.class(default: 1)
        let dict = try JSONEncoder().encode(associated).stringAnyDictionary
        #expect((dict?["class"] as? [String: Any])?["default"] as? Int == 1)
        #expect(try JSONDecoder().decode(EscapedKeywordAssociatedEnum.self, from: #"{"class":{"default":1}}"#.data(using: .utf8)!) == associated)
    }

    @Test
    func escapedIdentifierCodingCaseLabel() throws {
        let value = try JSONDecoder().decode(
            EscapedKeywordCodingCaseEnum.self,
            from: #"{"k":{"cls":1}}"#.data(using: .utf8)!
        )
        #expect(value == .kind(class: 1))
    }
}
