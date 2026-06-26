package dz.esi.bdda;

import java.io.IOException;
import java.util.Locale;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.Mapper;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class SpecificHashtagCount {
    private static final IntWritable ONE = new IntWritable(1);

    public static class HashtagMapper extends Mapper<Object, Text, Text, IntWritable> {
        private Text outputKey;

        @Override
        protected void setup(Context context) {
            String requested = context.getConfiguration().get("tweet.hashtag", "");
            outputKey = new Text(normalizeHashtag(requested));
        }

        @Override
        protected void map(Object key, Text value, Context context)
                throws IOException, InterruptedException {
            String line = value.toString();
            if (line.trim().isEmpty() || line.startsWith("tweet_id\t")) {
                return;
            }

            String[] parts = line.split("\t", -1);
            if (parts.length < 4) {
                return;
            }

            String hashtags = parts[3].trim();
            if (hashtags.isEmpty()) {
                return;
            }

            String requested = outputKey.toString();
            for (String tag : hashtags.split("\\s+")) {
                if (normalizeHashtag(tag).equals(requested)) {
                    context.write(outputKey, ONE);
                }
            }
        }
    }

    public static class SumReducer extends Reducer<Text, IntWritable, Text, IntWritable> {
        @Override
        protected void reduce(Text key, Iterable<IntWritable> values, Context context)
                throws IOException, InterruptedException {
            int sum = 0;
            for (IntWritable value : values) {
                sum += value.get();
            }
            context.write(key, new IntWritable(sum));
        }
    }

    static String normalizeHashtag(String value) {
        String cleaned = value == null ? "" : value.trim().toLowerCase(Locale.ROOT);
        cleaned = cleaned.replaceAll("[^#a-z0-9_]", "");
        if (cleaned.isEmpty()) {
            return cleaned;
        }
        return cleaned.startsWith("#") ? cleaned : "#" + cleaned;
    }

    public static int run(String[] args) throws Exception {
        if (args.length != 3) {
            System.err.println("Usage: SpecificHashtagCount <input> <output> <hashtag>");
            System.err.println("Exemple: SpecificHashtagCount <input> <output> \"#COVID19\"");
            return 2;
        }

        String hashtag = normalizeHashtag(args[2]);
        if (hashtag.isEmpty()) {
            System.err.println("Le hashtag demande est vide.");
            return 2;
        }

        Configuration conf = new Configuration();
        conf.set("tweet.hashtag", hashtag);
        Job job = Job.getInstance(conf, "comptage du hashtag " + hashtag);
        job.setJarByClass(SpecificHashtagCount.class);
        job.setMapperClass(HashtagMapper.class);
        job.setCombinerClass(SumReducer.class);
        job.setReducerClass(SumReducer.class);
        job.setOutputKeyClass(Text.class);
        job.setOutputValueClass(IntWritable.class);
        FileInputFormat.addInputPath(job, new Path(args[0]));
        FileOutputFormat.setOutputPath(job, new Path(args[1]));
        return job.waitForCompletion(true) ? 0 : 1;
    }

    public static void main(String[] args) throws Exception {
        System.exit(run(args));
    }
}
