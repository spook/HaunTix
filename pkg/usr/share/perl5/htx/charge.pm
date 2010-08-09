#=============================================================================
#
# Hauntix Point of Sale - Credit Card Charge object
#
#-----------------------------------------------------------------------------

use strict;
use warnings;

package htx::charge;
  use htx;
  use htx::db;
  use Digest::MD5 qw/md5_hex/;
  use Term::Emit qw/:all/;
  my $DEBUG = $ENV{'HTX_DEBUG'} || 0;

sub new {
    emit __PACKAGE__ . "::new()" if $DEBUG;
    my ($class, $htx) = @_;
    my $this = {
        htx          => $htx,
        err          => q{},
        trnId        => 0,          # Transaction ID in transactions table
        chgId        => 0,          #  int not null primary key auto_increment,
        chgTimestamp => 0,          #  timestamp default now(),
        chgType      => q{Charge},  #  enum ("Charge", "Refund", "Void"),

        # Sent into the processor, along with our account info, pwd's, etc.
        chgDuplicateMode => 0,      # boolean comment "Is duplicate checking enabled?",
        chgRequestAmount => 0,      # int comment "Amount requested to be charged, in cents",

        # The following fields are returned from the processor on a successful charge
        chgAmount                     => 0,      # int comment "Amount charged, in cents",
        chgApprovalCode               => q{},    # varchar(6),
        chgBatchNum                   => q{},    #  varchar(6),
        chgCardType                   => q{},    #  varchar(16),
        chgCommercialCardResponseCode => q{},    #  char(1) default " ",
        chgExpDate                    => q{},    #  char(4),
        chgMaskedAcctNum              => q{},    #  varchar(24),
        chgProcessorResponse          => q{},    #  varchar(32),
        chgResponseCode               => q{},    #  int,
        chgTransactionID              => q{},    #  char(12),  ***Not the htx trnId!***

        # Additional info we store in the database
        chgAcctNumHash                => q{},    #  char(32) comment "MD5 hash of card account number",
        chgComment                    => q{},    #  varchar(255)

        # NEVER STORE THE FOLLOWING INFO IN THE D/B!
        #   Only used to void a charge if the transaction is cancelled.
        track   => q{},
        acct    => q{},
        expdate => q{},
        ccv     => q{},
    };
    bless($this, $class);
    return $this;
}

# Set/get the account number
sub acct {
    my ($this, $val) = @_;
    if (defined $val) {
        $this->{acct} = $val;
        $this->{chgAcctNumHash} = md5_hex($val);
    }
    return $this->{acct};
}

# Get the cc processor's approval code (see also rcode)
sub acode {
    my $this = shift;
    return $this->{chgApprovalCode};
}

# Get-only (not set) the amount that was actually charged (in cents)
sub amount_charged {
    my ($this) = @_;
    return $this->{chgAmount};
}

# Set/get the amount to be charged (in cents)
sub amount_requested {
    my ($this, $amt) = @_;
    $this->{chgRequestAmount} = $amt
        if defined $amt;
    return $this->{chgRequestAmount};
}

# Set/get the CCV code
sub ccv {
    my ($this, $val) = @_;
    $this->{ccv} = $val if defined $val;
    return $this->{ccv};
}

# Set/get comment
sub comment {
    my ($this, $val) = @_;
    $this->{chgComment} = $val
        if defined $val;
    return $this->{chgComment};
}


# Set/get duplicate checking mode (true means dup check enabled)
sub dup_mode {
    my ($this, $dup) = @_;
    $this->{chgDuplicateMode} = $dup ? 1 : 0
        if defined $dup;
    return $this->{chgDuplicateMode};
}

# Return current error string
sub error {
    my $this = shift;
    return $this->{err};
}

# Set/get the expiration date (mmyy)
sub expdate {
    my ($this, $val) = @_;
    $this->{expdate} = $val if defined $val;
    return $this->{expdate};
}

# Parse text response from CC processor
sub parse_proc {
    my ($this, $text) = @_;
    foreach my $k (qw/
        AcctNumSource
        Amount
        ApprovalCode
        BatchAmount
        BatchNum
        CardType
        CommercialCardResponseCode
        ExpDate
        MaskedAcctNum
        ProcessorResponse
        ResponseCode
        ResponseDescription
        TransactionID /
        ) {
        $this->{"chg$k"} = $text =~ m/^\s*$k\s+=>\s+(.+)\s*$/im ? $1 : q{};
        if ($k =~ m{Amount$}i) {
            # Processor uses float dollars.  Use cents for internal storage.
            $this->{"chg$k"} = cent($this->{"chg$k"});
        }
    }
}

sub rcode {
    my $this = shift;
    return $this->{chgResponseCode};
}

sub rdesc {
    my $this = shift;
    return $this->{chgResponseDescription};
}

# Write the record to the database; returns error string.
sub save {
    emit __PACKAGE__ . "::save()" if $DEBUG;
    my $this = shift;
    my $db = $this->{htx}->{db};
    my $sql = "INSERT INTO charges SET "
            . " trnId = $this->{trnId}";
    foreach my $k (keys %$this) {
        next if $k !~ m/^chg/;
        next if $k eq "chgId";
        next if $k eq "chgTimestamp";
        next if $k eq "chgBatchAmount";         # We don't store this in the d/b
        next if $k eq "chgResponseDescription"; # We don't store this in the d/b
        if ($k eq "chgDuplicateMode") {
            $sql .= qq{, $k = '} 
                 . ($this->{chgDuplicateMode}? "true" : "false") 
                 . q{'};
        }
        else {
            $sql .= ", $k = " . $db->quote($this->{$k})
        }
    }
    $sql .= q{;};
    emit_text "SQL = $sql" if $DEBUG;
    my $err = $db->insert($sql);
    emit_error {-reason => $db->error} if $DEBUG && $db->error;
    return $this->{err} = $db->error if $db->error;
    $this->{chgId} = $db->last_id;
    emit_error {-reason => $db->error} if $DEBUG && $db->error;
    return $this->{err} = $db->error if $db->error;
    return $this->{err} = q{};
}

# Set/get the track swipe
sub track {
    my ($this, $val) = @_;
    if (defined $val) {
        $this->{track} = $val;
        if ($val =~ m{^\;(\d{13,19})\=}) {
            my $acctnum = $1;
            $this->{chgAcctNumHash} = md5_hex($acctnum);
        }
    }
    return $this->{track};
}

# Get/set the HTX transaction ID (not the CC transaction ID)
sub trnid {
    my ($this, $val) = @_;
    $this->{trnId} = $val if defined $val;
    return $this->{trnId};
}

# Get/set the type (Charge, Refund, ...)
sub type {
    my ($this, $val) = @_;
    $this->{chgType} = $val if defined $val;
    return $this->{chgType};
}


1;
