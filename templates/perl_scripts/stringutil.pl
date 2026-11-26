#!/usr/bin/env perl
package StringUtil;

use strict;
use warnings;

sub replace_all {
    my ($text, $search, $replacement) = @_;
    return undef unless defined $text && defined $search && defined $replacement;
    return undef if $search eq '';
    $text =~ s/\Q$search\E/$replacement/g;
    return $text;
}

sub does_contain {
    my ($text, $substring) = @_;
    return index($text, $substring) >= 0 ? 1 : 0;
}

sub trim {
    my ($text) = @_;
    $text =~ s/\A[ \t\n\r\f\x0b]+//;
    $text =~ s/[ \t\n\r\f\x0b]+\z//;
    return $text;
}

# Patterns use Perl syntax. Dot includes newlines, as in regcomp without REG_NEWLINE.
sub compile_regex {
    my ($pattern) = @_;
    return undef unless defined $pattern;
    return eval { qr/$pattern/s };
}

sub regex_group {
    my ($text, $pattern, $index) = @_;
    return undef unless defined $text && defined $index && $index =~ /\A[0-9]+\z/;
    my $regex = compile_regex($pattern);
    return undef unless defined $regex && $text =~ /$regex/;
    return undef unless defined $-[$index];
    return substr($text, $-[$index], $+[$index] - $-[$index]);
}

sub regex_group_count {
    my ($pattern) = @_;
    my $regex = compile_regex($pattern);
    return -1 unless defined $regex;

    # The empty alternative makes the match succeed even if the pattern needs input.
    # @+ includes slots for captures that did not participate, plus the full match.
    '' =~ /(?:$regex)|/;
    return scalar(@+) - 1;
}

sub regex_matches {
    my ($text, $pattern) = @_;
    return 0 unless defined $text && defined $pattern;
    my $regex = compile_regex($pattern);
    return -1 unless defined $regex;
    return ($text =~ /$regex/) ? 1 : 0;
}

sub regex_replace_all {
    my ($text, $pattern, $replacement) = @_;
    return undef unless defined $text && defined $replacement;
    my $regex = compile_regex($pattern);
    return undef unless defined $regex;

    my $result = '';
    while (length($text) && $text =~ /$regex/) {
        my ($start, $end) = ($-[0], $+[0]);
        if ($start == $end) {
            # Follow the C helper's one-character advance on an empty match.
            $result .= substr($text, 0, 1, '');
            next;
        }

        $result .= substr($text, 0, $start) . $replacement;
        substr($text, 0, $end, '');
    }
    return $result . $text;
}

sub main {
    print "== Test Started ==\n";

    print "== Testing String replace ==\n";
    my $original = 'Hello, World!';
    print "Original: $original\n";
    printf "Result: %s\n", replace_all($original, 'World', 'Universe');

    print "== Testing String contains ==\n";
    print "String: '$original'\n";
    printf "Contains 'World': %d\n", does_contain($original, 'World');
    printf "Contains 'Goodbye': %d\n", does_contain($original, 'Goodbye');

    print "== Testing String trim ==\n";
    my $padded = '   Hello World!!   ';
    print "String with space: '$padded'\n";
    printf "Trimmed: '%s'\n", trim($padded);

    print "== Testing Regex group functions ==\n";
    my $email = 'nhayashi@example.com';
    my $pattern = '(.*)@(.*)\.com';
    printf "Regex group count: %d\n", regex_group_count($pattern);
    for my $index (1, 2) {
        printf "Regex group %d: '%s'\n", $index,
            regex_group($email, $pattern, $index) // '(null)';
    }
    printf "Regex matches: %d\n", regex_matches($email, $pattern);
    printf "Regex replaced: %s\n",
        regex_replace_all($email, '@example\.com', '@example.org') // '(null)';
    return 0;
}

exit main() unless caller;
1;
