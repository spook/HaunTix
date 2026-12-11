use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME         => 'htx',
    VERSION_FROM => 'lib/htx/version.pm',
    ABSTRACT     => 'Touch-screen point of sale and ticketing for event venues',
    AUTHOR       => 'Uncle Spook',
    LICENSE      => 'mit',
    EXE_FILES    => [glob 'bin/*'],
    test         => {TESTS => 't/v2/*.t'},
);
