#!/usr/bin/env perl
package FileUtil;

use strict;
use warnings;
use Errno qw(EEXIST);
use File::Copy qw(copy);
use IO::Handle ();

sub read_file_fast {
    my ($path) = @_;
    open my $file, '<:raw', $path or do {
        warn "Cannot open file: $path: $!\n";
        return undef;
    };

    my $content = '';
    while (1) {
        my $bytes = read $file, my $buffer, 65536;
        unless (defined $bytes) {
            warn "Cannot read file: $path: $!\n";
            return undef;
        }
        last if $bytes == 0;
        $content .= $buffer;
    }
    return $content;
}

sub read_lines_fast {
    my ($path) = @_;
    open my $file, '<:raw', $path or do {
        warn "Cannot open file: $path: $!\n";
        return undef;
    };

    local $/ = "\n";
    my @lines = <$file>;
    if ($file->error) {
        warn "Cannot read file: $path: $!\n";
        return undef;
    }
    chomp @lines;
    return \@lines;
}

sub write_file_fast {
    my ($path, $content) = @_;
    open my $file, '>:raw', $path or do {
        warn "Cannot create file: $path: $!\n";
        return 0;
    };

    my $written = print {$file} $content;
    my $closed = close $file;
    return ($written && $closed) ? 1 : 0;
}

sub write_lines_fast {
    my ($path, $lines) = @_;
    return write_file_fast($path, join '', map { "$_\n" } @$lines);
}

sub list_directory {
    my ($path) = @_;
    opendir my $dir, $path or do {
        warn "Error opening directory: $path: $!\n";
        return undef;
    };

    my @entries = map { "$path/$_" }
                  grep { $_ ne '.' && $_ ne '..' } readdir $dir;
    closedir $dir;
    return \@entries;
}

sub get_file_size {
    my ($path) = @_;
    my $size = -s $path;
    return $size if defined $size;
    warn "Error getting file size: $path: $!\n";
    return 0;
}

sub file_exists {
    return -f $_[0] ? 1 : 0;
}

sub directory_exists {
    return -d $_[0] ? 1 : 0;
}

sub create_directory {
    return (mkdir($_[0], 0755) || $! == EEXIST) ? 1 : 0;
}

sub delete_file {
    return unlink($_[0]) ? 1 : 0;
}

sub copy_file_fast {
    my ($source, $destination) = @_;
    return 0 if -d $destination;
    return copy($source, $destination) ? 1 : 0;
}

sub move_file_fast {
    my ($source, $destination) = @_;
    return rename($source, $destination) ? 1 : 0;
}

sub search_in_file {
    my ($path, $term) = @_;
    open my $file, '<:raw', $path or do {
        warn "Cannot open file: $path: $!\n";
        return 0;
    };

    local $/ = "\n";
    while (my $line = <$file>) {
        return 1 if index($line, $term) >= 0;
    }
    warn "Cannot read file: $path: $!\n" if $file->error;
    return 0;
}

sub count_lines {
    my ($path) = @_;
    open my $file, '<:raw', $path or do {
        warn "Cannot open file: $path: $!\n";
        return 0;
    };

    local $/ = "\n";
    my $count = 0;
    $count++ while <$file>;
    if ($file->error) {
        warn "Cannot read file: $path: $!\n";
        return 0;
    }
    return $count;
}

sub main {
    my ($first_file, $second_file, $directory) = @_;
    if (@_ != 3) {
        print STDERR "Usage: $0 FILE1 FILE2 DIRECTORY\n";
        return 2;
    }

    print "Hello and welcome to Perl!\n";
    for my $path ($first_file, $second_file) {
        my $count = count_lines($path);
        print "$path\n$count\nLine count: $count\n\n";
    }

    my $entries = list_directory($directory);
    if (defined $entries) {
        print "Files in directory:\n";
        print "  $_\n" for @$entries;
    }
    return 0;
}

exit main(@ARGV) unless caller;
1;
