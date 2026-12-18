#import "CounterHistoryStore.h"
@import SQLite3;

@implementation CounterHistoryStore

+ (NSURL *)databaseURL {
    NSURL *folder = [NSFileManager.defaultManager URLForDirectory:NSApplicationSupportDirectory
                                                       inDomain:NSUserDomainMask
                                              appropriateForURL:nil create:YES error:nil];
    return [folder URLByAppendingPathComponent:@"CounterHistory.sqlite"];
}

+ (sqlite3 *)openDatabase {
    sqlite3 *db = NULL;
    NSURL *url = self.databaseURL;
    if (!url) { return NULL; }
    // pending_upload 与历史记录同时提交。接入云端时按相同的 (device, record_id) 去重。
    const char *schema =
        "PRAGMA synchronous=FULL;"
        "CREATE TABLE IF NOT EXISTS history ("
        "device TEXT NOT NULL, record_id INTEGER NOT NULL, timestamp INTEGER NOT NULL, "
        "count INTEGER NOT NULL, pending_upload INTEGER NOT NULL DEFAULT 1, "
        "PRIMARY KEY(device, record_id));"
        "CREATE TABLE IF NOT EXISTS conflicts ("
        "device TEXT NOT NULL, record_id INTEGER NOT NULL, timestamp INTEGER NOT NULL, "
        "count INTEGER NOT NULL, PRIMARY KEY(device, record_id, timestamp, count));";
    if (sqlite3_open(url.fileSystemRepresentation, &db) != SQLITE_OK ||
        sqlite3_exec(db, schema, NULL, NULL, NULL) != SQLITE_OK) {
        sqlite3_close(db);
        return NULL;
    }
    return db;
}

+ (CounterHistorySaveResult)saveRecord:(NSDictionary *)record forDeviceID:(NSString *)deviceID {
    sqlite3_int64 recordID = [record[@"recordId"] longLongValue];
    sqlite3_int64 timestamp = [record[@"timestamp"] longLongValue];
    sqlite3_int64 count = [record[@"count"] longLongValue];
    if (!deviceID.length || [record[@"isEnd"] boolValue] || !record[@"timestamp"] ||
        recordID <= 0 || recordID > UINT32_MAX || timestamp < 0 || timestamp > UINT32_MAX ||
        count <= 0 || count > UINT16_MAX) { return CounterHistorySaveFailed; }

    sqlite3 *db = [self openDatabase];
    if (!db) { return CounterHistorySaveFailed; }
    sqlite3_stmt *statement = NULL;
    CounterHistorySaveResult result = CounterHistorySaveFailed;
    const char *query = "SELECT timestamp, count FROM history WHERE device=? AND record_id=?";
    if (sqlite3_exec(db, "BEGIN IMMEDIATE", NULL, NULL, NULL) == SQLITE_OK &&
        sqlite3_prepare_v2(db, query, -1, &statement, NULL) == SQLITE_OK &&
        sqlite3_bind_text(statement, 1, deviceID.UTF8String, -1, SQLITE_TRANSIENT) == SQLITE_OK &&
        sqlite3_bind_int64(statement, 2, recordID) == SQLITE_OK) {
        int step = sqlite3_step(statement);
        if (step == SQLITE_ROW) {
            BOOL same = sqlite3_column_int64(statement, 0) == timestamp && sqlite3_column_int64(statement, 1) == count;
            result = same ? CounterHistoryDuplicate : CounterHistoryConflict;
        } else if (step == SQLITE_DONE) {
            result = CounterHistorySaved;
        }
    }
    sqlite3_finalize(statement);

    // 冲突的记录单独保留，不覆盖原记录，也不进入累计。
    if (result == CounterHistorySaved || result == CounterHistoryConflict) {
        const char *insert = result == CounterHistorySaved
            ? "INSERT INTO history(device, record_id, timestamp, count) VALUES(?, ?, ?, ?)"
            : "INSERT OR IGNORE INTO conflicts(device, record_id, timestamp, count) VALUES(?, ?, ?, ?)";
        if (sqlite3_prepare_v2(db, insert, -1, &statement, NULL) != SQLITE_OK ||
            sqlite3_bind_text(statement, 1, deviceID.UTF8String, -1, SQLITE_TRANSIENT) != SQLITE_OK ||
            sqlite3_bind_int64(statement, 2, recordID) != SQLITE_OK ||
            sqlite3_bind_int64(statement, 3, timestamp) != SQLITE_OK ||
            sqlite3_bind_int64(statement, 4, count) != SQLITE_OK ||
            sqlite3_step(statement) != SQLITE_DONE) {
            result = CounterHistorySaveFailed;
        }
        sqlite3_finalize(statement);
    }
    if (result == CounterHistorySaveFailed || sqlite3_exec(db, "COMMIT", NULL, NULL, NULL) != SQLITE_OK) {
        sqlite3_exec(db, "ROLLBACK", NULL, NULL, NULL);
        result = CounterHistorySaveFailed;
    }
    sqlite3_close(db);
    return result;
}

+ (NSDictionary *)statisticsForDeviceID:(NSString *)deviceID {
    if (!deviceID.length) { return nil; }
    sqlite3 *db = [self openDatabase];
    if (!db) { return nil; }
    NSMutableDictionary *statistics = nil;
    sqlite3_stmt *statement = NULL;
    const char *totals = "SELECT SUM(count), SUM(CASE WHEN timestamp=0 THEN count ELSE 0 END) "
                         "FROM history WHERE device=?";
    if (sqlite3_prepare_v2(db, totals, -1, &statement, NULL) == SQLITE_OK &&
        sqlite3_bind_text(statement, 1, deviceID.UTF8String, -1, SQLITE_TRANSIENT) == SQLITE_OK &&
        sqlite3_step(statement) == SQLITE_ROW) {
        statistics = [@{@"total": @(sqlite3_column_int64(statement, 0)),
                        @"unknown": @(sqlite3_column_int64(statement, 1))} mutableCopy];
    }
    sqlite3_finalize(statement);

    // 设备秒数已含时区，直接按零偏移拆分。每周以周一的日期展示。
    NSDictionary *periods = @{@"days": @"date(timestamp,'unixepoch')",
                              @"weeks": @"date(timestamp,'unixepoch','weekday 0','-6 days')",
                              @"months": @"strftime('%Y-%m',timestamp,'unixepoch')"};
    for (NSString *key in periods) {
        if (!statistics) { break; }
        NSString *sql = [NSString stringWithFormat:
            @"SELECT %@ AS period, SUM(count) FROM history WHERE device=? AND timestamp>0 "
             "GROUP BY period ORDER BY period DESC LIMIT 7", periods[key]];
        int rc = sqlite3_prepare_v2(db, sql.UTF8String, -1, &statement, NULL);
        if (rc == SQLITE_OK) { rc = sqlite3_bind_text(statement, 1, deviceID.UTF8String, -1, SQLITE_TRANSIENT); }
        NSMutableArray *rows = [NSMutableArray array];
        if (rc == SQLITE_OK) {
            while ((rc = sqlite3_step(statement)) == SQLITE_ROW) {
                NSString *period = [NSString stringWithUTF8String:(const char *)sqlite3_column_text(statement, 0)];
                [rows addObject:@{@"period":period, @"count":@(sqlite3_column_int64(statement, 1))}];
            }
        }
        sqlite3_finalize(statement);
        if (rc != SQLITE_DONE) { statistics = nil; break; }
        statistics[key] = rows;
    }
    sqlite3_close(db);
    return statistics;
}

@end
