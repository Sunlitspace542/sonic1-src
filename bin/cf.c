// Reconstruction of SEGA's cf.exe symbol converter. This is needed to generate some equate files for data addresses.
#include <ctype.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define LINE_CAPACITY 4096
#define COPY_CAPACITY 8192

enum conversion {
    CONVERT_Z_TEXT,
    CONVERT_Z_BINARY,
    CONVERT_EQU_TEXT,
    CONVERT_EQU_BINARY,
    CONVERT_EQU_PUBLIC,
    CONVERT_HEX_ASM,
    CONVERT_HEX_BINARY
};

struct byte_writer {
    FILE *output;
    enum conversion mode;
    unsigned int column;
};

static void print_usage(FILE *output)
{
    fputs("Usage: cf [-option] [src_file] [dst_file]\n"
          "  -Z   text symbol file -> ZAX event file\n"
          "  -ZB  binary symbol file -> ZAX event file\n"
          "  -E   text symbol file -> EQU file\n"
          "  -EB  binary symbol file -> EQU file\n"
          "  -P   binary symbol file -> EQU and public declarations\n"
          "  -D   Intel HEX/S-record file -> dc.b file\n"
          "  -HB  Intel HEX/S-record file -> binary file\n"
          "Use '-' for standard input or output. With no file names, stdin/stdout are used.\n",
          output);
}

static int ascii_equal(const char *left, const char *right)
{
    while (*left != '\0' && *right != '\0') {
        if (tolower((unsigned char)*left) != tolower((unsigned char)*right))
            return 0;
        ++left;
        ++right;
    }
    return *left == '\0' && *right == '\0';
}

static int parse_conversion(const char *option, enum conversion *mode)
{
    if (ascii_equal(option, "-z"))
        *mode = CONVERT_Z_TEXT;
    else if (ascii_equal(option, "-zb"))
        *mode = CONVERT_Z_BINARY;
    else if (ascii_equal(option, "-e"))
        *mode = CONVERT_EQU_TEXT;
    else if (ascii_equal(option, "-eb"))
        *mode = CONVERT_EQU_BINARY;
    else if (ascii_equal(option, "-p"))
        *mode = CONVERT_EQU_PUBLIC;
    else if (ascii_equal(option, "-d"))
        *mode = CONVERT_HEX_ASM;
    else if (ascii_equal(option, "-hb"))
        *mode = CONVERT_HEX_BINARY;
    else
        return 0;
    return 1;
}

static int read_line(FILE *input, char *line, size_t capacity,
                     unsigned long line_number, const char *path)
{
    size_t length;

    if (fgets(line, (int)capacity, input) == NULL)
    {
        if (ferror(input))
            fprintf(stderr, "%s: input read failed\n", path);
        return ferror(input) ? -1 : 0;
    }

    length = strlen(line);
    if (length == capacity - 1 && line[length - 1] != '\n' && !feof(input)) {
        fprintf(stderr, "%s:%lu: line is too long\n", path, line_number);
        return -1;
    }
    if (length > 0 && line[length - 1] == '\n')
        line[--length] = '\0';
    if (length > 0 && line[length - 1] == '\r')
        line[--length] = '\0';
    if (length > 0 && (unsigned char)line[length - 1] == 0x1a)
        line[--length] = '\0';
    return 1;
}

static int normalize_hex_value(char *value)
{
    size_t length = strlen(value);
    size_t start = 0;
    size_t end = length;
    size_t i;

    if (length >= 2 && value[0] == '0' &&
        (value[1] == 'x' || value[1] == 'X'))
        start = 2;
    else if (length > 0 && value[0] == '$')
        start = 1;
    if (end > start && (value[end - 1] == 'h' || value[end - 1] == 'H'))
        --end;
    if (start == end)
        return 0;
    for (i = start; i < end; ++i) {
        if (!isxdigit((unsigned char)value[i]))
            return 0;
    }
    if (start != 0 || end != length) {
        memmove(value, value + start, end - start);
        value[end - start] = '\0';
    }
    return 1;
}

static int write_text_symbol(FILE *output, enum conversion mode,
                             const char *name, const char *value,
                             unsigned long line_number, const char *path)
{
    char normalized[LINE_CAPACITY];

    if (strlen(value) >= sizeof(normalized)) {
        fprintf(stderr, "%s:%lu: address is too long\n", path, line_number);
        return 0;
    }
    strcpy(normalized, value);
    if (!normalize_hex_value(normalized)) {
        fprintf(stderr, "%s:%lu: invalid hexadecimal address '%s'\n",
                path, line_number, value);
        return 0;
    }

    if (mode == CONVERT_Z_TEXT) {
        if (fprintf(output, "%s 0%sH\n", name, normalized) < 0)
            return 0;
    } else if (fprintf(output, "%s%sequ\t$%s\n", name,
                       strlen(name) < 8 ? "\t\t" : "\t", normalized) < 0) {
        return 0;
    }
    return 1;
}

static int convert_text_symbols(FILE *input, FILE *output,
                                enum conversion mode, const char *path)
{
    char line[LINE_CAPACITY];
    unsigned long line_number = 0;
    int result;

    for (;;) {
        char *name;
        char *value;
        char *cursor;

        result = read_line(input, line, sizeof(line), ++line_number, path);
        if (result <= 0)
            return result == 0;

        cursor = line;
        while (isspace((unsigned char)*cursor))
            ++cursor;
        if (*cursor == '\0' || *cursor == ';' || *cursor == '#')
            continue;

        name = cursor;
        while (*cursor != '\0' && !isspace((unsigned char)*cursor))
            ++cursor;
        if (*cursor == '\0') {
            fprintf(stderr, "%s:%lu: expected a symbol name and address\n",
                    path, line_number);
            return 0;
        }
        *cursor++ = '\0';
        while (isspace((unsigned char)*cursor))
            ++cursor;
        value = cursor;
        while (*cursor != '\0' && !isspace((unsigned char)*cursor) &&
               *cursor != ';' && *cursor != '#')
            ++cursor;
        if (cursor == value) {
            fprintf(stderr, "%s:%lu: expected an address for '%s'\n",
                    path, line_number, name);
            return 0;
        }
        *cursor = '\0';
        if (!write_text_symbol(output, mode, name, value, line_number, path)) {
            if (!ferror(output))
                return 0;
            return 0;
        }
    }
}

static int write_binary_symbol(FILE *output, enum conversion mode,
                               const unsigned char *record, size_t name_limit,
                               size_t value_offset, unsigned long record_number,
                               const char *path)
{
    char name[40];
    size_t name_length = 0;
    size_t i;

    while (name_length < name_limit && record[name_length] != '\0') {
        name[name_length] = (char)record[name_length];
        ++name_length;
    }
    if (name_length == name_limit) {
        fprintf(stderr, "%s: record %lu has no terminated symbol name\n",
                path, record_number);
        return 0;
    }
    if (name_length == 0)
        return 1;
    name[name_length] = '\0';

    if (mode == CONVERT_Z_BINARY) {
        if (fprintf(output, "%s 0%02x%02x%02xh\n", name,
                    record[value_offset], record[value_offset + 1],
                    record[value_offset + 2]) < 0)
            return 0;
    } else {
        if (mode == CONVERT_EQU_PUBLIC && name_length >= 8 &&
            fprintf(output, " public\t%s\n", name) < 0)
            return 0;
        if (fprintf(output, "%s%sequ\t$%02x%02x%02x\n", name,
                    name_length < 8 ? "\t\t" : "\t",
                    record[value_offset], record[value_offset + 1],
                    record[value_offset + 2]) < 0)
            return 0;
    }

    for (i = 0; i < name_length; ++i) {
        if (!isprint((unsigned char)name[i])) {
            fprintf(stderr, "%s: record %lu contains a non-printable symbol name\n",
                    path, record_number);
            return 0;
        }
    }
    return 1;
}

static int convert_binary_symbols(FILE *input, FILE *output,
                                  enum conversion mode, const char *path)
{
    unsigned char record[38];
    int first = fgetc(input);
    size_t record_size;
    size_t value_offset;
    size_t name_limit;
    unsigned long record_number = 0;

    if (first == EOF) {
        if (ferror(input))
            fprintf(stderr, "%s: input read failed\n", path);
        return !ferror(input);
    }
    if (first == 0xe0) {
        record_size = 38;
        value_offset = 33;
        name_limit = 33;
    } else {
        record_size = 16;
        value_offset = 11;
        name_limit = 11;
        record[0] = (unsigned char)first;
        if (fread(record + 1, 1, record_size - 1, input) != record_size - 1) {
            fprintf(stderr, "%s: incomplete binary symbol record\n", path);
            return 0;
        }
        ++record_number;
        if (!write_binary_symbol(output, mode, record, name_limit,
                                 value_offset, record_number, path))
            return 0;
    }

    while (fread(record, 1, record_size, input) == record_size) {
        ++record_number;
        if (!write_binary_symbol(output, mode, record, name_limit,
                                 value_offset, record_number, path))
            return 0;
    }
    if (ferror(input)) {
        fprintf(stderr, "%s: input read failed\n", path);
        return 0;
    }
    if (!feof(input)) {
        fprintf(stderr, "%s: incomplete binary symbol record\n", path);
        return 0;
    }
    return 1;
}

static int hex_digit(char character)
{
    if (character >= '0' && character <= '9')
        return character - '0';
    character = (char)tolower((unsigned char)character);
    if (character >= 'a' && character <= 'f')
        return character - 'a' + 10;
    return -1;
}

static int parse_hex_byte(const char *text, unsigned char *value)
{
    int high = hex_digit(text[0]);
    int low = hex_digit(text[1]);

    if (high < 0 || low < 0)
        return 0;
    *value = (unsigned char)((high << 4) | low);
    return 1;
}

static int emit_byte(struct byte_writer *writer, unsigned char byte)
{
    if (writer->mode == CONVERT_HEX_BINARY)
        return fputc(byte, writer->output) != EOF;

    if (writer->column == 0) {
        if (fprintf(writer->output, "\tdc.b\t$%03x", byte) < 0)
            return 0;
    } else if (fprintf(writer->output, ",$%03x", byte) < 0) {
        return 0;
    }
    if (++writer->column == 8) {
        if (fputc('\n', writer->output) == EOF)
            return 0;
        writer->column = 0;
    }
    return 1;
}

static int finish_byte_writer(struct byte_writer *writer)
{
    if (writer->mode == CONVERT_HEX_ASM && writer->column != 0)
        return fputc('\n', writer->output) != EOF;
    return 1;
}

static int parse_intel_hex(char *line, unsigned long line_number,
                           const char *path, struct byte_writer *writer,
                           int *ended)
{
    size_t length = strlen(line);
    unsigned char count;
    unsigned char type;
    unsigned char ignored;
    unsigned int checksum;
    size_t i;

    if (length == 0)
        return 1;
    if (*ended) {
        fprintf(stderr, "%s:%lu: record found after end-of-file record\n",
                path, line_number);
        return 0;
    }
    if (line[0] != ':' || length < 11 || ((length - 1) & 1) != 0 ||
        !parse_hex_byte(line + 1, &count) ||
        !parse_hex_byte(line + 3, &ignored) ||
        !parse_hex_byte(line + 5, &ignored) ||
        !parse_hex_byte(line + 7, &type)) {
        fprintf(stderr, "%s:%lu: malformed Intel HEX record\n", path, line_number);
        return 0;
    }
    if (length != 11 + (size_t)count * 2) {
        fprintf(stderr, "%s:%lu: record length does not match byte count\n",
                path, line_number);
        return 0;
    }
    checksum = 0;
    for (i = 1; i < length; i += 2) {
        unsigned char byte;
        if (!parse_hex_byte(line + i, &byte)) {
            fprintf(stderr, "%s:%lu: invalid hexadecimal byte\n", path, line_number);
            return 0;
        }
        checksum += byte;
    }
    if ((checksum & 0xffu) != 0) {
        fprintf(stderr, "%s:%lu: Intel HEX checksum mismatch\n", path, line_number);
        return 0;
    }
    switch (type) {
    case 0:
        for (i = 0; i < count; ++i) {
            unsigned char byte;
            if (!parse_hex_byte(line + 9 + i * 2, &byte) ||
                !emit_byte(writer, byte))
                return 0;
        }
        return 1;
    case 1:
        if (count != 0) {
            fprintf(stderr, "%s:%lu: invalid Intel HEX end record\n",
                    path, line_number);
            return 0;
        }
        *ended = 1;
        return 1;
    case 2:
    case 4:
        if (count != 2) {
            fprintf(stderr, "%s:%lu: invalid extended address record\n",
                    path, line_number);
            return 0;
        }
        return 1;
    case 3:
    case 5:
        if (count != 4) {
            fprintf(stderr, "%s:%lu: invalid start address record\n",
                    path, line_number);
            return 0;
        }
        return 1;
    default:
        fprintf(stderr, "%s:%lu: unsupported Intel HEX record type %02x\n",
                path, line_number, type);
        return 0;
    }
}

static int srec_address_size(char type)
{
    switch (type) {
    case '0':
    case '1':
    case '5':
    case '9':
        return 2;
    case '2':
    case '6':
    case '8':
        return 3;
    case '3':
    case '7':
        return 4;
    default:
        return 0;
    }
}

static int parse_s_record(char *line, unsigned long line_number,
                          const char *path, struct byte_writer *writer,
                          int *ended)
{
    size_t length = strlen(line);
    unsigned char count;
    unsigned int checksum;
    int address_size;
    size_t i;
    char type;

    if (length == 0)
        return 1;
    if (*ended) {
        fprintf(stderr, "%s:%lu: record found after termination record\n",
                path, line_number);
        return 0;
    }
    if (length < 4 || line[0] != 'S' ||
        (address_size = srec_address_size(line[1])) == 0 ||
        ((length - 4) & 1) != 0 ||
        !parse_hex_byte(line + 2, &count) ||
        length != 4 + (size_t)count * 2 ||
        count < (unsigned char)(address_size + 1)) {
        fprintf(stderr, "%s:%lu: malformed S-record\n", path, line_number);
        return 0;
    }

    checksum = count;
    for (i = 0; i < count; ++i) {
        unsigned char byte;
        if (!parse_hex_byte(line + 4 + i * 2, &byte)) {
            fprintf(stderr, "%s:%lu: invalid hexadecimal byte\n", path, line_number);
            return 0;
        }
        checksum += byte;
    }
    if ((checksum & 0xffu) != 0xffu) {
        fprintf(stderr, "%s:%lu: S-record checksum mismatch\n", path, line_number);
        return 0;
    }

    type = line[1];
    if (type == '1' || type == '2' || type == '3') {
        size_t data_count = count - (size_t)address_size - 1;
        for (i = 0; i < data_count; ++i) {
            unsigned char byte;
            if (!parse_hex_byte(line + 4 + ((size_t)address_size + i) * 2,
                                &byte) ||
                !emit_byte(writer, byte))
                return 0;
        }
    } else if (type == '7' || type == '8' || type == '9') {
        *ended = 1;
    }
    return 1;
}

static int convert_hex_records(FILE *input, FILE *output,
                               enum conversion mode, const char *path)
{
    char line[LINE_CAPACITY];
    struct byte_writer writer;
    unsigned long line_number = 0;
    int format = 0;
    int ended = 0;
    int result;

    writer.output = output;
    writer.mode = mode;
    writer.column = 0;
//    if (mode == CONVERT_HEX_ASM && fputs("label:\n", output) == EOF)  // sunlit remove 2026.12.30 so output of -D can be used as-is without duplicate labels
//        return 0;

    for (;;) {
        char *start;
        result = read_line(input, line, sizeof(line), ++line_number, path);
        if (result <= 0)
            break;
        if (line[0] == '\0' || (unsigned char)line[0] == 0x1a)
            continue;
        start = line;
        while (*start == ' ' || *start == '\t')
            ++start;
        if (*start == '\0')
            continue;
        if (format == 0)
            format = *start == ':' ? 1 : (*start == 'S' ? 2 : 0);
        if (format == 0 || (*start == ':' && format != 1) ||
            (*start == 'S' && format != 2)) {
            fprintf(stderr, "%s:%lu: unsupported or mixed record format\n",
                    path, line_number);
            return 0;
        }
        if (start != line)
            memmove(line, start, strlen(start) + 1);
        if (format == 1) {
            if (!parse_intel_hex(line, line_number, path, &writer, &ended))
                return 0;
        } else if (!parse_s_record(line, line_number, path, &writer, &ended)) {
            return 0;
        }
    }
    if (result < 0)
        return 0;
    return finish_byte_writer(&writer);
}

static int copy_stream(FILE *input, FILE *output)
{
    unsigned char buffer[COPY_CAPACITY];
    size_t bytes;

    while ((bytes = fread(buffer, 1, sizeof(buffer), input)) != 0) {
        if (fwrite(buffer, 1, bytes, output) != bytes)
            return 0;
    }
    return !ferror(input) && !ferror(output);
}

int main(int argc, char **argv)
{
    enum conversion mode;
    const char *source_path = NULL;
    const char *destination_path = NULL;
    FILE *input = stdin;
    FILE *temporary_output;
    FILE *destination = stdout;
    int result;

    if (argc == 2 && (ascii_equal(argv[1], "-h") ||
                      ascii_equal(argv[1], "--help"))) {
        print_usage(stdout);
        return 0;
    }
    if (argc < 2 || argc > 4 || !parse_conversion(argv[1], &mode)) {
        print_usage(stderr);
        return 2;
    }
    if (argc >= 3 && strcmp(argv[2], "-") != 0)
        source_path = argv[2];
    if (argc >= 4 && strcmp(argv[3], "-") != 0)
        destination_path = argv[3];

    if (source_path != NULL) {
        input = fopen(source_path, "rb");
        if (input == NULL) {
            fprintf(stderr, "cf: cannot open '%s': %s\n",
                    source_path, strerror(errno));
            return 1;
        }
    }

    temporary_output = tmpfile();
    if (temporary_output == NULL) {
        fprintf(stderr, "cf: cannot create temporary output: %s\n",
                strerror(errno));
        if (input != stdin)
            fclose(input);
        return 1;
    }

    switch (mode) {
    case CONVERT_Z_TEXT:
    case CONVERT_EQU_TEXT:
        result = convert_text_symbols(input, temporary_output, mode,
                                      source_path != NULL ? source_path : "<stdin>");
        break;
    case CONVERT_Z_BINARY:
    case CONVERT_EQU_BINARY:
    case CONVERT_EQU_PUBLIC:
        result = convert_binary_symbols(input, temporary_output, mode,
                                        source_path != NULL ? source_path : "<stdin>");
        break;
    case CONVERT_HEX_ASM:
    case CONVERT_HEX_BINARY:
        result = convert_hex_records(input, temporary_output, mode,
                                     source_path != NULL ? source_path : "<stdin>");
        break;
    default:
        result = 0;
        break;
    }

    if (input != stdin && fclose(input) != 0) {
        fprintf(stderr, "cf: error closing input file\n");
        result = 0;
    }
    if (!result || fflush(temporary_output) != 0 ||
        fseek(temporary_output, 0, SEEK_SET) != 0) {
        if (result || ferror(temporary_output))
            fprintf(stderr, "cf: failed to prepare converted output\n");
        fclose(temporary_output);
        return 1;
    }

    if (destination_path != NULL) {
        destination = fopen(destination_path,
                             mode == CONVERT_HEX_BINARY ? "wb" : "w");
        if (destination == NULL) {
            fprintf(stderr, "cf: cannot open '%s' for writing: %s\n",
                    destination_path, strerror(errno));
            fclose(temporary_output);
            return 1;
        }
    }

    result = copy_stream(temporary_output, destination);
    if (fclose(temporary_output) != 0)
        result = 0;
    if (destination != stdout) {
        if (fclose(destination) != 0)
            result = 0;
    } else if (fflush(destination) != 0) {
        result = 0;
    }
    if (!result) {
        fprintf(stderr, "cf: failed writing converted output\n");
        return 1;
    }
    return 0;
}
