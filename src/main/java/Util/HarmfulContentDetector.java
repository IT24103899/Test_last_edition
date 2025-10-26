package Util;

import java.util.Arrays;
import java.util.List;

public class HarmfulContentDetector {
    
    private static final List<String> HARMFUL_KEYWORDS = Arrays.asList(
        "fuck", "shit", "bitch", "asshole", "bastard", "damn you", "go to hell",
        "kill yourself", "die now", "stupid idiot", "fucking moron", 
        "racist pig", "discrimination against", "i hate you", "you suck",
        "threat to kill", "violence against", "abuse you", "harass you", 
        "scam company", "fraud business", "cheat customers","Kill","kill"
    );
    
    private static final List<String> SPAM_PATTERNS = Arrays.asList(
        "click here", "free money", "win now", "call now", "buy now",
        "limited time", "act now", "urgent", "congratulations you won"
    );
    
    public static boolean isHarmful(String text) {
        if (text == null || text.trim().isEmpty()) {
            return false;
        }
        
        String lowerText = text.toLowerCase();
        
        // Check for harmful keywords
        for (String keyword : HARMFUL_KEYWORDS) {
            if (lowerText.contains(keyword)) {
                return true;
            }
        }
        
        // Check for spam patterns
        for (String pattern : SPAM_PATTERNS) {
            if (lowerText.contains(pattern)) {
                return true;
            }
        }
        
        // Check for excessive caps (shouting) - more lenient
        long capsCount = text.chars().filter(Character::isUpperCase).count();
        if (text.length() > 20 && capsCount > text.length() * 0.8) {
            return true;
        }
        
        // Check for repeated characters (spam-like)
        if (lowerText.matches(".*([a-z])\\1{4,}.*")) {
            return true;
        }
        
        return false;
    }
    
    public static String getHarmfulReason(String text) {
        if (text == null || text.trim().isEmpty()) {
            return null;
        }
        
        String lowerText = text.toLowerCase();
        
        for (String keyword : HARMFUL_KEYWORDS) {
            if (lowerText.contains(keyword)) {
                return "Contains inappropriate language: '" + keyword + "'";
            }
        }
        
        for (String pattern : SPAM_PATTERNS) {
            if (lowerText.contains(pattern)) {
                return "Detected spam pattern: '" + pattern + "'";
            }
        }
        
        long capsCount = text.chars().filter(Character::isUpperCase).count();
        if (text.length() > 10 && capsCount > text.length() * 0.7) {
            return "Excessive use of capital letters (shouting)";
        }
        
        if (lowerText.matches(".*([a-z])\\1{4,}.*")) {
            return "Contains repeated characters (spam-like)";
        }
        
        return null;
    }
}