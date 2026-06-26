package dz.esi.bdda;

import java.io.IOException;

import org.apache.hadoop.conf.Configuration;
import org.apache.hadoop.fs.Path;
import org.apache.hadoop.io.IntWritable;
import org.apache.hadoop.io.Text;
import org.apache.hadoop.mapreduce.Job;
import org.apache.hadoop.mapreduce.Mapper;
import org.apache.hadoop.mapreduce.Reducer;
import org.apache.hadoop.mapreduce.lib.input.FileInputFormat;
import org.apache.hadoop.mapreduce.lib.output.FileOutputFormat;

public class TotalTweetCount {
    private static final Text TOTAL_KEY = new Text("TOTAL_TWEETS");
    private static final IntWritable ONE = new IntWritable(1);

    public static class TotalMapper extends Mapper<Object, Text, Text, IntWritable> {
        @Override
        protected void map(Object key, Text value, Context context)
                throws IOException, InterruptedException {
            String line = value.toString();
            if (line.trim().isEmpty() || line.startsWith("tweet_id\t")) {
                return;
            }

            String[] parts = line.split("\t", -1);
            if (parts.length < 4 || parts[2].trim().isEmpty()) {
                return;
            }

            context.write(TOTAL_KEY, ONE);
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

    public static int run(String[] args) throws Exception {
        if (args.length != 2) {
            System.err.println("Usage: TotalTweetCount <input> <output>");
            return 2;
        }

        Configuration conf = new Configuration();
        Job job = Job.getInstance(conf, "comptage total des tweets");
        job.setJarByClass(TotalTweetCount.class);
        job.setMapperClass(TotalMapper.class);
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
