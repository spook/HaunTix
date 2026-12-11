# HaunTix v2 dependencies. Debian package names in comments.
requires 'perl', '5.032';
requires 'Config::Std';             # libconfig-std-perl
requires 'DBI';                     # libdbi-perl
requires 'DBD::mysql';              # libdbd-mysql-perl (works with MariaDB)
requires 'Gtk3';                    # libgtk3-perl
requires 'HTTP::Tiny', '0.070';     # core
requires 'IO::Socket::SSL';         # libio-socket-ssl-perl (HTTPS for HTTP::Tiny)
requires 'JSON::PP';                # core
on 'test' => sub {
    requires 'Test::More', '0.98';  # core
};
