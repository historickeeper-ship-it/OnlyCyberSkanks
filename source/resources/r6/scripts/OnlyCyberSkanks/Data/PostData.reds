module OnlyCyberSkanks.Data

public class PhotoModeShot {
    public let screenshotIndex: Int32;
    public let pathHash: Uint32;
    public let path: String;
    public let creationDate: Uint64;
    public let displayTitle: String;
    public let caption: String;
    public let vibeIndex: Int32;
    public let isNSFW: Bool;
    public let brightnessLevel: Int32;
    public let basePayout: Int32;
    public let info: GameScreenshotInfo;

    public static func FromScreenshotInfo(info: GameScreenshotInfo, index: Int32) -> ref<PhotoModeShot> {
        let shot = new PhotoModeShot();
        info.screenshotIndex = index;
        shot.screenshotIndex = index;
        shot.pathHash = info.pathHash;
        shot.path = info.path;
        shot.creationDate = info.creationDate;
        shot.displayTitle = CommentPool.FormatPhotoTitle(info.path, index);
        shot.isNSFW = false;
        shot.caption = CommentPool.GetVibeCaptionForFeed(0, false, index);
        shot.vibeIndex = 0;
        shot.brightnessLevel = 0;
        shot.basePayout = 400;
        shot.info = info;
        return shot;
    }
}

public struct PostComment {
    public let author: String;
    public let body: String;
    public let tipAmount: Int32;
}

public struct UploadedPost {
    public let id: Int32;
    public let photoTitle: String;
    public let caption: String;
    public let likes: Int32;
    public let earnings: Int32;
    public let comments: array<PostComment>;
    public let screenshotPathHash: Uint32;
    public let isRealPhoto: Bool;
    public let isNSFW: Bool;
}

public struct WhaleSpicyRequest {
    public let requestId: Int32;
    public let whaleHandle: String;
    public let requiredVibeIndex: Int32;
    public let bonusEddies: Int32;
    public let dmPrompt: String;
    public let shoutoutComment: String;
}

public class CommentPool {
    public static func FormatPhotoTitle(path: String, index: Int32) -> String {
        if StrLen(path) == 0 {
            return s"Photo Mode Capture #\(index + 1)";
        }

        let name = path;
        let lastSlash = StrFindLast(name, "\\");
        let lastFwdSlash = StrFindLast(name, "/");
        if lastFwdSlash > lastSlash {
            lastSlash = lastFwdSlash;
        }
        if lastSlash >= 0 && lastSlash + 1 < StrLen(name) {
            name = StrMid(name, lastSlash + 1, StrLen(name) - (lastSlash + 1));
        }

        let dotIdx = StrFindLast(name, ".");
        if dotIdx > 0 {
            name = StrMid(name, 0, dotIdx);
        }

        if StrLen(name) == 0 {
            return s"Photo Mode Capture #\(index + 1)";
        }
        return name;
    }

    public static func GeneratePhotoCaption(seed: Int32) -> String {
        let captions: array<String> = [
            "Fresh off the Kiroshis. Night City never sleeps.",
            "Late night chrome check — subs get the full res.",
            "Caught the neon just right on this one.",
            "No filters, just Night City after dark.",
            "Exclusive drop straight from my camera roll.",
            "Tip jar's open, chooms. More sets coming soon.",
            "Zero corp censorship on this feed.",
            "New optics, new angle. Worth the sub?",
            "Caught this between gigs. Stay preem.",
            "Straight from Photo Mode to your neural link.",
            "Rain on the glass, neon on the chrome.",
            "You won't find this set on any public Net feed.",
            "Fresh out of Watson — who's still awake?",
            "Just a little preview before tonight's main drop.",
            "Better than any black-market BD on Jig-Jig Street.",
            "Felt cute, might flatline a scav later.",
            "High voltage lighting, high tier content.",
            "For my VIP subs who never miss a drop.",
            "Midnight skyline and fresh chrome polish.",
            "Your favorite Night City problem, live in 4K.",
            "Don't tell the fixers what I'm doing off the clock.",
            "No NetWatch, no limits, just pure neon.",
            "Drop a tip if you want the full private set.",
            "Stepped off the rooftop just to shoot this for you.",
            "Street cred pays the bills, subs pay for the chrome.",
            "Too hot for N54 News, just right for Only CyberSkanks.",
            "Quick mirror check before heading downtown.",
            "Every eddie goes straight into shinier implants.",
            "Keeping the city's optics glued to my feed.",
            "One shot, zero edits — pure Night City heat."
        ];

        let count = ArraySize(captions);
        let idx = RandRange(0, count);
        if idx < 0 || idx >= count {
            idx = Abs(seed) % count;
        }
        return captions[idx];
    }

    public static func GetVibeCount() -> Int32 {
        return 5;
    }

    public static func GetVibeName(vibeIndex: Int32) -> String {
        switch vibeIndex {
            case 1: return "Jig-Jig Tease";
            case 2: return "Corpo Chic";
            case 3: return "Afterlife VIP";
            case 4: return "Netrunner Glow";
            default: return "Auto";
        }
    }

    public static func GetVibeCaption(vibeIndex: Int32, seed: Int32) -> String {
        return CommentPool.GetVibeCaptionForFeed(vibeIndex, false, seed);
    }

    public static func GetVibeCaptionForFeed(vibeIndex: Int32, isNSFW: Bool, seed: Int32) -> String {
        let pool: array<String>;
        if isNSFW {
            switch vibeIndex {
                case 1:
                    pool = [
                        "Uncensored Jig-Jig after hours — PPV vault only, no free previews.",
                        "Pink neon on bare chrome. Unlock the full spicy set right here.",
                        "Way too explicit for the public feed — Jig-Jig VIPs eat first.",
                        "Clothes off, neon up. Tip heavy if you want the encore cut.",
                        "Hotter than a black-market Jig-Jig BD scroll — full private set live.",
                        "Midnight tease turned all the way up. Vault members get every angle."
                    ];
                    break;
                case 2:
                    pool = [
                        "Penthouse private set — corporate expense accounts welcome.",
                        "Silk dropped on the suite floor. Executive whales to the front.",
                        "Konpeki after-dark exclusive. High rollers only behind this paywall.",
                        "Champagne, bare skin, and zero NetWatch filters — worth every eddie.",
                        "Charter Hill private vault drop. Show me that quarterly bonus.",
                        "No boardroom dress code here — unlock the full VIP penthouse set."
                    ];
                    break;
                case 3:
                    pool = [
                        "Unzipped the merc gear after a clean gig — Afterlife VIPs get first look.",
                        "No armor, all heat. Tip like you just pulled off a major-league heist.",
                        "Between contracts and wearing almost nothing. Full set in the Vault.",
                        "Afterlife regulars asked for something spicier — consider it delivered.",
                        "Off the clock, out of uniform. Exclusive NSFW drop for my heavy tippers.",
                        "Dangerous in the street, even worse behind the paywall."
                    ];
                    break;
                case 4:
                    pool = [
                        "Direct neural overheat — uncensored 4K set straight from the chair.",
                        "Stripped the ICE and everything else. Jack in and tip to keep it live.",
                        "Overclocked, underdressed, and strictly behind the NSFW paywall.",
                        "Zero firewalls, zero clothes — full spicy Netrunner set unlocked.",
                        "Breaching your Kiroshis with the uncropped private vault cut.",
                        "High voltage skin & cyan glow — no public Net feed can host this."
                    ];
                    break;
                default:
                    pool = [
                        "Uncensored Vault exclusive — too hot for the public SFW feed.",
                        "Private PPV drop for my biggest tippers. Zero filters, full heat.",
                        "You asked for spicy, V delivered. Unlock the full set right here.",
                        "No N54 censors, no clothes, just Night City after dark.",
                        "Straight into the NSFW Vault — worth every single eddie.",
                        "Keeping the whales happy tonight. Drop a tip for the next angle.",
                        "Behind the paywall where the real eddies live.",
                        "Late-night private shoot — only my VIP vault gets to see this."
                    ];
                    break;
            }
        } else {
            switch vibeIndex {
                case 1:
                    pool = [
                        "Late-night neon glow straight from Jig-Jig Street. Hit sub for more!",
                        "Pink holograms, wet pavement, and pure Westbrook street style.",
                        "Walking past Jig-Jig tonight — share this shot with your crew!",
                        "Neon reflections and midnight street aesthetic. New subs welcome!",
                        "Westbrook after hours hits different. Public teaser before the main drop.",
                        "Caught the Jig-Jig signs in 4K — follow the feed for daily sets."
                    ];
                    break;
                case 2:
                    pool = [
                        "Suite-level chrome and executive fashion. Follow for daily drops.",
                        "City skyline above the smog line — clean Charter Hill aesthetic.",
                        "Dressed to kill in Corpo Plaza. Sub to watch the climb to #1!",
                        "Konpeki vibes and platinum optics — Night City luxury at its finest.",
                        "Boardroom sharp, street smart. Share this set with your chooms!",
                        "Executive chic — public teaser live for all new subscribers."
                    ];
                    break;
                case 3:
                    pool = [
                        "Fresh off a gig, still looking preem. Sub to follow the hustle!",
                        "Afterlife lights, fresh iron, and a killer Night City angle.",
                        "Between contracts and still owning the feed. Stay preem, chooms!",
                        "Major leagues energy — drop a follow if you're riding to #1 with me.",
                        "Survived another Watson gig, celebrated with a clean camera roll drop.",
                        "Legend in the making. Share this feed with every merc you know!"
                    ];
                    break;
                case 4:
                    pool = [
                        "ICE cool, optics locked on you. Jack in and hit subscribe!",
                        "Direct neural aesthetic — clean cyan glow straight from the Net.",
                        "Quickhacked the algorithm. Follow the feed for daily 4K shots!",
                        "Pure cyan neon and overclocked style. New subscribers eat good here.",
                        "Broadcasting in 4K across Night City — share with your netrunner crew!",
                        "Zero latency, maximum style — straight from the Netrunner chair."
                    ];
                    break;
                default:
                    return CommentPool.GeneratePhotoCaption(seed);
            }
        }

        let count = ArraySize(pool);
        let idx = RandRange(0, count);
        if idx < 0 || idx >= count {
            idx = Abs(seed) % count;
        }
        return pool[idx];
    }

    public static func GetWhaleSpicyRequest(requestId: Int32, rankTier: Int32) -> WhaleSpicyRequest {
        let req: WhaleSpicyRequest;
        let slot = ((requestId - 1) % 6) + 1;
        let rankBonus = Max(0, rankTier - 1) * 75;
        req.requestId = requestId;
        switch slot {
            case 1:
                req.whaleHandle = "ArasakaExec_VIP";
                req.requiredVibeIndex = 2;
                req.bonusEddies = 550 + rankBonus;
                req.dmPrompt = "Drop something spicy in the NSFW Vault with a [Corpo Chic] vibe — I'll wire a fat bonus.";
                req.shoutoutComment = "WHALE REQUEST FULFILLED! Worth every eddie — transferring your executive bonus now, V.";
                break;
            case 2:
                req.whaleHandle = "CharterHillSugar";
                req.requiredVibeIndex = 1;
                req.bonusEddies = 500 + rankBonus;
                req.dmPrompt = "Craving an uncensored [Jig-Jig Tease] NSFW drop tonight. Deliver it and I'll tip huge!";
                req.shoutoutComment = "OH YES! Pure Jig-Jig fire in the Vault — biggest tip of the night just landed!";
                break;
            case 3:
                req.whaleHandle = "MilitechWhale";
                req.requiredVibeIndex = 3;
                req.bonusEddies = 600 + rankBonus;
                req.dmPrompt = "Give me a spicy NSFW [Afterlife VIP] set — eddies are loaded and ready to transfer.";
                req.shoutoutComment = "EXACTLY what I paid for. Best spicy creator in Night City — bonus wired!";
                break;
            case 4:
                req.whaleHandle = "KiroshiBoardVIP";
                req.requiredVibeIndex = 4;
                req.bonusEddies = 575 + rankBonus;
                req.dmPrompt = "Looking for a private NSFW [Netrunner Glow] drop. Post it to the Vault for a VIP payout!";
                req.shoutoutComment = "Overclocked my optics with that Vault drop! Private whale bonus sent!";
                break;
            case 5:
                req.whaleHandle = "KonpekiSuite99";
                req.requiredVibeIndex = 2;
                req.bonusEddies = 650 + rankBonus;
                req.dmPrompt = "My penthouse crew wants a spicy NSFW [Corpo Chic] exclusive — name your price, V.";
                req.shoutoutComment = "Konpeki-grade perfection! Tipped double for fulfilling my NSFW request!";
                break;
            default:
                req.whaleHandle = "CrystalPalaceGuest";
                req.requiredVibeIndex = 1;
                req.bonusEddies = 700 + rankBonus;
                req.dmPrompt = "Bored in orbit — drop a spicy NSFW [Jig-Jig Tease] shot in the Vault for a massive tip!";
                req.shoutoutComment = "Best view from orbit! Wired a massive Crystal Palace whale bonus to your jar!";
                break;
        }
        return req;
    }

    public static func GetCreatorReplies() -> array<String> {
        let replies: array<String> = [
            "Thanks for the eddies, chooms! More drops coming tonight.",
            "Appreciate the love — check CONTACT if you're looking for a VIP meet.",
            "Stay subbed, the next set is going to break your Kiroshis.",
            "Tippers always get priority in my DMs. Stay preem!",
            "Night City's best fans right here — keep climbing with me to #1!",
            "New chrome, new angles, zero limits. Thanks for the support!"
        ];
        return replies;
    }

    public static func GenerateComments(count: Int32, streetCred: Int32) -> array<PostComment> {
        return CommentPool.GenerateCommentsForRank(count, streetCred, 1, 0);
    }

    public static func GenerateCommentsForRank(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32
    ) -> array<PostComment> {
        return CommentPool.GenerateCommentsWithPromo(count, streetCred, rankTier, tipChanceBonus, false);
    }

    public static func GenerateCommentsWithPromo(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32,
        guaranteeWhale: Bool
    ) -> array<PostComment> {
        return CommentPool.GenerateCommentsWithVibe(count, streetCred, rankTier, tipChanceBonus, guaranteeWhale, 0);
    }

    public static func GenerateCommentsWithVibe(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32,
        guaranteeWhale: Bool,
        vibeIndex: Int32
    ) -> array<PostComment> {
        return CommentPool.GenerateCommentsForFeed(count, streetCred, rankTier, tipChanceBonus, guaranteeWhale, vibeIndex, false);
    }

    public static func GenerateCommentsForFeed(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32,
        guaranteeWhale: Bool,
        vibeIndex: Int32,
        isNSFW: Bool
    ) -> array<PostComment> {
        let authors: array<String> = [
            "Choomba_99",
            "KiroshiSimp",
            "NeonGonk",
            "WatsonWhale",
            "CorpoBurner42",
            "MaelstromMike",
            "JigJigRegular",
            "PreemPixel",
            "NetRunnerX",
            "AldecaldoDrifter",
            "KabukiKid77",
            "HeywoodHeat",
            "ChromeChaser",
            "BraindanceJunkie",
            "RipperDocRick",
            "PacificaGhost",
            "NorthsideNiko",
            "SantoDomingoSam",
            "MetroLineVIP",
            "CyberOpticFan",
            "KerryFanboy",
            "NightCorpIntern",
            "GlenCruiser",
            "BadlandsBiker",
            "DelamainRider",
            "N54Watcher",
            "CloudsDreamer",
            "MoxSupporter"
        ];

        let bodies: array<String> = [
            "Preem shot, take my eddies!",
            "Nova lighting, drop more from Watson!",
            "Worth every single eddie on the sub.",
            "That chrome is seriously next level.",
            "My Kiroshis just glitched looking at this.",
            "Instant tip. Post another one tonight!",
            "Way better than Braindances tbh.",
            "Zeroed my bank account for this feed.",
            "Top tier Night City content right here.",
            "Subbed for life, keep 'em coming!",
            "Just renewed my tier — never miss a drop.",
            "Lighting on this shot is pure art, choom.",
            "Every gig payout I make ends up on your page.",
            "Hottest feed on the entire Net, no contest.",
            "Sent this to my whole crew, you're blowing up!",
            "My ripperdoc asked why my heart rate spiked.",
            "Need a full 4K set in this exact outfit!",
            "Best eddies I've spent all week in Night City.",
            "That angle should be illegal under NCPD law.",
            "You're easily carrying Only CyberSkanks right now.",
            "Just tipped extra — please drop a sequel!",
            "No BD scroll in Kabuki comes close to this.",
            "How are you even real?! Instant favorite.",
            "Worth skipping rent in Megabuilding H10 for.",
            "Saved to my personal shard immediately.",
            "Pure neon perfection. Take my tips!",
            "Tell me you're taking private bookings soon!",
            "Already my favorite creator on the leaderboard."
        ];

        if rankTier >= 3 || vibeIndex == 3 {
            ArrayPush(authors, "AfterlifeMerc");
            ArrayPush(authors, "LizzieVIP_77");
            ArrayPush(authors, "JapantownFixer");
            ArrayPush(authors, "RogueFan_NC");
            ArrayPush(bodies, "Saw you climbing the charts — whole Afterlife is subbed.");
            ArrayPush(bodies, "If you're ever taking private bookings, I'm paying top eddie.");
            ArrayPush(bodies, "Just cleared a fixer gig and dropped half the cut right here.");
        }

        if vibeIndex == 1 {
            ArrayPush(authors, "JigJigVIP");
            ArrayPush(authors, "WestbrookOwl");
            ArrayPush(bodies, "Pure Jig-Jig energy — best drop on the feed tonight!");
            ArrayPush(bodies, "Neon glow on point, take my eddies!");
        } else if vibeIndex == 2 {
            ArrayPush(authors, "CorpoPlazaExec");
            ArrayPush(authors, "SakaTowerSuit");
            ArrayPush(bodies, "Immaculate executive taste. Expect a generous tip.");
            ArrayPush(bodies, "Finally a creator with true Corpo Plaza class.");
        } else if vibeIndex == 4 {
            ArrayPush(authors, "IceBreaker_77");
            ArrayPush(authors, "NetwatchDropout");
            ArrayPush(bodies, "Daemon uploaded straight to my heart. Take my eddies!");
            ArrayPush(bodies, "Overclocked my optics just looking at this drop.");
        }

        if isNSFW {
            ArrayPush(bodies, "Unlocked the NSFW Vault in 0.1 seconds — worth EVERY single eddie!");
            ArrayPush(bodies, "Way hotter than any black-market BD on Jig-Jig Street!");
            ArrayPush(bodies, "Zeroed my wallet for this Vault set and I regret NOTHING.");
            ArrayPush(bodies, "My Kiroshis almost overheated — drop another spicy set tonight!");
            ArrayPush(bodies, "Best private PPV drop on Only CyberSkanks, take this tip!");
            ArrayPush(bodies, "Finally went full NSFW — worth every eddie of the VIP tier!");
        } else {
            ArrayPush(bodies, "Just shared your SFW feed to my whole crew — instant sub!");
            ArrayPush(bodies, "Cleanest aesthetic in Night City, had to hit subscribe!");
            ArrayPush(bodies, "Love the teaser shots — got me hooked on your page!");
            ArrayPush(bodies, "Trending across Watson right now, everyone's subbing!");
            ArrayPush(bodies, "Preem street style! Dropping a follow right away.");
        }

        let whaleAuthors: array<String> = [
            "ArasakaExec_VIP",
            "CharterHillSugar",
            "KonpekiSuite99",
            "MilitechWhale",
            "OrbitalAirElite",
            "NorthOakPatron",
            "KangTaoDirector",
            "BiotechnicaVP",
            "KiroshiBoardVIP",
            "CrystalPalaceGuest"
        ];

        let whaleBodies: array<String> = isNSFW
            ? [
                "Now THAT is what I pay VIP eddies for. Keep the NSFW Vault loaded!",
                "Unlocked instantly — transferring an executive bonus straight to your jar.",
                "Best spicy drop in Night City. Name your price for a private set!",
                "Worth a whole quarterly bonus. More NSFW drops like this, V!",
                "Putting this private set straight on my penthouse SmartFrame — huge tip incoming!",
                "You own the NSFW Vault on Only CyberSkanks. Take these eddies!"
            ]
            : [
                "Great teaser, V — drop something spicier in the NSFW Vault and I'll tip double!",
                "Love the look, now give us an uncensored NSFW set and watch my eddies fly.",
                "Clean shot! Post a spicy Vault drop next and I'll empty my corporate account.",
                "Private meetup or NSFW Vault next? Eddies are no object.",
                "Top of my feed every night — waiting on that next spicy Vault exclusive!"
            ];

        let whaleVibeBonus = (vibeIndex == 2 ? 10 : 0) + (isNSFW ? 12 : 0);
        let vibeTipBonus = ((vibeIndex == 1 || vibeIndex == 3 || vibeIndex == 4) ? 5 : 0) + (isNSFW ? 10 : 0);

        let results: array<PostComment>;
        let i: Int32 = 0;
        while i < count {
            let forceWhale = guaranteeWhale && i == 0;
            let whaleChance = (rankTier >= 4 ? (15 + (rankTier - 3) * 12) : 0) + whaleVibeBonus;
            let isWhale = forceWhale || (whaleChance > 0 && RandRange(0, 100) < whaleChance);
            let comment: PostComment;

            if isWhale {
                let wAuthorIdx = RandRange(0, ArraySize(whaleAuthors));
                let wBodyIdx = RandRange(0, ArraySize(whaleBodies));
                comment.author = whaleAuthors[wAuthorIdx];
                comment.body = whaleBodies[wBodyIdx];
                comment.tipAmount = RandRange(180, 400) + (streetCred * 8) + (rankTier * 70);
            } else {
                let authorIdx = RandRange(0, ArraySize(authors));
                let bodyIdx = RandRange(0, ArraySize(bodies));
                let tipRoll = RandRange(0, 100);
                let tipThreshold = 55 - tipChanceBonus - vibeTipBonus;
                if tipThreshold < 15 {
                    tipThreshold = 15;
                }

                let tip: Int32 = 0;
                if tipRoll > tipThreshold {
                    tip = RandRange(25, 100) + (streetCred * 5) + ((rankTier - 1) * 20);
                }

                comment.author = authors[authorIdx];
                comment.body = bodies[bodyIdx];
                comment.tipAmount = tip;
            }

            ArrayPush(results, comment);
            i += 1;
        }

        return results;
    }
}
