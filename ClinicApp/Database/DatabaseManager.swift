import Foundation
import SQLite3

final class DatabaseManager {
    static let shared = DatabaseManager()
    private let dbName = "clinic.sqlite"
    private var db: OpaquePointer?

    private init() {
        openDatabase()
        createTables()
        insertDefaultDataIfNeeded()
    }

    private func openDatabase() {
        do {
            let fileURL = try FileManager.default
                .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
                .appendingPathComponent(dbName)

            if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
                print("Ошибка при открытии базы")
            } else {
                print("БД подключена: \(fileURL.path)")
            }
        } catch {
            print("Ошибка при поиске папки Documents: \(error)")
        }
    }

    private func createTables() {
        let createUsers = """
        CREATE TABLE IF NOT EXISTS Users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            login TEXT UNIQUE,
            password TEXT,
            role TEXT,
            phone TEXT,
            oms TEXT
        );
        """

        let createDoctors = """
        CREATE TABLE IF NOT EXISTS Doctors (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            spec TEXT,
            experience INTEGER,
            imageName TEXT
        );
        """

        let createAppointments = """
        CREATE TABLE IF NOT EXISTS Appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            doctorId INTEGER,
            timeSlot TEXT,
            FOREIGN KEY(userId) REFERENCES Users(id),
            FOREIGN KEY(doctorId) REFERENCES Doctors(id)
        );
        """

        executeNonSelect(createUsers)
        executeNonSelect(createDoctors)
        executeNonSelect(createAppointments)
    }

    private func insertDefaultDataIfNeeded() {
        if getUser(login: "doctor") == nil {
            _ = insertUser(login: "doctor", password: "1234", role: "doctor", phone: nil, oms: nil)
        }

        if fetchDoctors().isEmpty {
            let defaultDoctors: [(String, String, Int, String)] = [
                ("Иванов Иван", "Терапевт", 5, "doc1"),
                ("Петров Петр", "Хирург", 8, "doc2"),
                ("Сидорова Анна", "Кардиолог", 10, "doc3"),
                ("Кузнецов Олег", "Офтальмолог", 7, "doc4")
            ]

            for d in defaultDoctors {
                let q = "INSERT INTO Doctors (name, spec, experience, imageName) VALUES ('\(d.0)', '\(d.1)', \(d.2), '\(d.3)');"
                executeNonSelect(q)
            }
        }
    }

    private func executeNonSelect(_ sql: String) {
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            if sqlite3_step(stmt) != SQLITE_DONE {
                let err = String(cString: sqlite3_errmsg(db))
                print("SQL execution error: \(err) — for: \(sql)")
            }
        } else {
            let err = String(cString: sqlite3_errmsg(db))
            print("SQL prepare error: \(err) — for: \(sql)")
        }
        sqlite3_finalize(stmt)
    }

    func getUser(login: String) -> User? {
        let sql = "SELECT id, login, password, role, phone, oms FROM Users WHERE login = ?"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (login as NSString).utf8String, -1, nil)
            if sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let login = String(cString: sqlite3_column_text(stmt, 1))
                let password = String(cString: sqlite3_column_text(stmt, 2))
                let role = String(cString: sqlite3_column_text(stmt, 3))
                let phone = sqlite3_column_text(stmt, 4).flatMap { String(cString: $0) }
                let oms = sqlite3_column_text(stmt, 5).flatMap { String(cString: $0) }
                sqlite3_finalize(stmt)
                return User(id: id, login: login, password: password, role: role, phone: phone, oms: oms)
            }
        }
        sqlite3_finalize(stmt)
        return nil
    }

    func getUserById(_ id: Int) -> User? {
        let sql = "SELECT id, login, password, role, phone, oms FROM Users WHERE id = ?"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(id))
            if sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let login = String(cString: sqlite3_column_text(stmt, 1))
                let password = String(cString: sqlite3_column_text(stmt, 2))
                let role = String(cString: sqlite3_column_text(stmt, 3))
                let phone = sqlite3_column_text(stmt, 4).flatMap { String(cString: $0) }
                let oms = sqlite3_column_text(stmt, 5).flatMap { String(cString: $0) }
                sqlite3_finalize(stmt)
                return User(id: id, login: login, password: password, role: role, phone: phone, oms: oms)
            }
        }
        sqlite3_finalize(stmt)
        return nil
    }

    @discardableResult
    func insertUser(login: String, password: String, role: String = "client", phone: String? = nil, oms: String? = nil) -> (Bool, Int?) {
        let sql = "INSERT INTO Users (login, password, role, phone, oms) VALUES (?, ?, ?, ?, ?);"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (login as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (password as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 3, (role as NSString).utf8String, -1, nil)
            if let phone = phone {
                sqlite3_bind_text(stmt, 4, (phone as NSString).utf8String, -1, nil)
            } else {
                sqlite3_bind_null(stmt, 4)
            }
            if let oms = oms {
                sqlite3_bind_text(stmt, 5, (oms as NSString).utf8String, -1, nil)
            } else {
                sqlite3_bind_null(stmt, 5)
            }

            if sqlite3_step(stmt) == SQLITE_DONE {
                let newId = Int(sqlite3_last_insert_rowid(db))
                sqlite3_finalize(stmt)
                return (true, newId)
            } else {
                let err = String(cString: sqlite3_errmsg(db))
                print("insertUser error: \(err)")
            }
        } else {
            let err = String(cString: sqlite3_errmsg(db))
            print("insertUser prepare error: \(err)")
        }
        sqlite3_finalize(stmt)
        return (false, nil)
    }

    func loginUserModel(login: String, password: String) -> (Bool, User?) {
        let sql = "SELECT id, login, password, role, phone, oms FROM Users WHERE login = ? AND password = ?"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (login as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (password as NSString).utf8String, -1, nil)
            if sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let login = String(cString: sqlite3_column_text(stmt, 1))
                let password = String(cString: sqlite3_column_text(stmt, 2))
                let role = String(cString: sqlite3_column_text(stmt, 3))
                let phone = sqlite3_column_text(stmt, 4).flatMap { String(cString: $0) }
                let oms = sqlite3_column_text(stmt, 5).flatMap { String(cString: $0) }
                sqlite3_finalize(stmt)
                return (true, User(id: id, login: login, password: password, role: role, phone: phone, oms: oms))
            }
        }
        sqlite3_finalize(stmt)
        return (false, nil)
    }

    func fetchDoctors() -> [Doctor] {
        var out: [Doctor] = []
        let sql = "SELECT id, name, spec, experience, imageName FROM Doctors ORDER BY id"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let name = String(cString: sqlite3_column_text(stmt, 1))
                let spec = String(cString: sqlite3_column_text(stmt, 2))
                let exp = Int(sqlite3_column_int(stmt, 3))
                let img = String(cString: sqlite3_column_text(stmt, 4))
                out.append(Doctor(id: id, name: name, spec: spec, experience: exp, imageName: img))
            }
        }
        sqlite3_finalize(stmt)
        return out
    }

    func fetchAppointments() -> [Appointment] {
        var out: [Appointment] = []
        let sql = "SELECT id, userId, doctorId, timeSlot FROM Appointments ORDER BY id"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let userId = Int(sqlite3_column_int(stmt, 1))
                let doctorId = Int(sqlite3_column_int(stmt, 2))
                let time = String(cString: sqlite3_column_text(stmt, 3))
                out.append(Appointment(id: id, userId: userId, doctorId: doctorId, timeSlot: time))
            }
        }
        sqlite3_finalize(stmt)
        return out
    }

    func isTimeSlotAvailable(doctorId: Int, timeSlot: String) -> Bool {
        let sql = "SELECT COUNT(*) FROM Appointments WHERE doctorId = ? AND timeSlot = ?"
        var stmt: OpaquePointer?
        var count = 0
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(doctorId))
            sqlite3_bind_text(stmt, 2, (timeSlot as NSString).utf8String, -1, nil)
            if sqlite3_step(stmt) == SQLITE_ROW {
                count = Int(sqlite3_column_int(stmt, 0))
            }
        }
        sqlite3_finalize(stmt)
        return count == 0
    }

    func userHasAppointment(userId: Int) -> Bool {
        let sql = "SELECT COUNT(*) FROM Appointments WHERE userId = ?"
        var stmt: OpaquePointer?
        var count = 0
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            if sqlite3_step(stmt) == SQLITE_ROW {
                count = Int(sqlite3_column_int(stmt, 0))
            }
        }
        sqlite3_finalize(stmt)
        return count > 0
    }

    @discardableResult
    func addAppointment(userId: Int, doctorId: Int, timeSlot: String) -> Bool {
        guard isTimeSlotAvailable(doctorId: doctorId, timeSlot: timeSlot), !userHasAppointment(userId: userId) else {
            return false
        }

        let sql = "INSERT INTO Appointments (userId, doctorId, timeSlot) VALUES (?, ?, ?)"
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            sqlite3_bind_int(stmt, 2, Int32(doctorId))
            sqlite3_bind_text(stmt, 3, (timeSlot as NSString).utf8String, -1, nil)
            if sqlite3_step(stmt) == SQLITE_DONE {
                sqlite3_finalize(stmt)
                return true
            }
        }
        sqlite3_finalize(stmt)
        return false
    }

    func getAppointmentsCountPerDoctor() -> [(doctorId: Int, doctorName: String, count: Int)] {
        var res: [(Int, String, Int)] = []
        let sql = """
        SELECT d.id, d.name, COUNT(a.id) as cnt
        FROM Doctors d
        LEFT JOIN Appointments a ON d.id = a.doctorId
        GROUP BY d.id, d.name
        ORDER BY cnt DESC;
        """
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let name = String(cString: sqlite3_column_text(stmt, 1))
                let cnt = Int(sqlite3_column_int(stmt, 2))
                res.append((id, name, cnt))
            }
        }
        sqlite3_finalize(stmt)
        return res
    }

    func getMostPopularTimeSlots(limit: Int = 5) -> [(timeSlot: String, count: Int)] {
        var res: [(String, Int)] = []
        let sql = """
        SELECT timeSlot, COUNT(*) as cnt
        FROM Appointments
        GROUP BY timeSlot
        ORDER BY cnt DESC
        LIMIT \(limit);
        """
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                let time = String(cString: sqlite3_column_text(stmt, 0))
                let cnt = Int(sqlite3_column_int(stmt, 1))
                res.append((time, cnt))
            }
        }
        sqlite3_finalize(stmt)
        return res
    }

    func getTotalClientsCount() -> Int {
        let sql = "SELECT COUNT(DISTINCT userId) FROM Appointments"
        var stmt: OpaquePointer?
        var count = 0
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            if sqlite3_step(stmt) == SQLITE_ROW {
                count = Int(sqlite3_column_int(stmt, 0))
            }
        }
        sqlite3_finalize(stmt)
        return count
    }

    deinit {
        if db != nil {
            sqlite3_close(db)
        }
    }
}
