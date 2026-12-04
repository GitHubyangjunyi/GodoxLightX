//
//  TestManager.swift
//  GodoxLightX
//
//  Created by 杨俊艺 on 2026/12/4.
//

import Foundation
import GRDB

// MARK: - 嵌套对象
struct ElectricControl: Codable {
	var radioId: String
	var productName: String
}

// MARK: - 数据库模型
struct Fixture: Codable, FetchableRecord, PersistableRecord {
	
	static let databaseTableName = "Fixture"
	
	var id: String
	/// 数据库里存 JSON 文本，读取时自动反序列化成 [ElectricControl]
	var electricControl: [ElectricControl]?
}

// MARK: - 数据库
enum TestDatabase {
	/// 数据库文件路径
	static let path: String = {
		let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
		return documents.appendingPathComponent("Test.db").path
	}()
	
	/// 全局数据库队列
	static let dbQueue: DatabaseQueue = {
		do {
			let queue = try DatabaseQueue(path: path)
			try queue.write { db in
				try db.create(table: Fixture.databaseTableName, ifNotExists: true) { t in
					t.column("id", .text).primaryKey()
					// 数组字段用 .text 存储，GRDB 会自动 JSON 编解码
					t.column("electricControl", .text)
				}
			}
			return queue
		} catch {
			fatalError("数据库初始化失败: \(error)")
		}
	}()
}

func run() throws {
	let fixture = Fixture(
		id: "00AA",
		electricControl: [
			ElectricControl(radioId: "EC7D", productName: "AD11"),
			ElectricControl(radioId: "EC7E", productName: "AD12")
		]
	)
	
	try TestDatabase.dbQueue.write { db in
		try fixture.save(db)   // 内部把 electricControl 编码成 JSON 文本写入
	}
	
	guard let fixture = try queryFixture() else {
		print("未查到数据")
		return
	}
	
	// 这里 electricControl 已经是 [ElectricControl]
	let controls = fixture.electricControl ?? []
	print("附件数量: \(controls.count)")
	for control in controls {
		print("附件: \(control.productName) / \(control.radioId)")
	}
	// 附件数量: 2
	// 附件: AD11 / EC7D
	// 附件: AD12 / EC7E
}

// MARK: - 查询对象（查询后类型已转换好）
func queryFixture() throws -> Fixture? {
	try TestDatabase.dbQueue.read { db in
		try Fixture
			.filter(Column("id") == "00AA")
			.fetchOne(db)
	}
}
