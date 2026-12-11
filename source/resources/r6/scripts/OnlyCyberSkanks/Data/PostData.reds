module OnlyCyberSkanks.Data

public class PhotoModeShot {
    public let screenshotIndex: Int32;
    public let pathHash: Uint32;
    public let path: String;
    public let creationDate: Uint64;
    public let displayTitle: String;
    public let caption: String;
    public let vibeIndex: Int32;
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
        shot.caption = CommentPool.GeneratePhotoCaption(index);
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
        let pool: array<String>;
        switch vibeIndex {
            case 1:
                pool = [
                    "Late-night neon glow straight from Jig-Jig Street. Who's tipping first?",
                    "Pink holograms, wet pavement, and zero regrets on Jig-Jig.",
                    "If you're walking past Jig-Jig tonight, look up — I'm already trending.",
                    "Neon reflections and midnight tease. Drop an eddie for the encore.",
                    "Westbrook after hours hits different. Subs get the uncropped cut.",
                    "Hotter than a Jig-Jig BD booth — tip jar's wide open, chooms."
                ];
                break;
            case 2:
                pool = [
                    "Suite-level chrome and executive taste. Arasaka whales only.",
                    "Champagne above the smog line. Show me that corporate expense account.",
                    "Charter Hill luxury, zero compromises. High rollers to the front.",
                    "Konpeki vibes and platinum optics — worth every quarterly bonus.",
                    "Dressed for the boardroom, posting for the penthouse VIPs.",
                    "Executive exclusive. If you have to ask the price, keep scrolling."
                ];
                break;
            case 3:
                pool = [
                    "Fresh off a gig, still dangerous. Mercs tip double.",
                    "Afterlife lights, fresh iron, and a killer angle.",
                    "Between contracts and still looking this preem. Drinks on the fixer.",
                    "Major leagues only — tip like you just cleared a heist.",
                    "Survived another Watson gig, celebrated with a camera roll drop.",
                    "Legend in the making. Afterlife regulars know where to spend their eddies."
                ];
                break;
            case 4:
                pool = [
                    "ICE melted, optics locked on you. Jack in and stay awhile.",
                    "Direct neural upload — no firewall can block this set.",
                    "Quickhacked your feed and your wallet. Stay wired, chooms.",
                    "Pure cyan glow and overclocked chrome. Full res behind the paywall.",
                    "Breaching your Kiroshis in 4K. Drop a tip to keep the link alive.",
                    "Zero latency, maximum voltage — straight from the Netrunner chair."
                ];
                break;
            default:
                return CommentPool.GeneratePhotoCaption(seed);
        }

        let count = ArraySize(pool);
        let idx = RandRange(0, count);
        if idx < 0 || idx >= count {
            idx = Abs(seed) % count;
        }
        return pool[idx];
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

        let whaleBodies: array<String> = [
            "Private meetup when? Name your price, eddies are no object.",
            "My favorite creator in Night City. Drop the location and I'll tip double.",
            "Worth a whole quarterly bonus. Keep rising to #1.",
            "Top of my feed every night — VIP tip incoming.",
            "Best chrome in the city. Let me know if you take in-person clients.",
            "Just wired a corporate bonus straight to your tip jar.",
            "Charter Hill's finest are all watching your climb to Legend.",
            "Consider this tip a retainer for your next private drop.",
            "Unmatched luxury. You belong at #1 on Only CyberSkanks.",
            "Putting this straight on my penthouse SmartFrame — take these eddies!"
        ];

        let whaleVibeBonus = vibeIndex == 2 ? 10 : 0;
        let vibeTipBonus = (vibeIndex == 1 || vibeIndex == 3 || vibeIndex == 4) ? 5 : 0;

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
