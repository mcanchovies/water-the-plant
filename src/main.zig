const std = @import("std");
const print = std.debug.print;

// passing this around in params is a pain, this is just better here, right?
const N_MAX_CHARS: u8 = 32;
var b_debugMode: bool = false;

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
    var b_will_use_umbrella: bool = true;

    // duckai generated
    // this std lib function returns an optional
    // either i handle a nonexhaustive enum or every
    // possible value of day or just
    // catch errors at the source which is this func
    // this prolly could've been a switch like the other one
    pub fn setDesire(self: *@This(), day: u8) void {
        if (std.enums.fromInt(@TypeOf(self.o_desire), day)) |desire| {
            self.o_desire = desire;
            if (b_debugMode) print("new desire is: {any}\n", .{self.o_desire});
        } else {
            // it forgot to add a fallback value
            // you can't print enums with no value
            self.o_desire = .lol_error_haha;
            print("invalid desire value set bc day is: {d}\n", .{day});
        }
    }

    pub fn debugHelp(self: *@This(), io: std.Io, day: u8, s_empty_buff: []u8) void {
        print("will you help (\"help\") or not?\n", .{});

        const s_user_txt = try user_input(io, s_empty_buff);
        if (std.mem.eql(u8, s_user_txt, "help")) {
            print("plant helped, health: {d}\n", .{self.n_health});
        } else {
            self.hurtPlant(day);
        }
    }

    pub fn help(self: *@This(), io: std.Io, day: u8, s_empty_buff: []u8) !void {
        if (b_debugMode) print("Will be using the umbrella = {any}\n", .{b_will_use_umbrella});

        switch (day) {
            0 => print("Two small leaves poke out from the dirt. As you lean in closer, the sprout starts jittering violently. The closer you get, the more it moves.\n", .{}),
            1 => print("Under the leaves, a green shoot has risen from the soil, about an inch tall. It notices you and starts bending ever so slightly, first to the right, straightening upright, and then bending once more to the left. It continues repeating this movement, steadily and smoothly. Right, left, right, left, right, left.\n", .{}),
            2 => {
                print("Since yesterday, it has tripled in size. There is a small bud on the top today, no larger than a pinhead. It turns to you and begins to point before shaking. Shaking becomes a vibrating, and then the vibrating almost disappears. What's left is a soft blur around the stalk, like how a guitar string looks after being plucked. A low-pitched sound is coming from its general direction.\n", .{});
                try io.sleep(.fromMilliseconds(75), .awake);
                print("You bend down to hear the sound better, but it starts getting quieter before it stops. You cup your ear, but still, nothing happens.\n", .{});
                try io.sleep(.fromMilliseconds(75), .awake);
                print("Strangely, it is still pointing at you. Then it starts making sound again. In a soft voice, you hear the words:\n", .{});
                try io.sleep(.fromMilliseconds(75), .awake);
                print("\"Is water good for me?\"\n", .{});
            },
            3 => {
                print("It's about 6 or so inches tall now. More leaves have appeared, and the bud has swollen up to the size of an olive. Nothing happens when you walk closer. A white card sits on the ground, resting on the stem of the plant. You look closer and see a stick figure.\n", .{});
                try io.sleep(.fromMilliseconds(75), .awake);
                print("\nMy Fanart:\n", .{});
                print("o|<\n\n", .{});
            },
            4 => print("It's a whole foot tall now. The grape-sized bud doesn't even look at you, simply pointing towards the sun like a normal plant.\n", .{}),
            else => print("else detected, day error from help()", .{}),
        }
        try io.sleep(.fromMilliseconds(75), .awake);

        print("What will you do? > ", .{});
        const action = user_input(io, s_empty_buff) catch |err| {
            print("that isn't a valid input RAHH, from HELP()\n", .{});
            return err;
        };
        print("\n", .{});
        try io.sleep(.fromMilliseconds(75), .awake);

        if (self.o_desire != .water and
            !std.mem.eql(u8, action, "\n")) print("You {s}-ed\n", .{action});
        if (self.o_desire != .water and
            std.mem.eql(u8, action, "\n")) print("I think you pressed enter on accident. I don't care. That's still a wrong answer.\n", .{});
        try io.sleep(.fromMilliseconds(300), .awake);

        if (std.mem.eql(u8, action, "pet") and
            self.o_desire == .pet)
        {
            print("The jittering stops.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
        } else if (std.mem.eql(u8, action, "story") and
            self.o_desire == .story)
        {
            print("The waving stops.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
        } else if (std.mem.eql(u8, action, "answer") and
            self.o_desire == .answer)
        {
            b_will_use_umbrella = false;
            print("\"Usually it's fine. I only want to give you good water. It's refreshing.\"\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("\"Oh, I had an umbrella ready.\" *pulls out umbrella from literally nowhere* \"You know, in case you poured water on me to kill me.\"\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("\"Yeah, you don't need that. Water's pretty chill, actually. Do you want some?\"\n", .{});
            print("The questions stop.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
        } else if (std.mem.eql(u8, action, "good job") or
            std.mem.eql(u8, action, "goodjob") or
            std.mem.eql(u8, action, "GOODJOB") or
            std.mem.eql(u8, action, "GOOD JOB") and
                self.o_desire == .show_art)
        {
            print("You decide to pin the card to the fridge alongside the bills and hear an ecstatic rustling of leaves behind you. The sound stops almost immediately. You suppose the plant is satisfied.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            self.n_health += 1;
            // it already increments every day so this lets you know
            // that praising the plant makes it feel happy or whatever
        } else if (std.mem.eql(u8, action, "water") and
            self.o_desire == .water and
            !b_will_use_umbrella)
        {
            print("Water falls on the plant and its leaves until it finally reaches the ground around it.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("The bud opens.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("You watered the plant.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
        } else if (std.mem.eql(u8, action, "water") and
            self.o_desire == .water and
            b_will_use_umbrella)
        {
            print("The plant starts making a high-pitched screeching sound. Startled, you pull away and find an umbrella being clutched tightly between some of the plant's leaves. None of the water got to the plant. You try a few different angles (maybe the top is the wrong place to do it), but the umbrella is used to shield it from the stream of water. Ten different tries later, an idea comes to you.\n\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("After scooping up a bit of water in your right hand and then your left hand, you toss the water at the plant from opposite sides. Despite this, the plant keeps trying to block the water by spinning around like a fan. Once, twice, thrice... The umbrella is going so fast it actually succeeds in avoiding all the water; however, the twisting has strained the stem.\n\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("The stalk tips and everything except for two small leaves at the base. Almost everything else above ground tips over the way a tall tree would. It lies there, motionless.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            self.hurtPlant(day);
        } else if (std.mem.eql(u8, action, "pet") or
            std.mem.eql(u8, action, "story") or
            std.mem.eql(u8, action, "good job") or
            std.mem.eql(u8, action, "GOOD JOB") or
            std.mem.eql(u8, action, "water") or
            std.mem.eql(u8, action, "answer"))
        {
            print("That didn't work. Not today at least.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            self.hurtPlant(day);
        } else {
            print("That isn't something you can do.\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            self.hurtPlant(day);
        }
        print("\n", .{});
    }
    // help
    // help(self: *@This(), io, day, buffer) {
    // check day and print related dialogue
    // txt = bufferinput()
    // if txt is this
    // do that
    // else if txt is this other
    // do that other
    // else hurt plant
    // }

    pub fn hurtPlant(self: *@This(), day: u8) void {
        const hurtAmount: u8 = switch (day) {
            0 => 1,
            1, 2 => 4,
            else => 12,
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
        if (b_debugMode) print("plont hort, health: {d}\n", .{self.n_health});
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
pub fn user_input(io: std.Io, s_txt: []u8) ![]const u8 { // returns arr of chars
    const stdin = std.Io.File.stdin();

    var a_buff: [1024]u8 = undefined;
    var o_reader = stdin.reader(io, &a_buff);
    const s_line = o_reader.interface.takeDelimiterExclusive('\n') catch |err| {
        print("\n\ninput error, toodles.\n\n", .{});
        return err;
    };

    // lol so i had problems with the length of the string again
    // but that's bc i copy pasted the powershell version
    // into here, which is using linux
    // which doesn't have that problem7
    //var n_len: usize = 0;
    //if (s_line.len > N_MAX_CHARS) {
    //    n_len = N_MAX_CHARS;
    //} else {
    //    n_len = s_line.len;
    //}
    //std.mem.copyForwards(u8, s_txt, s_line[0..n_len]);
    //return s_txt[0..n_len];

    // by GEMINI this was a quick fix to get this working for a
    // family member so he could demo it on his computer

    // strips trailing \r on Windows PowerShell while still working on Linux \n
    const s_clean = std.mem.trimEnd(u8, s_line, "\r");
    const n_len = if (s_clean.len > N_MAX_CHARS) N_MAX_CHARS else s_clean.len;

    std.mem.copyForwards(u8, s_txt, s_clean[0..n_len]);
    return s_txt[0..n_len];
}

pub fn read(io: std.Io, day: u8) !void {
    if (b_debugMode) print("do i know what day it is today? {any}\n", .{day});
    // i tried putting []u8 as the type but then the compiler said
    // it received "*const [156:0]u8" rather than []u8 so i
    // put *const [_]u8 (const pointer to an editable array i think)
    // but apparently zig can't infer lengths of arrays from
    // switch expressions. duck.ai said it would coerce
    // *const []u8 to []const u8, a readonly array, but no that didn't work either
    // instead im just gonna put approximately a bazillion
    // spaces so the message length is always the same
    // and i dont have that inferring problem
    //
    print("You read a book about gardening. The pages are ripped, but you find a section saying:\n\n", .{});
    try io.sleep(.fromMilliseconds(75), .awake);
    const hint: *const [323]u8 = switch (day) {
        // by day 5, the player will know what to do
        0 => "The flora of the earth require sunliGht, carbon dioxide, and \"water\" to photosynthesize. When cooped up indoors, humans are the way they get that last one.\n\nRecent scientific research has gathered that certain plants dOn't necessarily need daily watering, but daily love.                                                    ",
        // let's tell the player what they SHOULD have done on day 0
        1 => "Calm down a scared or ecstatic plant with a simple \"pet\" on the tOp or on any of the outer leaves. \nDo not be alarmeD if your little green friend shakes a bit. It's probably overJoyed at the sight of you!                                                                                                                       ",
        // let's skip day 1 and do day 2
        2 => "Plants are neither malicious nor deceptive, but curious. A vine searches for a branch to latch onto, a potato might reach out until it finds sOil, and some special plants simply ask questions aBout the world around them. Take care to sincerely \"answer\" your plant with gentle yet precise words and a smile on your face.    ",
        // now we do day 1
        3 => "Help your plant learn about the outside world by telling a \"story\". Freshwater lakes, rainstorms, and snow melting are especially informative. You can tell your plant wants to hear a story when it sways from side to side, as if it was waving hello to you.                                                                    ",
        // day 3 hint
        4 => "Creativity among plants is still being studied. Scientists do not agree on where the pencil and paper come from, but the resulting output is often non-trivial and personal in nature. A simple \"good job\" will make any plant\'s day.                                                                                              ",
        else => "                                                                                                                                                                                                                                                                                                                             error\n",
    };
    print("{s}\n", .{hint});
    try io.sleep(.fromMilliseconds(75), .awake);
}

pub fn main(init: std.process.Init) !void {
    // putting this in main rather than the user input
    // function means i can keep all the initializing here
    const io = init.io;
    const alloc = std.heap.page_allocator;
    const s_txt_space = try alloc.alloc(u8, 1028);
    defer alloc.free(s_txt_space);

    print("---W a t e r---T h e---P l a n t---\n", .{});
    try io.sleep(.fromMilliseconds(600), .awake);

    var n_day: u8 = 0;
    var myplant = Plant{
        .n_health = 6,
        // value is set at the start of each day
        // if not then we panic i think
        .o_desire = undefined,
    };

    var b_ok_has_been_typed: bool = false;
    print("The word \"ok\" is something you can type here because it is inside quotation marks. Type \"ok\" and press enter if you understand. > ", .{});
    const claim_to_godhood = try user_input(io, s_txt_space);
    if (std.mem.eql(u8, claim_to_godhood, "bleh")) {
        b_debugMode = true;
        b_ok_has_been_typed = true;
    } // old title was "bleh" so this is officially an inside joke now bc i accidentally showed that version to the playtester
    if (std.mem.eql(u8, claim_to_godhood, "ok")) {
        b_ok_has_been_typed = true;
    }
    try io.sleep(.fromMilliseconds(75), .awake);

    while (b_ok_has_been_typed) {
        n_day = 0;
        myplant.n_health = 6;
        print("\n\nPlant health: {d}.\n", .{myplant.n_health});
        try io.sleep(.fromMilliseconds(75), .awake);

        while (true) {
            myplant.setDesire(n_day);
            print("\n-----------------------------------------\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("\nIt is day {d} today.\nDo you want to help the plant grow (\"a\") or seek guidance (\"b\")?\n", .{n_day});
            try io.sleep(.fromMilliseconds(75), .awake);
            print("a/b ?\n", .{});

            const s_user_txt = try user_input(io, s_txt_space);
            print("\n", .{});
            try io.sleep(.fromMilliseconds(75), .awake);

            if (std.mem.eql(u8, s_user_txt, "a")) {
                if (b_debugMode) print("CURRENT STATE BEFORE HELP: \n{f}\n", .{myplant});
                // myplant.debugHelp(io, n_day, s_txt_space); // obsolete but like, wait do we just keep this around for posterity or do we just say it's in the git history and that's it?
                try myplant.help(io, n_day, s_txt_space);
            } else if (std.mem.eql(u8, s_user_txt, "b")) {
                if (b_debugMode) print("CURRENT STATE BEFORE BOOK: \n{f}\n", .{myplant});
                if (b_debugMode) print("{s}\n", .{s_user_txt});

                try read(io, n_day);

                if (b_debugMode) print("you read a bit, but you didn't help the plant.\n", .{});
                myplant.hurtPlant(n_day);
            } else {
                print("Oof, that's not an option. Anyway, it's the next day now, and you didn't help the plant.\n", .{});
                myplant.hurtPlant(n_day);
            }
            try io.sleep(.fromMilliseconds(75), .awake);

            if (myplant.n_health != 0) myplant.healPlant();
            if (b_debugMode) print("DAYEND, plant healed unless you commented it out\n", .{});
            print("After day {d}, health: {d}.\n", .{ n_day, myplant.n_health });
            // i want something slower than just a 500ms sleep
            // health is important and the player should read it
            print("Press enter to continue > ", .{});
            _ = try user_input(io, s_txt_space);
            if (myplant.n_health == 0) break;

            n_day += 1;
            if (n_day >= 5) break;
        }

        if (b_debugMode and myplant.n_health == 0) {
            print("GAME END: it died\n", .{});
            print("last day: {d}\n", .{n_day}); // if 5 then thats the last day bc we set the day before checking end game condition
        } else if (b_debugMode and myplant.n_health != 0) {
            print("GAME END: alive\n", .{});
            print("last day: {d}\n", .{n_day});
        }

        // end for normal ppl
        const s_dead_flower = // how does one draw a rosebud without ai genning one
            \\Here lies a dead flower.
            \\             __
            \\        _   / /|
            \\       |\\  \/_/
            \\       \_\| / __
            \\          \/_/__\
            \\   ____,__/__,_____,______)/\
            \\   -,------,----,-----,---,\/
            \\art credit: jgs
        ;
        const s_vibrant_flower =
            \\You win!
            \\     _,--._.-,
            \\    /\_r-,\_ )
            \\ .-.) _;='_/ (.;
            \\  \ \'     \/S )
            \\   L.'-. _.'|-'
            \\  <_`-'\'_.'/
            \\    `'-._( \
            \\     ___   \\,      ___
            \\     \ .'-. \\   .-'_. /
            \\      '._' '.\\/.-'_.'
            \\         '--``\('--'
            \\               \\
            \\               `\\,
            \\art credit: snd  \|
        ;

        if (myplant.n_health == 0) {
            print("{s}\n\n", .{s_dead_flower});
            try io.sleep(.fromMilliseconds(75), .awake);
            switch (n_day) {
                2 => print("Friendly reminder that this is the death message you get when you literally do nothing. If you arrived here by doing more than nothing, then that is simply a testament to how horribly you are playing right now.\n\n", .{}),
                3 => print("Obviously, you haven't been reading the hints that closely, because the book hides a secret code. It is seven letters long.\n\n", .{}),
                4 => print("Allow me to hand you the diploma from Horrible Gardener's University for your degree in Trying Really Really Hard Not To Kill Plants And Still Failing Somehow.\n\n", .{}),
                else => print("haxxor detected or more likely something bad happened >:c\n\n", .{}),
            }
        }
        if (myplant.n_health != 0) print("{s}\n", .{s_vibrant_flower});
        try io.sleep(.fromMilliseconds(75), .awake);

        print("Press enter to continue or \"exit\" to stop playing > ", .{});
        const continue_text: []const u8 = try user_input(io, s_txt_space);
        if (std.mem.eql(u8, continue_text, "exit")) break else print("\nRestarting the game...\n", .{});
    }
    if (!b_ok_has_been_typed) {
        print("You are getting this message because you didn't type \"ok\". If you would like to play, please restart the game and type what is inside the quotation marks to start.\n", .{});
        print("Press enter when finished reading > ", .{});
        _ = try user_input(io, s_txt_space);
    }
}
