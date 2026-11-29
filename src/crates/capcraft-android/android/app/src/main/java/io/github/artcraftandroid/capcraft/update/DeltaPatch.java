package io.github.artcraftandroid.capcraft.update;

import java.io.BufferedInputStream;
import java.io.DataInputStream;
import java.io.EOFException;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.RandomAccessFile;
import java.nio.channels.FileChannel;
import java.nio.MappedByteBuffer;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.zip.InflaterInputStream;

/**
 * Rebuilds a new APK from the installed one and a small patch made by src/scripts/make-delta.py
 * (bsdiff's blocks in a zlib container; the format is written out there).
 *
 * Both ends are checked by SHA-256: the patch is only applied to the exact APK it was made from,
 * and what comes out must be exactly the APK that was released. Anything else is an
 * {@link IOException}, and the updater then downloads the whole APK instead.
 */
public final class DeltaPatch {
    private DeltaPatch() {}

    private static final byte[] MAGIC = {'C', 'C', 'D', 'E', 'L', 'T', 'A', '1'};

    /** The patch's header: what it was made from and what it makes. */
    public static final class Header {
        public final byte[] oldSha256;
        public final byte[] newSha256;
        public final long newLength;

        Header(byte[] oldSha256, byte[] newSha256, long newLength) {
            this.oldSha256 = oldSha256;
            this.newSha256 = newSha256;
            this.newLength = newLength;
        }
    }

    /** Builds {@code out} from {@code oldFile} and {@code patch}. */
    public static void apply(File oldFile, File patch, File out) throws IOException {
        long[] blockStart = new long[3];
        long[] rawLength = new long[3];
        long[] packedLength = new long[3];
        Header header;
        try (DataInputStream in = new DataInputStream(new BufferedInputStream(new FileInputStream(patch)))) {
            header = readHeader(in);
            long at = 8 + 32 + 32 + 8;
            for (int i = 0; i < 3; i++) {
                rawLength[i] = in.readLong();
                packedLength[i] = in.readLong();
                blockStart[i] = at + 16;
                at = blockStart[i] + packedLength[i];
                skipFully(in, packedLength[i]);
            }
        }

        if (!Arrays.equals(sha256(oldFile), header.oldSha256)) {
            throw new IOException("the installed APK is not the one this patch was made from");
        }

        try (FileChannel channel = new RandomAccessFile(oldFile, "r").getChannel();
             InputStream control = block(patch, blockStart[0], packedLength[0]);
             InputStream diff = block(patch, blockStart[1], packedLength[1]);
             InputStream extra = block(patch, blockStart[2], packedLength[2]);
             OutputStream sink = new java.io.BufferedOutputStream(new FileOutputStream(out), 1 << 16)) {
            if (channel.size() > Integer.MAX_VALUE) throw new IOException("APK too large");
            MappedByteBuffer old = channel.map(FileChannel.MapMode.READ_ONLY, 0, channel.size());
            int oldLength = (int) channel.size();

            byte[] ctrl = new byte[24];
            byte[] d = new byte[1 << 16];
            byte[] e = new byte[1 << 16];
            long oldPos = 0;
            long newPos = 0;
            while (newPos < header.newLength) {
                readFully(control, ctrl, 24);
                long x = offtin(ctrl, 0);
                long y = offtin(ctrl, 8);
                long z = offtin(ctrl, 16);
                if (x < 0 || y < 0 || newPos + x + y > header.newLength) throw new IOException("corrupt patch");

                // x bytes: the old bytes plus the stored difference
                for (long left = x; left > 0; ) {
                    int n = (int) Math.min(left, d.length);
                    readFully(diff, d, n);
                    for (int i = 0; i < n; i++) {
                        long at = oldPos + i;
                        if (at >= 0 && at < oldLength) d[i] = (byte) (d[i] + old.get((int) at));
                    }
                    sink.write(d, 0, n);
                    oldPos += n;
                    left -= n;
                }
                newPos += x;

                // y bytes: new, taken as they are
                for (long left = y; left > 0; ) {
                    int n = (int) Math.min(left, e.length);
                    readFully(extra, e, n);
                    sink.write(e, 0, n);
                    left -= n;
                }
                newPos += y;
                oldPos += z;
            }
        }

        if (out.length() != header.newLength || !Arrays.equals(sha256(out), header.newSha256)) {
            out.delete();
            throw new IOException("the rebuilt APK does not match the release");
        }
    }

    /** What the patch at {@code patch} makes, without applying it. */
    public static Header readHeader(File patch) throws IOException {
        try (DataInputStream in = new DataInputStream(new BufferedInputStream(new FileInputStream(patch)))) {
            return readHeader(in);
        }
    }

    private static Header readHeader(DataInputStream in) throws IOException {
        byte[] magic = new byte[8];
        in.readFully(magic);
        if (!Arrays.equals(magic, MAGIC)) throw new IOException("not an update patch");
        byte[] oldSha = new byte[32];
        byte[] newSha = new byte[32];
        in.readFully(oldSha);
        in.readFully(newSha);
        return new Header(oldSha, newSha, in.readLong());
    }

    /** One zlib block of the patch file, inflated as it is read. */
    private static InputStream block(File patch, long start, long packed) throws IOException {
        FileInputStream raw = new FileInputStream(patch);
        skipFully(raw, start);
        InputStream limited = new LimitedStream(raw, packed);
        return new BufferedInputStream(new InflaterInputStream(limited), 1 << 16);
    }

    private static final class LimitedStream extends InputStream {
        private final InputStream in;
        private long left;

        LimitedStream(InputStream in, long left) {
            this.in = in;
            this.left = left;
        }

        @Override
        public int read() throws IOException {
            if (left <= 0) return -1;
            int b = in.read();
            if (b >= 0) left--;
            return b;
        }

        @Override
        public int read(byte[] b, int off, int len) throws IOException {
            if (left <= 0) return -1;
            int n = in.read(b, off, (int) Math.min(len, left));
            if (n > 0) left -= n;
            return n;
        }

        @Override
        public void close() throws IOException {
            in.close();
        }
    }

    /** bsdiff's 8-byte integer: little endian, the top bit of the last byte is the sign. */
    private static long offtin(byte[] b, int at) {
        long y = b[at + 7] & 0x7F;
        for (int i = 6; i >= 0; i--) y = y * 256 + (b[at + i] & 0xFF);
        return (b[at + 7] & 0x80) != 0 ? -y : y;
    }

    private static void readFully(InputStream in, byte[] buf, int n) throws IOException {
        int got = 0;
        while (got < n) {
            int r = in.read(buf, got, n - got);
            if (r < 0) throw new EOFException("truncated patch");
            got += r;
        }
    }

    private static void skipFully(InputStream in, long n) throws IOException {
        while (n > 0) {
            long s = in.skip(n);
            if (s <= 0) {
                if (in.read() < 0) throw new EOFException("truncated patch");
                s = 1;
            }
            n -= s;
        }
    }

    /** SHA-256 of a file. */
    public static byte[] sha256(File file) throws IOException {
        try (InputStream in = new FileInputStream(file)) {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] buf = new byte[1 << 16];
            for (int n; (n = in.read(buf)) > 0; ) md.update(buf, 0, n);
            return md.digest();
        } catch (java.security.NoSuchAlgorithmException e) {
            throw new IOException(e);
        }
    }

    /** For trying the patcher on a computer: DeltaPatch OLD.apk PATCH.delta OUT.apk */
    public static void main(String[] args) throws IOException {
        long t = System.nanoTime();
        apply(new File(args[0]), new File(args[1]), new File(args[2]));
        System.out.printf("ok: %s rebuilt in %.1f s%n", args[2], (System.nanoTime() - t) / 1e9);
    }
}
