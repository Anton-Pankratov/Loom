#ifndef LOOM_CODE_EDITOR_H
#define LOOM_CODE_EDITOR_H

#include "loom_bridge.h"

typedef struct { size_t location, length; } LoomCodeSpan;
typedef struct { size_t location, removed, inserted; bool present; } LoomCodeChange;
typedef struct { LoomCodeSpan selection; size_t head, length, lines; bool undo, redo; LoomCodeChange change; } LoomCodeState;
typedef struct { LoomBridgeAnswer text; LoomCodeSpan range, selection; bool replaces, ranged, selects; } LoomCodeEdit;
typedef struct { size_t line, start, end; bool first; } LoomCodeRow;
typedef struct { size_t start, end; double x; } LoomCodePiece;
typedef struct { double x, y, width, height; } LoomCodeFrame;
typedef struct { size_t index, at, depth; uint8_t step; } LoomCodeBrackets;
typedef struct { LoomCodeSpan range; uint8_t kind; } LoomCodeColour;
typedef struct { LoomCodeSpan range; size_t count; bool present; } LoomCodeRepaint;
typedef struct { size_t count, length; bool non_ascii; } LoomCodeLineState;
typedef struct { LoomCodeFrame frame; uint8_t role; } LoomCodeBar;
typedef struct { LoomBridgeAnswer bars; size_t lines, height, pixel_width, pixel_height; double scale_x, scale_y; } LoomCodeMinimap;
typedef struct { double scale_y, height; } LoomCodeMinimapPlan;

LoomBridgeAnswer loom_code_copy(uint64_t id);

LoomBridgeAnswer loom_code_buffer_new(uint8_t syntax, const uint8_t *_Nonnull text, size_t length);
LoomCodeState loom_code_buffer_act(uint64_t id, uint8_t action, intptr_t first, intptr_t second, bool extending, const uint8_t *_Nonnull text, size_t length);
LoomBridgeAnswer loom_code_buffer_text(uint64_t id, size_t start, size_t length);
LoomCodeChange loom_code_buffer_change(uint64_t id);
LoomCodeSpan loom_code_buffer_characters(uint64_t id);
LoomCodeSpan loom_code_buffer_unit(uint64_t id, size_t clicks, intptr_t offset);
LoomCodeSpan loom_code_buffer_content(uint64_t id, intptr_t offset);
size_t loom_code_buffer_line(uint64_t id, intptr_t offset);
size_t loom_code_buffer_line_start(uint64_t id, intptr_t line);
LoomCodeBrackets loom_code_buffer_brackets(uint64_t id, LoomCodeBrackets search, bool ignored);

LoomCodeEdit loom_code_typing(uint8_t syntax, uint8_t action, const uint16_t *_Nonnull text, size_t count, intptr_t location, intptr_t length,
                              const uint8_t *_Nonnull typed, size_t size);
LoomCodeBrackets loom_code_typing_brackets(const uint16_t *_Nonnull text, size_t count, intptr_t caret, LoomCodeBrackets search, bool ignored);
intptr_t loom_code_snippet_caret(const uint8_t *_Nonnull snippet, size_t length);

LoomBridgeAnswer loom_code_layout_new(uint64_t buffer, double width, double advance);
size_t loom_code_layout_replace(uint64_t id, uint64_t buffer, LoomCodeChange change);
LoomCodeRow loom_code_layout_row(uint64_t id, size_t row);
size_t loom_code_layout_row_at(uint64_t id, intptr_t offset, intptr_t line);
double loom_code_layout_x(uint64_t id, intptr_t offset, size_t row);
size_t loom_code_layout_offset(uint64_t id, size_t row, double x);
intptr_t loom_code_layout_character(uint64_t id, double x, double y);
size_t loom_code_layout_pieces(uint64_t id, size_t row, LoomCodePiece *_Nonnull pieces, size_t count);
size_t loom_code_layout_frames(uint64_t id, intptr_t location, intptr_t length, size_t first, size_t last, bool breaks, LoomCodeFrame *_Nonnull frames, size_t count);
size_t loom_code_layout_string(uint64_t id, size_t start, size_t end, uint8_t *_Nonnull text, size_t length);

LoomBridgeAnswer loom_code_matches_new(uint64_t buffer, const uint8_t *_Nonnull query, size_t length);
size_t loom_code_matches_replace(uint64_t id, uint64_t buffer, LoomCodeChange change);
size_t loom_code_matches_ranges(uint64_t id, LoomCodeSpan *_Nonnull ranges, size_t count);

LoomBridgeAnswer loom_code_tokens_new(const uint16_t *_Nonnull text, size_t count, uint8_t syntax, const uint8_t *_Nonnull libraries, size_t length);
LoomBridgeAnswer loom_code_tokens_buffer(uint64_t buffer, uint8_t syntax, const uint8_t *_Nonnull libraries, size_t length);
void loom_code_tokens_replace(uint64_t id, uint64_t buffer, LoomCodeChange change);
size_t loom_code_tokens_in(uint64_t id, size_t start, size_t end, LoomCodeColour *_Nonnull tokens, size_t count);
int8_t loom_code_tokens_kind(uint64_t id, intptr_t offset);

LoomBridgeAnswer loom_code_highlight_new(void);
void loom_code_highlight_note(uint64_t id, intptr_t location, intptr_t length, intptr_t delta, uint8_t syntax);
void loom_code_highlight_discard(uint64_t id);
LoomCodeRepaint loom_code_highlight_all(uint64_t id, const uint16_t *_Nonnull text, size_t count, uint8_t syntax, const uint8_t *_Nonnull libraries, size_t length);
LoomCodeChange loom_code_highlight_change(uint64_t id, size_t length);
LoomCodeRepaint loom_code_highlight_edit(uint64_t id, LoomCodeChange change, const uint16_t *_Nonnull text, size_t count, uint8_t syntax,
                                         const uint8_t *_Nonnull libraries, size_t length);
LoomCodeRepaint loom_code_highlight_json(uint64_t id, uint64_t lines, LoomCodeChange change, const uint16_t *_Nonnull text, size_t count, uint8_t syntax);
size_t loom_code_highlight_tokens(uint64_t id, LoomCodeColour *_Nonnull tokens, size_t count);

LoomBridgeAnswer loom_code_lines_new(void);
LoomCodeLineState loom_code_lines_state(uint64_t id);
void loom_code_lines_rebuild(uint64_t id, const uint16_t *_Nonnull text, size_t count);
bool loom_code_lines_edit(uint64_t id, intptr_t location, intptr_t length, const uint16_t *_Nonnull text, size_t count, size_t total);
size_t loom_code_lines_line(uint64_t id, intptr_t offset);
size_t loom_code_lines_start(uint64_t id, intptr_t line);
LoomBridgeAnswer loom_code_line_words(bool images, const uint16_t *_Nonnull line, size_t count, size_t limit);

LoomCodeMinimap loom_code_minimap(const uint16_t *_Nonnull text, size_t count, double width);
size_t loom_code_minimap_bars(uint64_t id, LoomCodeBar *_Nonnull bars, size_t count);
LoomCodeMinimapPlan loom_code_minimap_plan(size_t lines, double width, double height);
LoomCodeFrame loom_code_minimap_mark(size_t lines, double width, double height, intptr_t line);
LoomCodeFrame loom_code_minimap_slider(size_t lines, double width, double height, double document, LoomCodeFrame visible);
double loom_code_minimap_scroll(size_t lines, double width, double height, double point, double document, double visible);

#endif
