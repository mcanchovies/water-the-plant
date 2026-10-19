const std = @import("std");
const print = std.debug.print;

// passing this around in params is a pain, this is just better here, right?
const N_MAX_CHARS: u8 = 32;

// first written struct, eeeeek!
// note, vars end in ";" not ,
// putting const makes this a "container level var"
// not a field i can use with self
// also for format, remember to use try

const Plant = struct {
    n_health: u8,
    o_desire: enum {
        pet, // physical touch
        story, // acts of service? you're teaching it?
        // whatever lol talking to a plant is funny
        answer, // quality time
        show_art, // praise
        water, // gift
        lol_error_haha, // professional error handling
    },

    // duckai generated
    // this std lib function returns an optional
    // either i handle a nonexhaustive enum or every
    // possible value of day or just
    // catch errors at the source which is this func
    // this prolly could've been a switch like the other one
    pub fn setDesire(self: *@This(), day: u8) void {
        if (std.enums.fromInt(@TypeOf(self.o_desire), day)) |desire| {
            self.o_desire = desire;
            print("new desire is: {any}\n", .{self.o_desire});
        } else {
            // it forgot to add a fallback value
            // you can't print enums with no value
            self.o_desire = .lol_error_haha;
            print("invalid desire value set bc day is: {d}\n", .{day});
        }
    }

    pub fn debugHelp(self: *@This(), io: std.Io, day: u8, s_empty_buff: []u8) void {
        print("will you help (\"help\") or not?\n", .{});

        const s_user_txt = user_input(io, s_empty_buff) orelse return;
        if (std.mem.eql(u8, s_user_txt, "help")) {
            print("plant helped, health: {d}\n", .{self.n_health});
        } else {
            self.hurtPlant(day);
        }
    }

    pub fn hurtPlant(self: *@This(), day: u8) void {
        const hurtAmount: u8 = switch (day) {
            0 => 1,
            1, 2, 3 => 3,
            else => 5,
        };
        // straight up learning about unsigned ints today
        // the error pointed out self.n_health = 0 though
        // not the "checked unsigned arithmetic" in
        // this condition
        // u8s are the ones that can't be negative, not i8
        // if (self.n_health - hurtAmount <= 0) {
        if (self.n_health <= hurtAmount) {
            self.n_health = 0;
        } else {
            self.n_health -= hurtAmount;
        }
        print("plont hort, health: {d}\n", .{self.n_health});
    }

    pub fn healPlant(self: *@This()) void {
        self.n_health += 1;
    }

    pub fn format(
        self: @This(),
        // the writer param is automatically passed in by zig
        // when i print() plant
        writer: *std.Io.Writer,
    ) std.Io.Writer.Error!void {
        try writer.print("plant's health: {d}\n", .{self.n_health});
        try writer.print("plant's desire: {any}\n", .{self.o_desire});
    }
};

// mostly cpy and paste from the parrot
pub fn user_input(io: std.Io, s_txt: []u8) ?[]const u8 { // returns arr of chars
    const stdin = std.Io.File.stdin();

    var a_buff: [1024]u8 = undefined;
    var o_reader = stdin.reader(io, &a_buff);
    const s_line = o_reader.interface.takeDelimiterExclusive('\n') catch {
        print("\n\ninput error, toodles.\n\n", .{});
        return null;
    };

    // lol so i had problems with the length of the string again
    // but that's bc i copy pasted the powershell version
    // into here, which is using linux
    // which doesn't have that problem
    var n_len: usize = 0;
    if (s_line.len > N_MAX_CHARS) {
        n_len = N_MAX_CHARS;
    } else {
        n_len = s_line.len;
    }

    std.mem.copyForwards(u8, s_txt, s_line[0..n_len]);

    return s_txt[0..n_len];
}

pub fn main(init: std.process.Init) !void {
    // putting this in main rather than the input
    // function means i can keep all the initializing here
    const io = init.io;
    const alloc = std.heap.page_allocator;
    const s_txt_space = try alloc.alloc(u8, 1028);
    defer alloc.free(s_txt_space);

    print("title: bleh\n", .{});

    var n_day: u8 = 0;
    var myplant = Plant{
        .n_health = 6,
        // value is set at the start of each day
        // if not then we panic i think
        .o_desire = undefined,
    };

    while (true) {
        myplant.setDesire(n_day);
        print("\nday {d} today,\ndo you want to help the plant grow (\"A\") or seek guidance (\"B\")?\n", .{n_day});
        print("A/B ?\n", .{});

        const s_user_txt = user_input(io, s_txt_space) orelse return;
        if (std.mem.eql(u8, s_user_txt, "bye")) {
            break;
        }

        if (std.mem.eql(u8, s_user_txt, "A")) {
            print("CURRENT STATE BEFORE HELP: \n{f}\n", .{myplant});
            myplant.debugHelp(io, n_day, s_txt_space);
        } else if (std.mem.eql(u8, s_user_txt, "B")) {
            print("CURRENT STATE BEFORE BOOK: \n{f}\n", .{myplant});
            print("{s}\n", .{s_user_txt});
            print("you read a bit, but you didn't help the plant\n", .{});
            myplant.hurtPlant(n_day);
        } else {
            print("oof that's not an option, anyway its the next day now and you didn't help the plant\n", .{});
            myplant.hurtPlant(n_day);
        }
        if (myplant.n_health == 0) break;

        n_day += 1;
        if (n_day > 5) break;
        // try to add a difficulty where healPlant is not called
        // after the end of every day
        myplant.healPlant();
        print("DAYEND, plant healed unless you commented it out\n", .{});
    }

    if (myplant.n_health == 0) {
        print("GAME END: it died\n", .{});
    } else {
        print("GAME END: alive\n", .{});
    }
    print("last day: {d}\n", .{n_day}); // if 6 then thats the last day bc we set the day before checking end game condition
}
