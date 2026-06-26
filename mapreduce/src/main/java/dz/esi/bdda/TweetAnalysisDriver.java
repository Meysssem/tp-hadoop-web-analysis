package dz.esi.bdda;

import java.util.Arrays;

public class TweetAnalysisDriver {
    private TweetAnalysisDriver() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length > 0 && TweetAnalysisDriver.class.getName().equals(args[0])) {
            args = Arrays.copyOfRange(args, 1, args.length);
        }

        if (args.length < 1) {
            usage();
            System.exit(2);
        }

        String jobName = args[0].toLowerCase();
        String[] jobArgs = Arrays.copyOfRange(args, 1, args.length);
        int status;

        if ("total".equals(jobName)) {
            status = TotalTweetCount.run(jobArgs);
        } else if ("specific".equals(jobName)) {
            status = SpecificHashtagCount.run(jobArgs);
        } else if ("hashtags".equals(jobName)) {
            status = HashtagFrequency.run(jobArgs);
        } else {
            usage();
            status = 2;
        }

        System.exit(status);
    }

    private static void usage() {
        System.err.println("Usage:");
        System.err.println("  TweetAnalysisDriver total <input> <output>");
        System.err.println("  TweetAnalysisDriver specific <input> <output> <hashtag>");
        System.err.println("  TweetAnalysisDriver hashtags <input> <output>");
    }
}
