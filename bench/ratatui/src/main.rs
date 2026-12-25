use std::time::Instant;

use std::io::{self, Write};
use std::time::Duration;

use crossterm::event::{self, Event, KeyCode, MouseButton, MouseEventKind};
use crossterm::terminal::{disable_raw_mode, enable_raw_mode};
use ratatui::backend::TestBackend;
use ratatui::buffer::Buffer;
use ratatui::layout::{Constraint, Flex, Layout, Margin, Rect};
use ratatui::style::{Color, Modifier, Style};
use ratatui::symbols::border;
use ratatui::text::Span as WidthSpan;
use ratatui::text::{Line, Span, Text};
use ratatui::widgets::calendar::{CalendarEventStore, Monthly};
use ratatui::layout::Offset;
use ratatui::symbols::Marker;
use ratatui::widgets::canvas::{Canvas, Circle, FilledLine, Line as CanvasLine, Map, MapResolution, Points, Rectangle};
use ratatui::widgets::{
    Axis, BarChart, Block, Cell, Chart, Clear, Dataset, Gauge, GraphType, LineGauge, List,
    Bar, BarGroup, BorderType, Borders, ListDirection, ListItem, Paragraph, RatatuiLogo, RatatuiMascot, Row, Scrollbar,
    ScrollbarOrientation, ScrollbarState, Shadow, Sparkline, Table, Tabs, Wrap,
};
use ratatui::Terminal;
use time::{Date, Month};

fn plain(buf: &Buffer) -> String {
    let area = buf.area;
    let mut out = String::new();
    for y in 0..area.height {
        for x in 0..area.width {
            let cell = &buf[(x, y)];
            if cell.diff_option != ratatui::buffer::CellDiffOption::Skip {
                out.push_str(cell.symbol());
            }
        }
        if y + 1 < area.height {
            out.push('\n');
        }
    }
    out
}

fn draw_to(w: u16, h: u16, f: impl FnOnce(&mut ratatui::Frame)) -> String {
    let backend = TestBackend::new(w, h);
    let mut terminal = Terminal::new(backend).unwrap();
    terminal.draw(f).unwrap();
    plain(terminal.backend().buffer())
}

fn screen_vs() -> String {
    draw_to(40, 8, |frame| {
        let rows = Layout::vertical([
            Constraint::Length(3),
            Constraint::Fill(1),
            Constraint::Length(1),
        ])
        .split(frame.area());
        frame.render_widget(Block::bordered().title("pulso"), rows[0]);
        frame.render_widget(
            Paragraph::new("Outputs   Inputs   Streams"),
            Block::bordered().inner(rows[0]),
        );
        let body = Block::bordered().inner(rows[1]);
        frame.render_widget(Block::bordered().title("spectrum"), rows[1]);
        frame.render_widget(
            Gauge::default().percent(42),
            Rect {
                x: body.x,
                y: body.y,
                width: body.width,
                height: 1,
            },
        );
        frame.render_widget(
            Paragraph::new("Jabra"),
            Rect {
                x: body.x,
                y: body.y + 1,
                width: body.width,
                height: 1,
            },
        );
        frame.render_widget(Paragraph::new("q quit"), rows[2]);
    })
}

fn dump(name: &str, text: &str) {
    println!("== {name}");
    println!("{text}");
}

fn catalog() {
    dump(
        "block",
        &draw_to(16, 3, |f| {
            f.render_widget(Block::bordered().title("pulso"), f.area());
        }),
    );
    dump(
        "block_round",
        &draw_to(16, 3, |f| {
            f.render_widget(
                Block::bordered()
                    .border_set(border::ROUNDED)
                    .title("pulso"),
                f.area(),
            );
        }),
    );
    dump(
        "block_double",
        &draw_to(16, 3, |f| {
            f.render_widget(
                Block::bordered()
                    .border_set(border::DOUBLE)
                    .title("pulso"),
                f.area(),
            );
        }),
    );
    dump(
        "block_thick",
        &draw_to(16, 3, |f| {
            f.render_widget(
                Block::bordered()
                    .border_set(border::THICK)
                    .title("pulso"),
                f.area(),
            );
        }),
    );
    dump(
        "block_pad",
        &draw_to(16, 5, |f| {
            let block = Block::bordered().title("pad").padding(ratatui::widgets::Padding::new(1, 1, 1, 1));
            let inner = block.inner(f.area());
            f.render_widget(block, f.area());
            f.render_widget(Paragraph::new("ok"), inner);
        }),
    );
    dump(
        "paragraph",
        &draw_to(12, 3, |f| {
            f.render_widget(
                Paragraph::new("wrap this line please").wrap(Wrap { trim: true }),
                f.area(),
            );
        }),
    );
    dump(
        "spans",
        &draw_to(16, 1, |f| {
            let line = Line::from(vec![
                Span::styled("Hi", Style::default().add_modifier(Modifier::BOLD)),
                Span::raw(" Lyn"),
            ]);
            f.render_widget(Paragraph::new(line), f.area());
        }),
    );
    dump(
        "list",
        &draw_to(12, 3, |f| {
            let mut state = ratatui::widgets::ListState::default();
            state.select(Some(1));
            f.render_stateful_widget(
                List::new([ListItem::new("Jabra"), ListItem::new("Speakers"), ListItem::new("HDMI")])
                    .highlight_symbol(""),
                f.area(),
                &mut state,
            );
        }),
    );
    dump(
        "table",
        &draw_to(16, 3, |f| {
            let rows = [
                Row::new(vec![Cell::from("Jabra"), Cell::from("42")]),
                Row::new(vec![Cell::from("Mic"), Cell::from("10")]),
            ];
            f.render_widget(
                Table::new(rows, [Constraint::Length(8), Constraint::Length(8)]),
                f.area(),
            );
        }),
    );
    dump(
        "tabs",
        &draw_to(28, 1, |f| {
            f.render_widget(Tabs::new(["Out", "In", "Stream"]).select(1), f.area());
        }),
    );
    dump(
        "gauge",
        &draw_to(20, 1, |f| {
            f.render_widget(Gauge::default().percent(42), f.area());
        }),
    );
    dump(
        "line_gauge",
        &draw_to(16, 1, |f| {
            f.render_widget(LineGauge::default().ratio(0.5), f.area());
        }),
    );
    dump(
        "spark",
        &draw_to(8, 1, |f| {
            f.render_widget(Sparkline::default().data([0, 20, 40, 80, 100]), f.area());
        }),
    );
    dump(
        "bars",
        &draw_to(8, 4, |f| {
            f.render_widget(
                BarChart::default()
                    .data(&[("", 1u64), ("", 4u64)][..])
                    .bar_width(1)
                    .bar_gap(0)
                    .max(4),
                f.area(),
            );
        }),
    );
    dump(
        "scrollbar",
        &draw_to(1, 4, |f| {
            let mut state = ScrollbarState::new(8).position(2);
            f.render_stateful_widget(
                Scrollbar::new(ScrollbarOrientation::VerticalRight)
                    .begin_symbol(None)
                    .end_symbol(None),
                f.area(),
                &mut state,
            );
        }),
    );
    let date = Date::from_calendar_date(2026, Month::December, 1).unwrap();
    dump(
        "calendar",
        &draw_to(21, 8, |f| {
            f.render_widget(
                Monthly::new(date, CalendarEventStore::default()).show_weekdays_header(Style::default()),
                f.area(),
            );
        }),
    );
    let layout = Layout::horizontal([Constraint::Length(4), Constraint::Length(4)])
        .flex(Flex::Center)
        .spacing(1)
        .split(Rect::new(0, 0, 16, 1));
    dump(
        "layout",
        &format!(
            "{} {} {} {}",
            layout[0].x, layout[0].width, layout[1].x, layout[1].width
        ),
    );
    let data = [(0.0, 0.0), (1.0, 1.0), (2.0, 0.0)];
    dump(
        "chart",
        &draw_to(16, 6, |f| {
            f.render_widget(
                Chart::new(vec![Dataset::default().marker(Marker::Dot).data(&data)])
                    .legend_position(None)
                    .x_axis(Axis::default().bounds([0.0, 2.0]).labels(["0", "2"]))
                    .y_axis(Axis::default().bounds([0.0, 1.0]).labels(["0", "1"])),
                f.area(),
            );
        }),
    );
    dump(
        "chart_line",
        &draw_to(16, 6, |f| {
            f.render_widget(
                Chart::new(vec![Dataset::default()
                    .marker(Marker::Dot)
                    .graph_type(GraphType::Line)
                    .data(&data)])
                    .legend_position(None)
                    .x_axis(Axis::default().bounds([0.0, 2.0]).labels(["0", "2"]))
                    .y_axis(Axis::default().bounds([0.0, 1.0]).labels(["0", "1"])),
                f.area(),
            );
        }),
    );
    dump(
        "canvas",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, ratatui::style::Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "canvas_rect",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&Rectangle::new(1.0, 1.0, 5.0, 2.0, ratatui::style::Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "shadow",
        &draw_to(10, 4, |f| {
            let block = Block::bordered().title("hi").shadow(Shadow::overlay());
            f.render_widget(block, Rect::new(0, 0, 8, 3));
        }),
    );
    dump(
        "shadow_shade",
        &draw_to(10, 4, |f| {
            let block = Block::bordered().title("hi").shadow(Shadow::light_shade());
            f.render_widget(block, Rect::new(0, 0, 8, 3));
        }),
    );
    dump(
        "clear",
        &draw_to(8, 2, |f| {
            f.render_widget(Paragraph::new("abcdefgh"), f.area());
            f.render_widget(Clear, Rect::new(2, 0, 4, 1));
        }),
    );
    dump(
        "fill",
        &draw_to(6, 2, |f| {
            f.render_widget(Block::new().style(Style::default()), f.area());
            let buf_area = f.area();
            for y in 0..buf_area.height {
                for x in 0..buf_area.width {
                    f.buffer_mut()[(x, y)].set_symbol("+");
                }
            }
        }),
    );
    dump("cursor", "hide \x1b[?25l\nshow \x1b[?25h\ngoto \x1b[3;4H");
    dump(
        "viewport_full",
        "\x1b[?1049h\x1b[?25l\x1b[?1000h\x1b[?1002h\x1b[?1006h\x1b[?2004h",
    );
    dump("viewport_inline", "\n\n\x1b[2A\x1b[?25l");
    dump("input", &parse_input());
    dump("mouse", &parse_mouse());
    let inner = Rect::new(0, 0, 16, 6).inner(Margin {
        horizontal: 2,
        vertical: 1,
    });
    dump(
        "margin",
        &format!("{} {} {} {}", inner.x, inner.y, inner.width, inner.height),
    );
    let nested = Layout::vertical([Constraint::Length(1), Constraint::Fill(1)]).split(Rect::new(0, 0, 12, 4));
    let inner = Layout::horizontal([Constraint::Length(4), Constraint::Fill(1)]).split(nested[1]);
    dump(
        "layout_nested",
        &format!(
            "{} {} {} {}\n{} {} {} {}",
            nested[0].x, nested[0].y, nested[0].width, nested[0].height,
            inner[1].x, inner[1].y, inner[1].width, inner[1].height
        ),
    );
    dump(
        "align",
        &draw_to(8, 2, |f| {
            f.render_widget(Paragraph::new("Hi").centered(), Rect::new(0, 0, 8, 1));
            f.render_widget(Paragraph::new("Hi").right_aligned(), Rect::new(0, 1, 8, 1));
        }),
    );
    dump("theme", "226224214 141620 232168074");
    dump(
        "border_quad_in",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::QUADRANT_INSIDE), f.area());
        }),
    );
    dump(
        "border_quad_out",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::QUADRANT_OUTSIDE), f.area());
        }),
    );
    dump(
        "border_eighth_wide",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::ONE_EIGHTH_WIDE), f.area());
        }),
    );
    dump(
        "border_eighth_tall",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::ONE_EIGHTH_TALL), f.area());
        }),
    );
    dump(
        "border_dash",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::LIGHT_DOUBLE_DASHED),
                f.area(),
            );
        }),
    );
    dump(
        "border_dash_heavy",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::HEAVY_DOUBLE_DASHED),
                f.area(),
            );
        }),
    );
    dump(
        "border_dash_triple",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::LIGHT_TRIPLE_DASHED),
                f.area(),
            );
        }),
    );
    dump(
        "border_dash_triple_heavy",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::HEAVY_TRIPLE_DASHED),
                f.area(),
            );
        }),
    );
    dump(
        "border_dash_quad",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::LIGHT_QUADRUPLE_DASHED),
                f.area(),
            );
        }),
    );
    dump(
        "border_dash_quad_heavy",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::HEAVY_QUADRUPLE_DASHED),
                f.area(),
            );
        }),
    );
    dump(
        "border_prop_wide",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::PROPORTIONAL_WIDE),
                f.area(),
            );
        }),
    );
    dump(
        "border_prop_tall",
        &draw_to(8, 3, |f| {
            f.render_widget(
                Block::bordered().border_set(border::PROPORTIONAL_TALL),
                f.area(),
            );
        }),
    );
    dump(
        "border_full",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::FULL), f.area());
        }),
    );
    dump(
        "border_empty",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::EMPTY), f.area());
        }),
    );
    dump(
        "block_quad",
        &draw_to(8, 3, |f| {
            f.render_widget(Block::bordered().border_set(border::QUADRANT_OUTSIDE), f.area());
        }),
    );
    dump("style", &style_dump());
    dump(
        "grapheme",
        &format!(
            "A {}\nn {}\nhan {}\ncomb {}",
            WidthSpan::raw("A").width(),
            WidthSpan::raw("ñ").width(),
            WidthSpan::raw("漢").width(),
            WidthSpan::raw("e\u{0301}").width()
        ),
    );
    dump(
        "grapheme_cells",
        &draw_to(4, 1, |f| {
            f.render_widget(Paragraph::new("漢A"), f.area());
        }),
    );
    dump(
        "layout_min",
        &split_text(
            Layout::horizontal([Constraint::Min(10), Constraint::Fill(1)])
                .split(Rect::new(0, 0, 40, 1)),
        ),
    );
    dump(
        "layout_max",
        &split_text(
            Layout::horizontal([Constraint::Max(10), Constraint::Fill(1)])
                .split(Rect::new(0, 0, 40, 1)),
        ),
    );
    dump(
        "layout_percentage",
        &split_text(
            Layout::horizontal([Constraint::Percentage(25), Constraint::Fill(1)])
                .split(Rect::new(0, 0, 40, 1)),
        ),
    );
    dump(
        "layout_ratio",
        &split_text(
            Layout::horizontal([Constraint::Ratio(1, 4), Constraint::Fill(1)])
                .split(Rect::new(0, 0, 40, 1)),
        ),
    );
    dump(
        "layout_spacing",
        &split_text(
            Layout::horizontal([Constraint::Length(4), Constraint::Length(4)])
                .spacing(2)
                .split(Rect::new(0, 0, 16, 1)),
        ),
    );
    dump("symbols_bar", " ▁▂▃▄▅▆▇█");
    dump("symbols_block", " ▏▎▍▌▋▊▉█");
    dump(
        "symbols_line",
        "│─┌┐└┘├┤┬┴┼\n│─╭╮╰╯├┤┬┴┼\n║═╔╗╚╝╠╣╦╩╬\n┃━┏┓┗┛┣┫┳┻╋",
    );
    dump(
        "logo_tiny",
        &draw_to(15, 2, |f| {
            f.render_widget(RatatuiLogo::tiny(), f.area());
        }),
    );
    dump(
        "logo_small",
        &draw_to(27, 2, |f| {
            f.render_widget(RatatuiLogo::small(), f.area());
        }),
    );
    dump(
        "mascot",
        &draw_to(32, 16, |f| {
            f.render_widget(RatatuiMascot::new(), f.area());
        }),
    );
    dump(
        "canvas_circle",
        &draw_to(10, 5, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([-10.0, 10.0])
                    .y_bounds([-10.0, 10.0])
                    .paint(|ctx| {
                        ctx.draw(&Circle::new(5.0, 2.0, 5.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    let pts = [(0.0, 0.0), (3.0, 2.0), (7.0, 3.0)];
    dump(
        "canvas_points",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&Points::new(&pts, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "canvas_map",
        &draw_to(40, 12, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([-180.0, 180.0])
                    .y_bounds([-90.0, 90.0])
                    .paint(|ctx| {
                        ctx.draw(&Map {
                            resolution: MapResolution::Low,
                            color: Color::Reset,
                        });
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "bars_horizontal",
        &draw_to(16, 2, |f| {
            f.render_widget(
                BarChart::horizontal([Bar::with_label("A", 2), Bar::with_label("B", 4)])
                    .bar_width(1)
                    .bar_gap(0)
                    .max(4),
                f.area(),
            );
        }),
    );
    dump(
        "bars_label",
        &draw_to(8, 4, |f| {
            f.render_widget(
                BarChart::vertical([Bar::with_label("A", 2), Bar::with_label("B", 4)])
                    .bar_width(1)
                    .bar_gap(0)
                    .max(4),
                f.area(),
            );
        }),
    );
    dump(
        "bars_group",
        &draw_to(8, 4, |f| {
            f.render_widget(
                BarChart::default()
                    .data(BarGroup::new(vec![Bar::new(1u64), Bar::new(4u64)]))
                    .data(BarGroup::new(vec![Bar::new(2u64), Bar::new(3u64)]))
                    .bar_width(1)
                    .bar_gap(0)
                    .group_gap(1)
                    .max(4),
                f.area(),
            );
        }),
    );
    dump(
        "list_mark",
        &draw_to(14, 3, |f| {
            let mut state = ratatui::widgets::ListState::default();
            state.select(Some(1));
            f.render_stateful_widget(
                List::new(["Jabra", "Speakers", "HDMI"]).highlight_symbol(">>"),
                f.area(),
                &mut state,
            );
        }),
    );
    dump(
        "widget_span",
        &draw_to(8, 1, |f| {
            f.render_widget(Span::raw("Hi"), f.area());
        }),
    );
    dump(
        "widget_line",
        &draw_to(8, 1, |f| {
            f.render_widget(Line::raw("Hi"), f.area());
        }),
    );
    dump(
        "widget_text",
        &draw_to(8, 2, |f| {
            f.render_widget(Text::raw("Hi\nLyn"), f.area());
        }),
    );
    dump(
        "marker_block",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Block)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_bar",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Bar)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_half",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::HalfBlock)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "symbols_braille",
        &ratatui::symbols::braille::BRAILLE.iter().collect::<String>(),
    );
    dump("symbols_half", "▀▄█");
    dump("symbols_shade", " ░▒▓█");
    dump("symbols_scroll", "│█↑↓═█◄►─█←→");
    dump(
        "symbols_pixel",
        &{
            let mut out = String::new();
            for ch in ratatui::symbols::pixel::QUADRANTS {
                out.push(ch);
            }
            for ch in ratatui::symbols::pixel::SEXTANTS {
                if ch != ' ' && ch != '▌' && ch != '▐' {
                    out.push(ch);
                }
            }
            out
        },
    );
    dump(
        "canvas_filled",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&FilledLine::new(0.0, 3.0, 7.0, 3.0, 0.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "canvas_print",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.print(0.0, 3.0, "Hi");
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "canvas_map_high",
        &draw_to(40, 12, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([-180.0, 180.0])
                    .y_bounds([-90.0, 90.0])
                    .paint(|ctx| {
                        ctx.draw(&Map {
                            resolution: MapResolution::High,
                            color: Color::Reset,
                        });
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_dot",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Dot)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_quadrant",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Quadrant)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_sextant",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Sextant)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_octant",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Octant)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "marker_custom",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Custom('*'))
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "symbols_octant",
        &ratatui::symbols::pixel::OCTANTS.iter().collect::<String>(),
    );
    dump("symbols_merge", &merge_dump());
    dump(
        "logo_color",
        &color_dump(&draw_buf(15, 2, |f| {
            f.render_widget(RatatuiLogo::tiny(), f.area());
        })),
    );
    dump(
        "mascot_color",
        &color_dump(&draw_buf(32, 16, |f| {
            f.render_widget(RatatuiMascot::new(), f.area());
        })),
    );
    let chart_data = [(0.0, 0.0), (1.0, 1.0), (2.0, 0.0)];
    dump(
        "table_mark",
        &draw_to(18, 4, |f| {
            let mut state = ratatui::widgets::TableState::default();
            state.select(Some(0));
            f.render_stateful_widget(
                Table::new(
                    [Row::new(["Jabra", "42"]), Row::new(["Mic", "10"])],
                    [Constraint::Length(6), Constraint::Length(6)],
                )
                .header(Row::new(["Name", "Val"]))
                .footer(Row::new(["end", ""]))
                .highlight_symbol(">>"),
                f.area(),
                &mut state,
            );
        }),
    );
    dump(
        "chart_bar",
        &draw_to(16, 6, |f| {
            f.render_widget(
                Chart::new(vec![Dataset::default()
                    .marker(Marker::Dot)
                    .graph_type(GraphType::Bar)
                    .data(&chart_data)])
                .legend_position(None)
                .x_axis(Axis::default().bounds([0.0, 2.0]).labels(["0", "2"]))
                .y_axis(Axis::default().bounds([0.0, 1.0]).labels(["0", "1"])),
                f.area(),
            );
        }),
    );
    dump(
        "chart_area",
        &draw_to(16, 6, |f| {
            f.render_widget(
                Chart::new(vec![Dataset::default()
                    .marker(Marker::Dot)
                    .graph_type(GraphType::Area)
                    .data(&chart_data)])
                .legend_position(None)
                .x_axis(Axis::default().bounds([0.0, 2.0]).labels(["0", "2"]))
                .y_axis(Axis::default().bounds([0.0, 1.0]).labels(["0", "1"])),
                f.area(),
            );
        }),
    );
    dump(
        "scrollbar_across",
        &draw_to(8, 2, |f| {
            let mut state = ScrollbarState::new(8).position(2);
            f.render_stateful_widget(
                Scrollbar::new(ScrollbarOrientation::HorizontalBottom)
                    .begin_symbol(None)
                    .end_symbol(None),
                f.area(),
                &mut state,
            );
        }),
    );
    dump(
        "block_title_bottom",
        &draw_to(10, 3, |f| {
            f.render_widget(
                Block::bordered()
                    .borders(Borders::TOP | Borders::BOTTOM)
                    .title_bottom("bajo"),
                f.area(),
            );
        }),
    );
    dump(
        "block_merge",
        &draw_to(12, 5, |f| {
            f.render_widget(Block::bordered().title("1"), Rect::new(0, 0, 6, 3));
            f.render_widget(
                Block::bordered()
                    .border_type(BorderType::Thick)
                    .title("2")
                    .merge_borders(ratatui::symbols::merge::MergeStrategy::Exact),
                Rect::new(3, 1, 6, 3),
            );
        }),
    );
    dump(
        "canvas_layer",
        &draw_to(8, 4, |f| {
            f.render_widget(
                Canvas::default()
                    .marker(Marker::Braille)
                    .x_bounds([0.0, 7.0])
                    .y_bounds([0.0, 3.0])
                    .paint(|ctx| {
                        ctx.draw(&CanvasLine::new(0.0, 0.0, 7.0, 3.0, Color::Reset));
                        ctx.layer();
                        ctx.draw(&CanvasLine::new(0.0, 3.0, 7.0, 0.0, Color::Reset));
                    }),
                f.area(),
            );
        }),
    );
    dump(
        "mascot_red",
        &color_dump(&draw_buf(32, 16, |f| {
            f.render_widget(
                RatatuiMascot::new().set_eye(ratatui::widgets::MascotEyeColor::Red),
                f.area(),
            );
        })),
    );
    dump(
        "gauge_label",
        &draw_to(20, 1, |f| {
            f.render_widget(Gauge::default().percent(42).label("CPU"), f.area());
        }),
    );
    dump(
        "spark_absent",
        &draw_to(8, 1, |f| {
            f.render_widget(
                Sparkline::default()
                    .data([Some(0), None, Some(40), Some(80)])
                    .absent_value_symbol("█"),
                f.area(),
            );
        }),
    );
    dump(
        "tabs_div",
        &draw_to(28, 1, |f| {
            f.render_widget(
                Tabs::new(["Out", "In"]).select(1).divider("•").padding("-", "-"),
                f.area(),
            );
        }),
    );
    dump(
        "chart_legend",
        &draw_to(32, 16, |f| {
            f.render_widget(
                Chart::new(vec![Dataset::default()
                    .name("xy")
                    .marker(Marker::Dot)
                    .data(&chart_data)])
                    .x_axis(Axis::default().bounds([0.0, 2.0]).labels(["0", "2"]))
                    .y_axis(Axis::default().bounds([0.0, 1.0]).labels(["0", "1"])),
                f.area(),
            );
        }),
    );
    dump(
        "paragraph_scroll",
        &draw_to(12, 3, |f| {
            f.render_widget(
                Paragraph::new("wrap this line please")
                    .wrap(Wrap { trim: true })
                    .scroll((1, 0)),
                f.area(),
            );
        }),
    );
    dump(
        "calendar_month",
        &draw_to(21, 8, |f| {
            f.render_widget(
                Monthly::new(date, CalendarEventStore::default())
                    .show_month_header(Style::default())
                    .show_weekdays_header(Style::default()),
                f.area(),
            );
        }),
    );
    dump(
        "calendar_around",
        &draw_to(21, 8, |f| {
            f.render_widget(
                Monthly::new(date, CalendarEventStore::default())
                    .show_weekdays_header(Style::default())
                    .show_surrounding(Style::default()),
                f.area(),
            );
        }),
    );
    dump(
        "calendar_event",
        &color_dump(&draw_buf(21, 8, |f| {
            let mut events = CalendarEventStore::default();
            events.add(
                Date::from_calendar_date(2026, Month::December, 24).unwrap(),
                Style::default().fg(Color::Indexed(196)),
            );
            f.render_widget(
                Monthly::new(date, events).show_weekdays_header(Style::default()),
                f.area(),
            );
        })),
    );
    dump(
        "list_up",
        &draw_to(12, 4, |f| {
            f.render_widget(
                List::new([
                    ListItem::new("Jabra"),
                    ListItem::new("Speakers"),
                    ListItem::new("HDMI"),
                ])
                .highlight_symbol("")
                .direction(ListDirection::BottomToTop),
                f.area(),
            );
        }),
    );
    dump(
        "table_col",
        &color_dump(&draw_buf(16, 3, |f| {
            let mut state = ratatui::widgets::TableState::default();
            state.select_column(Some(1));
            f.render_stateful_widget(
                Table::new(
                    [Row::new(["Jabra", "42"]), Row::new(["Mic", "10"])],
                    [Constraint::Length(8), Constraint::Length(8)],
                )
                .column_highlight_style(Style::default().fg(Color::Indexed(196))),
                f.area(),
                &mut state,
            );
        })),
    );
    dump(
        "line_gauge_label",
        &draw_to(16, 1, |f| {
            f.render_widget(LineGauge::default().ratio(0.5).label("CPU"), f.area());
        }),
    );
    dump(
        "scrollbar_ends",
        &draw_to(1, 6, |f| {
            let mut state = ScrollbarState::new(8).position(2);
            f.render_stateful_widget(
                Scrollbar::new(ScrollbarOrientation::VerticalRight),
                f.area(),
                &mut state,
            );
        }),
    );
    dump(
        "bars_wide",
        &draw_to(12, 4, |f| {
            f.render_widget(
                BarChart::default()
                    .data(&[("", 1u64), ("", 4u64)][..])
                    .bar_width(3)
                    .bar_gap(1)
                    .max(4),
                f.area(),
            );
        }),
    );
    let _ = Offset::new(1, 1);
}

fn draw_buf(w: u16, h: u16, f: impl FnOnce(&mut ratatui::Frame)) -> Buffer {
    let backend = TestBackend::new(w, h);
    let mut terminal = Terminal::new(backend).unwrap();
    terminal.draw(f).unwrap();
    terminal.backend().buffer().clone()
}

fn indexed(color: Color) -> bool {
    matches!(color, Color::Indexed(_))
}

fn color_dump(buf: &Buffer) -> String {
    let area = buf.area;
    let mut rows = Vec::new();
    for y in 0..area.height {
        for x in 0..area.width {
            let cell = &buf[(x, y)];
            if cell.symbol() != " " || indexed(cell.fg) || indexed(cell.bg) {
                rows.push(format!(
                    "{x} {y} {} {} {} {}",
                    cell.symbol(),
                    lyn_color(cell.fg),
                    lyn_color(cell.bg),
                    lyn_mod(cell.modifier)
                ));
            }
        }
    }
    rows.join("\n")
}

const MERGE_SYMBOLS: &[&str] = &[
    "─", "━", "│", "┃", "┄", "┅", "┆", "┇", "┈", "┉", "┊", "┋", "┌", "┍", "┎", "┏", "┐", "┑", "┒",
    "┓", "└", "┕", "┖", "┗", "┘", "┙", "┚", "┛", "├", "┝", "┞", "┟", "┠", "┡", "┢", "┣", "┤", "┥",
    "┦", "┧", "┨", "┩", "┪", "┫", "┬", "┭", "┮", "┯", "┰", "┱", "┲", "┳", "┴", "┵", "┶", "┷", "┸",
    "┹", "┺", "┻", "┼", "┽", "┾", "┿", "╀", "╁", "╂", "╃", "╄", "╅", "╆", "╇", "╈", "╉", "╊", "╋",
    "╌", "╍", "╎", "╏", "═", "║", "╒", "╓", "╔", "╕", "╖", "╗", "╘", "╙", "╚", "╛", "╜", "╝", "╞",
    "╟", "╠", "╡", "╢", "╣", "╤", "╥", "╦", "╧", "╨", "╩", "╪", "╫", "╬", "╭", "╮", "╯", "╰", "╴",
    "╵", "╶", "╷", "╸", "╹", "╺", "╻", "╼", "╽", "╾", "╿",
];

fn merge_table(strategy: ratatui::symbols::merge::MergeStrategy) -> String {
    let mut out = String::new();
    for prev in MERGE_SYMBOLS {
        for next in MERGE_SYMBOLS {
            out.push_str(strategy.merge(prev, next));
        }
    }
    out
}

fn merge_dump() -> String {
    use ratatui::symbols::merge::MergeStrategy;
    format!(
        "{}\n{}\n{}\n{}\n{}",
        MergeStrategy::Replace.merge("│", "━"),
        MergeStrategy::Exact.merge("│", "─"),
        MergeStrategy::Fuzzy.merge("┘", "╔"),
        merge_table(MergeStrategy::Exact),
        merge_table(MergeStrategy::Fuzzy),
    )
}

fn lyn_color(color: Color) -> u32 {
    match color {
        Color::Rgb(r, g, b) => r as u32 * 1_000_000 + g as u32 * 1000 + b as u32,
        Color::Black => 2_000_000_000,
        Color::Red => 2_000_000_001,
        Color::Green => 2_000_000_002,
        Color::Yellow => 2_000_000_003,
        Color::Blue => 2_000_000_004,
        Color::Magenta => 2_000_000_005,
        Color::Cyan => 2_000_000_006,
        Color::Gray => 2_000_000_007,
        Color::DarkGray => 2_000_000_008,
        Color::LightRed => 2_000_000_009,
        Color::LightGreen => 2_000_000_010,
        Color::LightYellow => 2_000_000_011,
        Color::LightBlue => 2_000_000_012,
        Color::LightMagenta => 2_000_000_013,
        Color::LightCyan => 2_000_000_014,
        Color::White => 2_000_000_015,
        Color::Indexed(n) => 2_000_000_000 + n as u32,
        Color::Reset => 0,
    }
}

fn lyn_mod(modifier: Modifier) -> u16 {
    let mut bits = 0;
    if modifier.contains(Modifier::BOLD) {
        bits |= 1;
    }
    if modifier.contains(Modifier::DIM) {
        bits |= 2;
    }
    if modifier.contains(Modifier::ITALIC) {
        bits |= 4;
    }
    if modifier.contains(Modifier::UNDERLINED) {
        bits |= 8;
    }
    if modifier.contains(Modifier::REVERSED) {
        bits |= 16;
    }
    bits
}

fn style_dump() -> String {
    let backend = TestBackend::new(8, 2);
    let mut terminal = Terminal::new(backend).unwrap();
    terminal
        .draw(|frame| {
            let area = frame.area();
            let buf = frame.buffer_mut();
            for y in 0..area.height {
                for x in 0..area.width {
                    buf[(x, y)]
                        .set_symbol(" ")
                        .set_fg(Color::Rgb(226, 224, 214))
                        .set_bg(Color::Rgb(14, 16, 20));
                }
            }
            let paints = [
                ("A", Style::default().fg(Color::Rgb(232, 168, 74)).bg(Color::Rgb(14, 16, 20))),
                ("B", Style::default().fg(Color::Red).bg(Color::Rgb(14, 16, 20))),
                ("C", Style::default().fg(Color::Rgb(226, 224, 214)).bg(Color::Rgb(14, 16, 20)).add_modifier(Modifier::BOLD)),
                ("D", Style::default().fg(Color::Rgb(226, 224, 214)).bg(Color::Rgb(14, 16, 20)).add_modifier(Modifier::DIM)),
                ("E", Style::default().fg(Color::Rgb(226, 224, 214)).bg(Color::Rgb(14, 16, 20)).add_modifier(Modifier::ITALIC)),
                ("F", Style::default().fg(Color::Rgb(226, 224, 214)).bg(Color::Rgb(14, 16, 20)).add_modifier(Modifier::UNDERLINED)),
                ("G", Style::default().fg(Color::Rgb(226, 224, 214)).bg(Color::Rgb(14, 16, 20)).add_modifier(Modifier::REVERSED)),
            ];
            for (x, (symbol, style)) in paints.iter().enumerate() {
                buf[(x as u16, 0)].set_symbol(symbol).set_style(*style);
            }
        })
        .unwrap();
    let buf = terminal.backend().buffer();
    (0..7)
        .map(|x| {
            let cell = &buf[(x, 0)];
            format!(
                "{} 0 {} {} {} {}",
                x,
                cell.symbol(),
                lyn_color(cell.fg),
                lyn_color(cell.bg),
                lyn_mod(cell.modifier)
            )
        })
        .collect::<Vec<_>>()
        .join("\n")
}

fn split_text(parts: std::rc::Rc<[Rect]>) -> String {
    parts
        .iter()
        .map(|part| format!("{} {} {} {}", part.x, part.y, part.width, part.height))
        .collect::<Vec<_>>()
        .join("\n")
}

fn winsize() -> (u16, u16) {
    let mut size = libc::winsize {
        ws_row: 0,
        ws_col: 0,
        ws_xpixel: 0,
        ws_ypixel: 0,
    };
    let rc = unsafe { libc::ioctl(libc::STDOUT_FILENO, libc::TIOCGWINSZ, &mut size) };
    if rc != 0 || size.ws_col < 20 || size.ws_row < 8 {
        (80, 24)
    } else {
        (size.ws_col, size.ws_row)
    }
}

fn echo_on() -> i32 {
    let mut term = unsafe { std::mem::zeroed::<libc::termios>() };
    let rc = unsafe { libc::tcgetattr(libc::STDIN_FILENO, &mut term) };
    if rc != 0 {
        return 0;
    }
    if term.c_lflag & libc::ECHO != 0 {
        1
    } else {
        0
    }
}

fn term_mode() {
    let (cols, rows) = winsize();
    println!("size {cols} {rows}");
    enable_raw_mode().unwrap();
    println!("raw {}", echo_on());
    disable_raw_mode().unwrap();
    println!("restore {}", echo_on());
    enable_raw_mode().unwrap();
    println!("ready");
    io::stdout().flush().unwrap();
    crossterm::execute!(
        io::stdout(),
        crossterm::event::EnableMouseCapture,
        crossterm::event::EnableBracketedPaste
    )
    .unwrap();
    let cols_was = cols;
    let rows_was = rows;
    loop {
        if event::poll(Duration::from_millis(200)).unwrap() {
            match event::read().unwrap() {
                Event::Key(key) if key.code == KeyCode::Up => {
                    println!("key 1001");
                    io::stdout().flush().unwrap();
                }
                Event::Mouse(mouse)
                    if mouse.kind == MouseEventKind::Down(MouseButton::Left) =>
                {
                    println!("mouse {} {} 0", mouse.column + 1, mouse.row + 1);
                    io::stdout().flush().unwrap();
                }
                Event::Paste(text) => {
                    println!("paste {text}");
                    io::stdout().flush().unwrap();
                }
                Event::Resize(next_cols, next_rows) => {
                    println!("resize {next_cols} {next_rows}");
                    io::stdout().flush().unwrap();
                    break;
                }
                _ => {}
            }
        } else {
            let (now_cols, now_rows) = winsize();
            if now_cols != cols_was || now_rows != rows_was {
                println!("resize {now_cols} {now_rows}");
                io::stdout().flush().unwrap();
                break;
            }
        }
    }
    let _ = crossterm::execute!(
        io::stdout(),
        crossterm::event::DisableMouseCapture,
        crossterm::event::DisableBracketedPaste
    );
    disable_raw_mode().unwrap();
}

fn parse_input() -> String {
    let up = parse_bytes(b"\x1b[A");
    let paste = parse_bytes(b"\x1b[200~abcd\x1b[201~");
    format!("up {}\npaste {}\nresize 3", up.1, paste.0)
}

fn parse_mouse() -> String {
    let mouse = parse_bytes(b"\x1b[<0;3;2M");
    format!("mouse {} {} {}", mouse.3, mouse.4, mouse.5)
}

fn parse_bytes(raw: &[u8]) -> (i32, i32, String, i32, i32, i32) {
    if raw.windows(5).any(|w| w == b"[200~") {
        let start = raw.windows(5).position(|w| w == b"[200~").unwrap() + 5;
        let mut body = &raw[start..];
        if let Some(end) = body.windows(5).position(|w| w == b"[201~") {
            body = &body[..end];
            if body.last() == Some(&0x1b) {
                body = &body[..body.len() - 1];
            }
        }
        return (4, 0, String::from_utf8_lossy(body).into_owned(), 0, 0, 0);
    }
    if raw.first() != Some(&0x1b) {
        return (1, raw[0] as i32, String::new(), 0, 0, 0);
    }
    if let Some(at) = raw.windows(2).position(|w| w == b"[<") {
        let body = std::str::from_utf8(&raw[at + 2..raw.len() - 1]).unwrap_or("");
        let mut parts = body.split(';');
        let btn = parts.next().and_then(|s| s.parse().ok()).unwrap_or(0);
        let x = parts.next().and_then(|s| s.parse().ok()).unwrap_or(0);
        let y = parts.next().and_then(|s| s.parse().ok()).unwrap_or(0);
        return (2, 0, String::new(), x, y, btn);
    }
    if raw.windows(2).any(|w| w == b"[A") {
        return (1, 1001, String::new(), 0, 0, 0);
    }
    (1, 27, String::new(), 0, 0, 0)
}

fn drawbench() {
    let backend = TestBackend::new(40, 8);
    let mut terminal = Terminal::new(backend).unwrap();
    terminal.draw(|frame| {
        let _ = screen_vs();
        let rows = Layout::vertical([
            Constraint::Length(3),
            Constraint::Fill(1),
            Constraint::Length(1),
        ])
        .split(frame.area());
        frame.render_widget(Block::bordered().title("pulso"), rows[0]);
        frame.render_widget(
            Paragraph::new("Outputs   Inputs   Streams"),
            Block::bordered().inner(rows[0]),
        );
        let body = Block::bordered().inner(rows[1]);
        frame.render_widget(Block::bordered().title("spectrum"), rows[1]);
        frame.render_widget(
            Gauge::default().percent(42),
            Rect {
                x: body.x,
                y: body.y,
                width: body.width,
                height: 1,
            },
        );
        frame.render_widget(
            Paragraph::new("Jabra"),
            Rect {
                x: body.x,
                y: body.y + 1,
                width: body.width,
                height: 1,
            },
        );
        frame.render_widget(Paragraph::new("q quit"), rows[2]);
    }).unwrap();
    let start = Instant::now();
    for _ in 0..200 {
        terminal.draw(|frame| {
            let rows = Layout::vertical([
                Constraint::Length(3),
                Constraint::Fill(1),
                Constraint::Length(1),
            ])
            .split(frame.area());
            frame.render_widget(Block::bordered().title("pulso"), rows[0]);
            frame.render_widget(
                Paragraph::new("Outputs   Inputs   Streams"),
                Block::bordered().inner(rows[0]),
            );
            let body = Block::bordered().inner(rows[1]);
            frame.render_widget(Block::bordered().title("spectrum"), rows[1]);
            frame.render_widget(
                Gauge::default().percent(42),
                Rect {
                    x: body.x,
                    y: body.y,
                    width: body.width,
                    height: 1,
                },
            );
            frame.render_widget(
                Paragraph::new("Jabra"),
                Rect {
                    x: body.x,
                    y: body.y + 1,
                    width: body.width,
                    height: 1,
                },
            );
            frame.render_widget(Paragraph::new("q quit"), rows[2]);
        }).unwrap();
    }
    println!("ratatui_redraw_200_ns {}", start.elapsed().as_nanos());
}

fn bench() {
    let backend = TestBackend::new(40, 8);
    let mut terminal = Terminal::new(backend).unwrap();
    terminal
        .draw(|frame| {
            frame.render_widget(Paragraph::new("q quit"), frame.area());
        })
        .unwrap();
    let current = terminal.backend().buffer().clone();
    let start = Instant::now();
    let mut n = 0;
    for _ in 0..2000 {
        n += current.diff(&current).len();
    }
    let same_ms = start.elapsed().as_secs_f64() * 1000.0;
    let mut next = current.clone();
    next[(0, 7)].set_symbol("Q");
    let start = Instant::now();
    let mut cells = 0;
    for _ in 0..2000 {
        cells = current.diff(&next).len();
    }
    let one_ms = start.elapsed().as_secs_f64() * 1000.0;
    println!("ratatui_unchanged_ms {same_ms:.3}");
    println!("ratatui_unchanged_cells {n}");
    println!("ratatui_one_cell_ms {one_ms:.3}");
    println!("ratatui_one_cell_cells {cells}");
}

fn demo() -> String {
    draw_to(72, 22, |f| {
        f.render_widget(
            Block::bordered()
                .border_set(border::ROUNDED)
                .title("pulso"),
            f.area(),
        );
        f.render_widget(
            Tabs::new(["Outputs", "Inputs", "Streams"]).select(0),
            Rect::new(2, 1, 40, 1),
        );
        let mut list_state = ratatui::widgets::ListState::default();
        list_state.select(Some(0));
        f.render_stateful_widget(
            List::new([
                ListItem::new("Jabra"),
                ListItem::new("Speakers"),
                ListItem::new("HDMI"),
            ])
            .highlight_symbol(""),
            Rect::new(2, 3, 18, 6),
            &mut list_state,
        );
        let mut table_state = ratatui::widgets::TableState::default();
        table_state.select(Some(0));
        f.render_stateful_widget(
            Table::new(
                [
                    Row::new(vec![
                        Cell::from("Jabra"),
                        Cell::from("42%"),
                        Cell::from("on"),
                    ]),
                    Row::new(vec![Cell::from("Mic"), Cell::from("10%"), Cell::from("mute")]),
                    Row::new(vec![Cell::from("HDMI"), Cell::from("0%"), Cell::from("on")]),
                ],
                [
                    Constraint::Length(12),
                    Constraint::Length(6),
                    Constraint::Fill(1),
                ],
            ),
            Rect::new(22, 3, 30, 4),
            &mut table_state,
        );
        f.render_widget(
            Gauge::default().percent(42).use_unicode(true),
            Rect::new(22, 8, 28, 1),
        );
        f.render_widget(
            Sparkline::default().data([10u64, 40, 80, 30, 90, 20]),
            Rect::new(22, 10, 20, 1),
        );
        f.render_widget(
            BarChart::default()
                .data(&[("", 1u64), ("", 2), ("", 4), ("", 3)][..])
                .bar_width(1)
                .bar_gap(0)
                .max(4),
            Rect::new(22, 12, 16, 4),
        );
        let data = [
            (0.0, 10.0),
            (1.0, 30.0),
            (2.0, 80.0),
            (3.0, 40.0),
            (4.0, 60.0),
            (5.0, 20.0),
        ];
        f.render_widget(
            Chart::new(vec![Dataset::default().marker(Marker::Dot).data(&data)])
                .legend_position(None)
                .x_axis(Axis::default().bounds([0.0, 5.0]).labels(["0", "5"]))
                .y_axis(Axis::default().bounds([0.0, 100.0]).labels(["0", "100"])),
            Rect::new(42, 10, 26, 6),
        );
        let date = Date::from_calendar_date(2026, Month::December, 1).unwrap();
        let mut events = CalendarEventStore::default();
        events.add(
            Date::from_calendar_date(2026, Month::December, 24).unwrap(),
            Style::default(),
        );
        f.render_widget(
            Monthly::new(date, events).show_weekdays_header(Style::default()),
            Rect::new(2, 11, 21, 8),
        );
        f.render_widget(
            Paragraph::new("word wrap keeps the mixer readable").wrap(Wrap { trim: true }),
            Rect::new(42, 17, 26, 3),
        );
    })
}

fn main() {
    let mode = std::env::args().nth(1).unwrap_or_else(|| "screen".into());
    match mode.as_str() {
        "bench" => bench(),
        "drawbench" => drawbench(),
        "catalog" => catalog(),
        "demo" => print!("{}", demo()),
        "term" => term_mode(),
        _ => print!("{}", screen_vs()),
    }
}
