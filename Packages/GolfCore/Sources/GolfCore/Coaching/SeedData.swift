import Foundation

public enum SeedDataError: Error, Equatable {
    case missingResource(String)
    case decodingFailed(String)
}

public enum SeedData {
    public static func loadBenchmarks() throws -> BenchmarkTable {
        try decode(BenchmarkTable.self, resource: "benchmarks")
    }

    public static func loadDrills() throws -> DrillLibrary {
        try decode(DrillLibrary.self, resource: "drills")
    }

    public static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw SeedDataError.decodingFailed(String(describing: error))
        }
    }

    private static func decode<T: Decodable>(_ type: T.Type, resource: String) throws -> T {
        guard let url = Bundle.module.url(forResource: resource, withExtension: "json") else {
            throw SeedDataError.missingResource(resource)
        }
        let data = try Data(contentsOf: url)
        return try decode(T.self, from: data)
    }
}
