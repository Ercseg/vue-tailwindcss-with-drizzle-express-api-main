const {
  mysqlTable,
  int,
  varchar,
  datetime,
  mysqlEnum,
  timestamp,
  unique,
  index,
} = require("drizzle-orm/mysql-core");

// Felhasználók (látogatók és adminisztrátorok) + jogosultság
const users = mysqlTable("users", {
  id: int("id").primaryKey().autoincrement(),
  name: varchar("name", { length: 120 }).notNull(),
  email: varchar("email", { length: 255 }).notNull().unique(),
  passwordHash: varchar("password_hash", { length: 255 }).notNull(),
  role: mysqlEnum("role", ["visitor", "admin"]).notNull().default("visitor"),
  createdAt: timestamp("created_at").notNull().defaultNow(),
});

// Meghirdetett nyílt órák (a terem+idő index gyorsítja az ütközésvizsgálatot)
const lessons = mysqlTable(
  "lessons",
  {
    id: int("id").primaryKey().autoincrement(),
    teacherName: varchar("teacher_name", { length: 120 }).notNull(),
    subject: varchar("subject", { length: 120 }).notNull(),
    room: varchar("room", { length: 60 }).notNull(),
    startTime: datetime("start_time", { mode: "date" }).notNull(),
    endTime: datetime("end_time", { mode: "date" }).notNull(),
    capacity: int("capacity").notNull(),
    createdAt: timestamp("created_at").notNull().defaultNow(),
  },
  (t) => [index("room_time_idx").on(t.room, t.startTime, t.endTime)]
);

// Jelentkezések (felhasználó <-> óra); óra/felhasználó törlésekor törlődnek
const bookings = mysqlTable(
  "bookings",
  {
    id: int("id").primaryKey().autoincrement(),
    userId: int("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    lessonId: int("lesson_id")
      .notNull()
      .references(() => lessons.id, { onDelete: "cascade" }),
    createdAt: timestamp("created_at").notNull().defaultNow(),
  },
  (t) => [unique("user_lesson_unique").on(t.userId, t.lessonId)]
);

module.exports = { users, lessons, bookings };
