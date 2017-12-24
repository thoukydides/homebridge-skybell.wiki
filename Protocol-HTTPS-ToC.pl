#!/usr/bin/perl

# Homebridge plugin for SkyBell HD video doorbells
# Copyright © 2017 Alexander Thoukydides

use strict;
use warnings;

# File to be indexed
my $file = './Protocol-HTTPS.md';

# Parse the input file
open(my $in, '<', $file);
my ($prologue, $epilogue, $toc, %requests, %prefixes, $name);
while (my $line = <$in>)
{
    if (not defined $toc)
    {
        # Before table of contents
        $prologue .= $line;
        $toc = 1 if $line =~ /ToC/;
    }
    elsif ($toc and  $line =~ /^\s*\* /)
    {
        # Discard existing table of contents
    }
    else
    {
        # After table of contents
        $toc = 0;
        if ($line =~ /^#+\s+(\S.*\S)\s*$/)
        {
            $name = $1;
            ++$prefixes{$1} if $name =~ /^(\S+) /;
        }
        ($name ? $requests{$name} : $epilogue) .= $line;
    }
}
undef $in;

# Choose the sort order
sub order
{
    my $name = shift;
    $name =~ /^log/i ? "!$name" : $name;
}
my @ordered = sort { order($a) cmp order($b) } keys %requests;

# Write the output file, replacing the table of contents and sorting requests
open(my $out, '>', $file);
print $out $prologue;
my ($prefix, $indent) = ('', '');
foreach my $name (@ordered)
{
    my $anchor = lc $name;
    $anchor =~ tr/ /-/;
    if ($name =~ /^(\S+) (.*)$/ and 1 < $prefixes{$1})
    {
        print $out "* $1\n" if $prefix ne $1;
        print $out "  * [$2](#$anchor)\n";
        $prefix = $1;
    }
    else
    {
        print $out "* [$name](#$anchor)\n";
    }
}
print $out $epilogue;
foreach my $name (@ordered)
{
    print $out $requests{$name};
}
