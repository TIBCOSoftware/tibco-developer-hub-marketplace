#!/usr/bin/perl
# Edits the BW6 REST process that bwdesign generates for the generic bridge mode (core Perl only).
#
#   branches <bwp>    "<K>\t<api path>\t<operation>" of every onMessage branch, in document order
#                     (the diagram refers to branch K as @messages.K)
#   invokes <bwp>     "<name>\t<api path>\t<operation>" of every REST reference invoke
#   bind <bwp> <schemas-dir> <service|bridge> <plan.json>
#                     writes the mappings (the designer's inputBinding and the runtime partBindings)
#                     of the reply, and for the bridge of the invoke, of every branch in the plan:
#                     [{"k": K, "call": "<invoke>", "echo": bool, "sample": <JSON>}]
#       service: the reply is the request body when echo is set, else the sample built against the
#                reply schema (missing required fields get a value of their type)
#       bridge:  the invoke sends the request body and the path and query parameters of the branch
#                to the peer, and the reply is the peer's reply
#       A reply without a body (status part) replies HTTP 200.
use strict;
use warnings;
use JSON::PP;

my $XSL = "http://www.w3.org/1999/XSL/Transform";
my $XSD = "http://www.w3.org/2001/XMLSchema";
my $XSLT_LANGUAGE = "urn:oasis:names:tc:wsbpel:2.0:sublang:xslt1.0";
my $CALL_TIMEOUT_MS = 60000;
my $MAX_SAMPLE_DEPTH = 12;

sub fail { print STDERR "bw-generic-bindings: $_[0]\n"; exit 1 }

sub xml_unescape {
  my $s = shift;
  $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; $s =~ s/&quot;/"/g; $s =~ s/&apos;/'/g;
  $s =~ s/&#10;/\n/g; $s =~ s/&#13;/\r/g; $s =~ s/&#9;/\t/g; $s =~ s/&amp;/&/g;
  return $s;
}
sub enc_text { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s }
sub enc_attr {
  my $s = enc_text(shift);
  $s =~ s/"/&quot;/g; $s =~ s/\n/&#10;/g; $s =~ s/\r/&#13;/g; $s =~ s/\t/&#9;/g;
  return $s;
}
sub attr { my ($tag, $name) = @_; $tag =~ /\s\Q$name\E="([^"]*)"/ ? xml_unescape($1) : undef }
sub local_name { my $s = shift // ""; $s =~ s/^[^:]*://; $s }
sub read_file {
  my $file = shift;
  open(my $fh, '<:raw', $file) or fail("cannot read $file: $!");
  local $/;
  my $text = <$fh>;
  close $fh;
  return $text;
}

# ---------------------------------------------------------------- process and WSDL

my ($bwp_text, $wsdl, %wsdl_ns, $process_ns);

sub load_process {
  my $file = shift;
  $bwp_text = read_file($file);
  $bwp_text =~ /(<wsdl:definitions\b[^>]*>)(.*?)<\/wsdl:definitions>/s or fail("no WSDL definitions in $file");
  my $tag = $1;
  $wsdl = $2;
  $wsdl_ns{$1} = xml_unescape($2) while $tag =~ /\sxmlns:([\w.-]+)="([^"]*)"/g;
  $process_ns = attr($tag, "targetNamespace") // fail("the WSDL definitions have no targetNamespace");
}

# [namespace, local name] of a QName of the WSDL definitions.
sub wsdl_qname {
  my $qname = shift;
  return [undef, $qname] unless $qname =~ /^([^:]+):(.*)$/;
  my ($prefix, $local) = ($1, $2);
  if (!defined $wsdl_ns{$prefix}) {
    # Part types such as xsd:string use a prefix declared on the message or part.
    my ($ns) = $wsdl =~ /\sxmlns:\Q$prefix\E="([^"]*)"/;
    $ns //= $XSD if $prefix =~ /^xsd?$/;
    defined $ns or fail("WSDL namespace prefix $prefix is not declared");
    $wsdl_ns{$prefix} = xml_unescape($ns);
  }
  return [$wsdl_ns{$prefix}, $local];
}

sub port_type {
  my $name = shift;
  $wsdl =~ /(<wsdl:portType\s(?:[^>]*\s)?name="\Q$name\E"[^>]*>)(.*?)<\/wsdl:portType>/s or fail("no WSDL port type $name");
  return { tag => $1, body => $2, apipath => attr($1, "tibex:bw.rest.apipath") // "" };
}

# The parts of the <input|output> message of an operation of a port type: [{name, element|type}].
sub message_parts {
  my ($port_type, $operation, $direction) = @_;
  my $body = port_type($port_type)->{body};
  $body =~ /<wsdl:operation\s(?:[^>]*\s)?name="\Q$operation\E"[^>]*>(.*?)<\/wsdl:operation>/s
    or fail("no operation $operation in port type $port_type");
  my $op = $1;
  $op =~ /<wsdl:\Q$direction\E\b([^>]*)>/ or fail("no $direction of $port_type/$operation");
  my $message = local_name(attr($1, "message"));
  $wsdl =~ /<wsdl:message\s(?:[^>]*\s)?name="\Q$message\E"[^>]*?(\/?)>/g or fail("no WSDL message $message");
  my $parts = "";
  if (!$1) {
    my $from = pos($wsdl);
    my $to = index($wsdl, "</wsdl:message>", $from);
    $parts = substr($wsdl, $from, $to - $from);
  }
  pos($wsdl) = undef;
  my @parts;
  while ($parts =~ /<wsdl:part\b([^>]*)>/g) {
    my $tag = $1;
    my %part = (name => attr($tag, "name"));
    if (defined(my $element = attr($tag, "element"))) { $part{element} = wsdl_qname($element) }
    elsif (defined(my $type = attr($tag, "type"))) { $part{type} = wsdl_qname($type) }
    push @parts, \%part;
  }
  return { message => $message, parts => \@parts };
}

sub on_messages {
  my @branches;
  while ($bwp_text =~ /<bpws:onMessage\b([^>]*)>/g) {
    my $tag = $1;
    my $pt = local_name(attr($tag, "portType"));
    push @branches, {
      k => scalar(@branches), port_type => $pt, operation => attr($tag, "operation") // "",
      variable => attr($tag, "variable") // "", apipath => port_type($pt)->{apipath},
    };
  }
  return @branches;
}

sub invokes {
  my @invokes;
  while ($bwp_text =~ /<bpws:invoke\b([^>]*)>/g) {
    my $tag = $1;
    my $pt = local_name(attr($tag, "portType"));
    my $port = port_type($pt);
    next unless ($port->{tag} =~ /tibex:source="bw\.rest\.reference"/);
    push @invokes, {
      name => attr($tag, "name") // "", port_type => $pt, operation => attr($tag, "operation") // "",
      input => attr($tag, "inputVariable") // "", output => attr($tag, "outputVariable") // "",
      apipath => $port->{apipath},
    };
  }
  return @invokes;
}

# ---------------------------------------------------------------- XML schemas

# Minimal XML reader for the generated schemas: elements and attributes, no text.
sub parse_xml {
  my ($text, $file) = @_;
  $text =~ s/<!--.*?-->//gs;
  $text =~ s/<\?.*?\?>//gs;
  $text =~ s/<!\[CDATA\[.*?\]\]>//gs;
  my $root = { children => [] };
  my @stack = ($root);
  while ($text =~ /<(\/?)([\w:.-]+)((?:\s+[\w:.-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(\/?)>/g) {
    my ($close, $name, $attrs, $empty) = ($1, $2, $3, $4);
    if ($close) {
      @stack > 1 or fail("unbalanced XML in $file");
      pop @stack;
      next;
    }
    my %attrs;
    $attrs{$1} = xml_unescape(defined $2 ? $2 : $3) while $attrs =~ /([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g;
    my $node = { name => $name, local => local_name($name), attrs => \%attrs, children => [], parent => $stack[-1] };
    push @{ $stack[-1]{children} }, $node;
    push @stack, $node unless $empty;
  }
  my ($top) = @{ $root->{children} };
  return $top;
}

my (%xsd_elements, %xsd_types);

sub load_schemas {
  my $dir = shift;
  my @files;
  my @dirs = ($dir);
  while (defined(my $d = shift @dirs)) {
    opendir(my $dh, $d) or fail("cannot read $d: $!");
    for my $entry (sort readdir $dh) {
      next if $entry =~ /^\./;
      my $path = "$d/$entry";
      if (-d $path) { push @dirs, $path }
      elsif ($entry =~ /\.xsd$/) { push @files, $path }
    }
    closedir $dh;
  }
  for my $file (@files) {
    my $schema_node = parse_xml(read_file($file), $file);
    next unless $schema_node && $schema_node->{local} eq "schema";
    my %ns;
    for my $a (keys %{ $schema_node->{attrs} }) { $ns{$1} = $schema_node->{attrs}{$a} if $a =~ /^xmlns:(.*)$/ }
    $ns{""} = $schema_node->{attrs}{xmlns} if defined $schema_node->{attrs}{xmlns};
    my $schema = {
      file => $file, tns => $schema_node->{attrs}{targetNamespace} // "", ns => \%ns,
      qualified => ($schema_node->{attrs}{elementFormDefault} // "") eq "qualified",
    };
    for my $child (@{ $schema_node->{children} }) {
      my $name = $child->{attrs}{name} // next;
      $child->{schema} = $schema;
      if ($child->{local} eq "element") { $xsd_elements{"{$schema->{tns}}$name"} //= $child }
      elsif ($child->{local} =~ /^(complexType|simpleType)$/) { $xsd_types{"{$schema->{tns}}$name"} //= $child }
    }
  }
}

sub node_schema { my $n = shift; $n = $n->{parent} while $n && !$n->{schema}; $n ? $n->{schema} : undef }

sub xsd_qname {
  my ($node, $qname) = @_;
  my $schema = node_schema($node);
  my ($prefix, $local) = $qname =~ /^([^:]+):(.*)$/ ? ($1, $2) : ("", $qname);
  my $ns = $schema->{ns}{$prefix};
  defined $ns or fail("namespace prefix '$prefix' is not declared in $schema->{file}");
  return ($ns, $local);
}

sub children_named { my ($node, $re) = @_; grep { $_->{local} =~ $re } @{ $node->{children} } }

# Type of a type QName: {builtin => local name} or {node => complexType|simpleType}.
sub resolve_type {
  my ($node, $qname) = @_;
  my ($ns, $local) = xsd_qname($node, $qname);
  return { builtin => $local } if $ns eq $XSD;
  my $type = $xsd_types{"{$ns}$local"} or fail("schema type {$ns}$local not found");
  return { node => $type };
}

# Declaration of an element node: {ns, name, min, max, type}.
sub element_decl {
  my ($node, $global) = @_;
  if (defined(my $ref = $node->{attrs}{ref})) {
    my ($ns, $local) = xsd_qname($node, $ref);
    my $target = $xsd_elements{"{$ns}$local"} or fail("schema element {$ns}$local not found");
    my $decl = element_decl($target, 1);
    @$decl{qw(min max)} = (occurs($node->{attrs}{minOccurs}, 1), occurs($node->{attrs}{maxOccurs}, 1));
    return $decl;
  }
  my $schema = node_schema($node);
  my $form = $node->{attrs}{form} // ($schema->{qualified} ? "qualified" : "unqualified");
  my $type;
  if (defined $node->{attrs}{type}) { $type = resolve_type($node, $node->{attrs}{type}) }
  elsif (my ($inline) = children_named($node, qr/^(complexType|simpleType)$/)) { $type = { node => $inline } }
  else { $type = { builtin => "anyType" } }
  return {
    ns => ($global || $form eq "qualified") ? $schema->{tns} : "",
    name => $node->{attrs}{name}, type => $type,
    min => occurs($node->{attrs}{minOccurs}, 1), max => occurs($node->{attrs}{maxOccurs}, 1),
  };
}
sub occurs { my ($v, $default) = @_; !defined $v ? $default : $v eq "unbounded" ? 1e9 : $v }

sub global_element {
  my ($ns, $local) = @{ $_[0] };
  my $node = $xsd_elements{"{" . ($ns // "") . "}$local"} or fail("schema element {" . ($ns // "") . "}$local not found");
  return element_decl($node, 1);
}

# Child element declarations of a complex type, in order (sequence, all, the first branch of a
# choice, and the base of an extension).
sub complex_children {
  my $node = shift;
  my @decls;
  for my $child (@{ $node->{children} }) {
    my $l = $child->{local};
    if ($l eq "element") { push @decls, element_decl($child, 0) }
    elsif ($l =~ /^(sequence|all|complexType)$/) { push @decls, complex_children($child) }
    elsif ($l eq "choice") { my ($first) = grep { $_->{local} =~ /^(element|sequence)$/ } @{ $child->{children} }; push @decls, $first->{local} eq "element" ? element_decl($first, 0) : complex_children($first) if $first }
    elsif ($l =~ /^(complexContent|simpleContent)$/) { push @decls, complex_children($child) }
    elsif ($l eq "extension") {
      my $base = resolve_type($child, $child->{attrs}{base});
      push @decls, complex_children($base->{node}) if $base->{node} && $base->{node}{local} eq "complexType";
      push @decls, complex_children($child);
    }
  }
  return @decls;
}

# {base => builtin local name, enums => [...]} of a simple type.
sub simple_info {
  my $type = shift;
  my @enums;
  for (my $depth = 0; $depth < 20; $depth++) {
    return { base => $type->{builtin}, enums => \@enums } if defined $type->{builtin};
    my $node = $type->{node};
    my ($restriction) = children_named($node, qr/^(restriction|union|list)$/);
    return { base => "string", enums => \@enums } unless $restriction && $restriction->{local} eq "restriction";
    push @enums, map { $_->{attrs}{value} } children_named($restriction, qr/^enumeration$/) unless @enums;
    my ($inline) = children_named($restriction, qr/^simpleType$/);
    $type = defined $restriction->{attrs}{base} ? resolve_type($restriction, $restriction->{attrs}{base})
      : $inline ? { node => $inline } : { builtin => "string" };
  }
  return { base => "string", enums => \@enums };
}

sub is_complex { my $t = shift; $t->{node} && $t->{node}{local} eq "complexType" }

# ---------------------------------------------------------------- XSLT

# Namespace prefixes of one stylesheet: tns is the process namespace like in Business Studio.
package Prefixes {
  sub new { my ($class, $process_ns) = @_; bless { list => [["tns", $process_ns]], by_ns => { $process_ns => "tns" } }, $class }
  sub of {
    my ($self, $ns) = @_;
    return "" if !defined $ns || $ns eq "";
    return $self->{by_ns}{$ns} //= do { my $p = "tns" . scalar(@{ $self->{list} }); push @{ $self->{list} }, [$p, $ns]; $p };
  }
  sub q { my ($self, $ns, $local) = @_; my $p = $self->of($ns); $p eq "" ? $local : "$p:$local" }
  sub decls { my $self = shift; join "", map { " xmlns:$_->[0]=\"" . main::xslt_attr($_->[1]) . "\"" } @{ $self->{list} } }
}

sub xslt_attr { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/"/&quot;/g; $s }
sub el { my ($name, $attrs, @children) = @_; { name => $name, attrs => $attrs // [], children => [@children] } }
sub value_of { el("xsl:value-of", [select => $_[0]]) }

sub serialize {
  my ($node, $indent) = @_;
  my $pad = defined $indent ? "\n" . ("    " x $indent) : "";
  my @attrs = @{ $node->{attrs} };
  my $open = "<$node->{name}";
  while (my ($name, $value) = splice(@attrs, 0, 2)) { $open .= " $name=\"" . xslt_attr($value) . "\"" }
  return "$pad$open/>" unless @{ $node->{children} };
  return "$pad$open>" . join("", map { serialize($_, defined $indent ? $indent + 1 : undef) } @{ $node->{children} }) . "$pad</$node->{name}>";
}

# A stylesheet: the designer's form is compact, the runtime form indented.
sub stylesheet {
  my ($prefixes, $params, $template, $nodes, $indented) = @_;
  my $xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<xsl:stylesheet xmlns:xsl=\"$XSL\"" . $prefixes->decls . " version=\"2.0\">";
  my @body = (map({ el("xsl:param", [name => $_]) } @$params), el("xsl:template", [name => $template, match => "/"], @$nodes));
  $xml .= join("", map { serialize($_, $indented ? 1 : undef) } @body);
  return $xml . ($indented ? "\n" : "") . "</xsl:stylesheet>";
}

sub xpath_string {
  my $s = shift;
  return "\"$s\"" unless $s =~ /"/;
  return "'$s'" unless $s =~ /'/;
  return "concat(" . join(", '\"', ", map { "\"$_\"" } split(/"/, $s, -1)) . ")";
}

# XPath literal of a JSON value for a simple type, or of the type's sample value.
sub literal {
  my ($info, $value) = @_;
  my $base = $info->{base};
  my @enums = @{ $info->{enums} };
  if (defined $value && !ref $value) {
    $value = $enums[0] if @enums && !grep { $_ eq $value } @enums;
  } elsif (JSON::PP::is_bool($value)) {
    $value = $value ? "true" : "false";
  } else {
    $value = @enums ? $enums[0]
      : $base =~ /^(boolean)$/ ? "true"
      : $base =~ /^(decimal|double|float)$/ ? "1.5"
      : $base =~ /(int|long|short|byte|integer)$/i ? "1"
      : $base eq "date" ? "2024-01-01"
      : $base eq "dateTime" ? "2024-01-01T00:00:00Z"
      : $base eq "time" ? "00:00:00"
      : "string";
  }
  return $value if $base =~ /^(decimal|double|float)$|(int|long|short|byte|integer)$/i && $value =~ /^-?\d+(\.\d+)?$/;
  return "$value()" if $base eq "boolean" && $value =~ /^(true|false)$/;
  return xpath_string($value);
}

# XSLT nodes of a JSON sample for an element declaration (zero or more elements).
sub sample_elements {
  my ($prefixes, $decl, $value, $present, $depth) = @_;
  my @values;
  if ($present && defined $value) {
    @values = (ref $value eq "ARRAY" && $decl->{max} > 1) ? @$value : ($value);
    splice(@values, $decl->{max}) if @values > $decl->{max};
  }
  push @values, undef if !@values && $decl->{min} >= 1 && $depth < $MAX_SAMPLE_DEPTH;
  my $name = $prefixes->q($decl->{ns}, $decl->{name});
  return map { el($name, [], sample_content($prefixes, $decl->{type}, $_, $depth + 1)) } @values;
}

sub sample_content {
  my ($prefixes, $type, $value, $depth) = @_;
  return () if defined $type->{builtin} && $type->{builtin} =~ /^any(Type|SimpleType)?$/;
  return value_of(literal(simple_info($type), $value)) unless is_complex($type);
  my @children = complex_children($type->{node});
  if (ref $value eq "ARRAY") {
    my @repeated = grep { $_->{max} > 1 } @children;
    return sample_elements($prefixes, $repeated[0], $value, 1, $depth) if @children == 1 && @repeated == 1;
    $value = undef;
  }
  my $object = ref $value eq "HASH" ? $value : {};
  return map { sample_elements($prefixes, $_, $object->{ $_->{name} }, exists $object->{ $_->{name} }, $depth) } @children;
}

# ---------------------------------------------------------------- mappings

# Path of a source part: the designer's form starts at the variable, the runtime form at the part.
sub source_path {
  my ($ctx, $var, $part, $prefixes) = @_;
  if ($ctx->{runtime}) {
    $ctx->{params}{"$var.$part->{name}"} = 1;
    return "\$$var.$part->{name}";
  }
  $ctx->{params}{$var} = 1;
  my $path = "\$$var/$part->{name}";
  $path .= "/" . $prefixes->q(@{ $part->{element} }) if $part->{element};
  return $path;
}

# Copies a source part (an element or a typed value) to a target part.
sub copy_part {
  my ($ctx, $prefixes, $var, $source, $target) = @_;
  my $path = source_path($ctx, $var, $source, $prefixes);
  return value_of($path) if $target->{type};
  fail("cannot copy the typed part $source->{name} of $var to an element") unless $source->{element};
  return el("xsl:copy-of", [select => $path]) if "@{ $source->{element} }" eq "@{ $target->{element} }";
  return el($prefixes->q(@{ $target->{element} }), [], el("xsl:copy-of", [select => "$path/*"]));
}

# The query and path parameters of the request (source part) for those of the call (target part).
sub map_parameters {
  my ($ctx, $prefixes, $var, $source, $target) = @_;
  my $source_decl = global_element($source->{element});
  my $target_decl = global_element($target->{element});
  my %source_children = map { $_->{name} => $_ } complex_children($source_decl->{type}{node});
  my $base = source_path($ctx, $var, $source, $prefixes);
  my @nodes;
  for my $child (complex_children($target_decl->{type}{node})) {
    my $from = $source_children{ $child->{name} };
    if (!$from) {
      fail("the request has no parameter $child->{name}") if $child->{min} >= 1;
      next;
    }
    my $path = "$base/" . $prefixes->q($from->{ns}, $from->{name});
    my $name = $prefixes->q($child->{ns}, $child->{name});
    if ($child->{max} > 1) {
      push @nodes, el("xsl:for-each", [select => $path], el($name, [], value_of(".")));
    } elsif ($child->{min} < 1 || $from->{min} < 1) {
      push @nodes, el("xsl:if", [test => $path], el($name, [], value_of($path)));
    } else {
      push @nodes, el($name, [], value_of($path));
    }
  }
  return el($prefixes->q(@{ $target->{element} }), [], @nodes);
}

sub status_ok {
  my ($prefixes, $part) = @_;
  return el($prefixes->q(@{ $part->{element} }), [], el("statusCode", [], value_of("200")));
}

# Bindings of a reply or invoke: the designer's inputBinding (all parts in the message element)
# and one runtime partBinding per part, both from $content->($ctx, $prefixes, $part).
sub bindings {
  my ($message, $template, $content) = @_;
  my $prefixes = Prefixes->new($process_ns);
  my $designer = { runtime => 0, params => {} };
  my @parts = map { el($_->{name}, [], $content->($designer, $prefixes, $_)) } @{ $message->{parts} };
  my $full_nodes = [el($prefixes->q($process_ns, $message->{message}), [], @parts)];
  my @runtime;
  for my $part (@{ $message->{parts} }) {
    my $ctx = { runtime => 1, params => {} };
    my @nodes = $content->($ctx, $prefixes, $part);
    @nodes = (el($part->{name}, [], @nodes)) if $part->{type};
    push @runtime, [$ctx, \@nodes];
  }
  my $full = stylesheet($prefixes, [sort keys %{ $designer->{params} }], $template, $full_nodes, 0);
  my @part_bindings = map { stylesheet($prefixes, [sort keys %{ $_->[0]{params} }], $template, $_->[1], 1) } @runtime;
  return ($full, @part_bindings);
}

# Replaces the bindings of the one activity whose attributes satisfy $match.
sub set_bindings {
  my ($kind, $match, $description, $full, @parts) = @_;
  my ($count, $out, $pos) = (0, "", 0);
  while ($bwp_text =~ /<bpws:\Q$kind\E\b([^>]*?)(\/?)>/g) {
    my ($attrs, $empty, $start, $end) = ($1, $2, $-[0], $+[0]);
    next unless $match->($attrs);
    $count++;
    my ($body, $after) = ("", $end);
    if (!$empty) {
      my $close = index($bwp_text, "</bpws:$kind>", $end);
      fail("unterminated $kind for $description") if $close < 0;
      $body = substr($bwp_text, $end, $close - $end);
      $after = $close + length("</bpws:$kind>");
    }
    my $line = rindex($bwp_text, "\n", $start) + 1;
    my ($indent) = substr($bwp_text, $line, $start - $line) =~ /^([ \t]*)/;
    $body =~ s{\s*<tibex:inputBindings\s*/>}{}g;
    $body =~ s{\s*<tibex:inputBindings>.*?</tibex:inputBindings>}{}gs;
    $body =~ s{\s*<tibex:inputBinding\b[^>]*>.*?</tibex:inputBinding>}{}gs;
    $body = "\n$indent" if $body !~ /\S/;
    my $child = "$indent    ";
    my $bindings = "\n$child<tibex:inputBinding expressionLanguage=\"$XSLT_LANGUAGE\">" . enc_text($full) . "</tibex:inputBinding>"
      . "\n$child<tibex:inputBindings>"
      . join("", map { "\n$child    <tibex:partBinding expression=\"" . enc_attr($_) . "\" expressionLanguage=\"$XSLT_LANGUAGE\"/>" } @parts)
      . "\n$child</tibex:inputBindings>";
    $out .= substr($bwp_text, $pos, $start - $pos) . "<bpws:$kind$attrs>" . $bindings . $body . "</bpws:$kind>";
    $pos = $after;
    pos($bwp_text) = $after;
  }
  fail("expected one $kind for $description, found $count") unless $count == 1;
  $bwp_text = $out . substr($bwp_text, $pos);
}

sub bind_process {
  my ($bwp, $schemas, $role, $plan_file) = @_;
  $role =~ /^(service|bridge)$/ or fail("invalid role $role");
  load_process($bwp);
  load_schemas($schemas);
  my $plan = JSON::PP->new->decode(read_file($plan_file));
  my @branches = on_messages();
  my %invokes = map { $_->{name} => $_ } invokes();
  for my $step (@$plan) {
    my $branch = $branches[$step->{k}] or fail("no onMessage branch $step->{k}");
    my ($pt, $op, $var) = @$branch{qw(port_type operation variable)};
    my $what = "$op $branch->{apipath} (branch $step->{k})";
    my $request = message_parts($pt, $op, "input");
    my %request_parts = map { $_->{name} => $_ } @{ $request->{parts} };
    my $reply = message_parts($pt, $op, "output");
    my ($reply_open) = grep { local_name(attr($_, "portType")) eq $pt && attr($_, "operation") eq $op }
      ($bwp_text =~ /<bpws:reply\b([^>]*)\/?>/g);
    defined $reply_open or fail("no reply for $what");
    my $reply_template = attr($reply_open, "variable") // "$op-input";
    my $reply_content;
    if ($role eq "service") {
      $reply_content = sub {
        my ($ctx, $prefixes, $part) = @_;
        return status_ok($prefixes, $part) if $part->{name} eq "status";
        if ($step->{echo} && $request_parts{item}) {
          return copy_part($ctx, $prefixes, $var, $request_parts{item}, $part);
        }
        if ($part->{type}) {
          return value_of(literal(simple_info({ builtin => $part->{type}[1] }), $step->{sample}));
        }
        my $decl = global_element($part->{element});
        return el($prefixes->q($decl->{ns}, $decl->{name}), [], sample_content($prefixes, $decl->{type}, $step->{sample}, 1));
      };
    } else {
      my $call = $invokes{ $step->{call} // "" } or fail("no invoke " . ($step->{call} // "(none)") . " for $what");
      my $call_reply = message_parts($call->{port_type}, $call->{operation}, "output");
      my %call_parts = map { $_->{name} => $_ } @{ $call_reply->{parts} };
      $reply_content = sub {
        my ($ctx, $prefixes, $part) = @_;
        return status_ok($prefixes, $part) if $part->{name} eq "status" || !$call_parts{ $part->{name} };
        return copy_part($ctx, $prefixes, $call->{output}, $call_parts{ $part->{name} }, $part);
      };
      my $call_request = message_parts($call->{port_type}, $call->{operation}, "input");
      my $call_content = sub {
        my ($ctx, $prefixes, $part) = @_;
        my $name = $part->{name};
        return el($prefixes->q(@{ $part->{element} })) if $name eq "httpHeaders";
        return el($prefixes->q(@{ $part->{element} }), [], el("activityTimeout", [], value_of($CALL_TIMEOUT_MS)))
          if $name eq "dynamicConfigurations";
        fail("the request of $what has no $name part for $step->{call}") unless $request_parts{$name};
        return map_parameters($ctx, $prefixes, $var, $request_parts{$name}, $part) if $name eq "parameters";
        return copy_part($ctx, $prefixes, $var, $request_parts{$name}, $part);
      };
      set_bindings("invoke", sub { (attr($_[0], "name") // "") eq $call->{name} }, "$call->{name}",
        bindings($call_request, $call->{input}, $call_content));
    }
    set_bindings("reply", sub { local_name(attr($_[0], "portType")) eq $pt && (attr($_[0], "operation") // "") eq $op },
      "$what", bindings($reply, $reply_template, $reply_content));
  }
  my $tmp = "$bwp.tmp";
  open(my $fh, '>:raw', $tmp) or fail("cannot write $tmp: $!");
  print $fh $bwp_text;
  close $fh or fail("cannot write $tmp: $!");
  rename($tmp, $bwp) or fail("cannot replace $bwp: $!");
}

my $command = shift @ARGV // "";
if ($command eq "branches" && @ARGV == 1) {
  load_process($ARGV[0]);
  print "$_->{k}\t$_->{apipath}\t$_->{operation}\n" for on_messages();
} elsif ($command eq "invokes" && @ARGV == 1) {
  load_process($ARGV[0]);
  print "$_->{name}\t$_->{apipath}\t$_->{operation}\n" for invokes();
} elsif ($command eq "bind" && @ARGV == 4) {
  bind_process(@ARGV);
} else {
  fail("usage: bw-generic-bindings.pl branches <bwp> | invokes <bwp> | bind <bwp> <schemas-dir> <service|bridge> <plan.json>");
}
