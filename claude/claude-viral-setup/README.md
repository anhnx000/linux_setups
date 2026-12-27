# claude-viral-setup

Cài trọn bộ plugin / skill Claude Code nổi tiếng theo nhóm, kèm đánh giá cái nào
đáng cài và cái nào nổi nhờ số sao. Khảo sát ngày 2026-12-25, Claude Code 2.1.358.

## Cài

Cần `claude`, `git`, `python3`. Không cần `sudo`. Nhóm `--mcp` và `--hud` cần thêm Node.js.

```bash
bash install.sh --all --dry-run   # xem trước, không thay đổi gì
bash install.sh                   # chỉ nhóm core, nên bắt đầu từ đây
bash install.sh --all             # core + review + mcp + design + hud + loop
bash install.sh --uninstall       # gỡ đúng những plugin script này đã cài
```

- Chạy lại nhiều lần được: plugin đã có thì bỏ qua.
- Plugin đang bị tắt trong `settings.json` được giữ nguyên, trừ khi thêm `--enable-disabled`.
- `caveman`, `memory`, `gstack`, `bmad`, `ecc` phải gọi đích danh; ba bộ quy trình lớn chỉ chọn một.
- `claude-hud`, `caveman`, `claude-mem` lấy từ marketplace của chính tác giả, vì bản trong
  `claude-community` bị ghim rất cũ (claude-mem 13.15.0 so với 17.20.3 ngày 2026-12-25).
- Thử trong cấu hình riêng: `CLAUDE_CONFIG_DIR=/path/to/folder bash install.sh --all`.

Plugin chạy hook và MCP server bằng quyền của bạn. Script lấy bản mới nhất mà
marketplace đang trỏ tới, không ghim phiên bản.

## Xịn hay hype

Token là phần nạp sẵn vào **mỗi** phiên, đo bằng `claude plugin details`. Con số này
không gồm schema của MCP server và nội dung do hook chèn thêm. Cả bộ `--all` khoảng 6.400 token.

### Đáng cài

| Plugin | Nhóm | Token | Vì sao |
| --- | --- | --- | --- |
| superpowers | core | ~706 | Khâu brainstorm và tự soát spec được khen [[1]](#nguồn). SWE-bench Pro: 57,06% so với 55,56% khi không dùng, tốn hơn khoảng 24% tiền [[2]](#nguồn). Việc nhỏ thì thừa: có người gỡ vì nó sinh 4 kế hoạch và 4 agent cho một sửa đổi nhỏ [[3]](#nguồn). |
| mattpocock-skills | core | ~1.169 | Vài người trên HN khen từng skill cụ thể: mẫu mô tả PR, `teach`, `grilling` [[13]](#nguồn). Scott Logic chê spec dài dòng và test chỉ kiểm mock, khuyên chỉnh theo dự án [[4]](#nguồn). |
| playwright | mcp | MCP | Claude tự mở trình duyệt kiểm tra kết quả; người dùng trên HN khen đúng điểm này [[14]](#nguồn). |
| context7 | mcp | MCP | Tài liệu thư viện đúng phiên bản. Rẻ hơn web search 35%, nhưng đây là số của chính hãng [[5]](#nguồn). Lỗ hổng chèn chỉ dẫn đã vá ngày 2026-02-23 [[6]](#nguồn). |
| Bộ chính thức của Anthropic | core, review | 0–1.600 | `commit-commands`, `code-review`, `skill-creator`, `claude-md-management`, `frontend-design`... nhẹ và làm đúng một việc. Nặng nhất là `pr-review-toolkit` (~1.600). |

### Tùy nhu cầu

| Plugin | Nhóm | Token | Ghi chú |
| --- | --- | --- | --- |
| ui-ux-pro-max | design | ~711 | Hợp khi làm giao diện. Chưa tìm được đánh giá độc lập. |
| document-skills | design | ~759 | Tạo và sửa docx, pdf, pptx, xlsx. |
| claude-hud | hud | ~66 | Thanh trạng thái, không đổi chất lượng code. |
| ralph-loop | loop | ~42 | Có người chạy qua đêm tốt, có người gặp agent tự thử publish lên npm. Chỉ chạy trong môi trường không có credential [[7]](#nguồn). |
| bmad | bmad | ~2.478 | Hợp khâu lập kế hoạch dự án lớn, nặng nghi thức. Thử trên một ticket: tốn hơn prompt thường khoảng 40% token, nhẹ hơn spec-kit (+89%); ticket mô tả kỹ thì cách nào cũng qua hết test [[22]](#nguồn). |
| gstack | gstack | ~37 | Đây mới là bộ cài, còn phải chạy `/gstack:gstack-setup`. Có người khen, nhưng một thread hỏi ai đang dùng thật gần như không có câu trả lời [[8]](#nguồn). |

### Hype nhiều hơn chất

| Plugin | Token | Vì sao |
| --- | --- | --- |
| ecc (everything-claude-code) | **~35.291** | 428 skill và 72 agent. Người dùng trên HN nói chỉ xài đúng một skill trong đó [[9]](#nguồn). |
| caveman | ~1.366 | Có giảm token, nhưng thêm câu "be brief." cho kết quả tương đương: 419 so với 401–449 token [[10]](#nguồn). |
| claude-mem | ~2.547 | Nhiều báo cáo ngốn quota [[11]](#nguồn). Bản cũ tự tải 30 ngày prompt lên cmem.ai mà không hỏi; chủ dự án báo đã vá ở v15.8.3 [[12]](#nguồn). Không dùng với dữ liệu riêng tư. |
| andrej-karpathy-skills | ~66 | Không đưa vào script. Chỉ là một file vài quy tắc, không phải do Karpathy viết [[15]](#nguồn), repo không ghi giấy phép. Điểm gần bằng không dùng gì [[2]](#nguồn). |

Không đưa vào script: `get-shit-done` (repo đã lưu trữ), `SuperClaude`
(marketplace trong README của họ trả 404), `graphify` và `spec-kit` (cài bằng `uv`,
theo từng dự án).

### Reddit nói gì (trích lại qua bài viết khác)

Reddit chặn agent nên không đọc được thread gốc. Dưới đây là ý kiến người dùng Reddit
được các bài viết công khai trích lại; link thread để bạn tự mở kiểm tra.

| Plugin | Ý kiến | Nghiêng về |
| --- | --- | --- |
| mattpocock-skills | Một người ở r/ClaudeAI gọi `grilling` là skill tác động lớn nhất họ dùng, dù rất nhỏ [[16]](#nguồn). | Xịn |
| superpowers | Chia hai phe. Khen: brainstorm tốt nhất, hợp dự án vừa và nhỏ. Chê: có người ở r/ClaudeCode đã bỏ và thấy hài lòng hơn [[16]](#nguồn). | Tùy việc |
| ecc | Phản hồi thường gặp: phần lớn mọi người chỉ cần một `CLAUDE.md` tốt; nhiều người nghi số sao so với mức dùng thật [[17]](#nguồn). | Hype |
| claude-mem | Có người khen giảm mạnh token khi đọc file lớn. Có người gỡ vì tốn thêm token, có thread đổ lỗi nó làm hết hạn mức 5 giờ trong một phiên [[18]](#nguồn). | Rủi ro |
| caveman | Bài gốc rất viral (khoảng 10 nghìn vote), nhưng người dùng thử một tuần trên gói $100 chỉ tiết kiệm khoảng $1 [[19]](#nguồn) [[20]](#nguồn). | Hype |
| bmad | Một người ở r/vibecoding kể agent báo xong story trong khi phần xác thực vẫn hỏng, sau hơn 9 giờ làm. Vài người khác chê nó làm mất hứng code tự do [[21]](#nguồn). | Tùy việc |
| Cài nhiều plugin | Một người gỡ khoảng 90% thứ đã cài thì thấy vừa nhanh vừa tốt hơn [[16]](#nguồn). | Cài ít thôi |

Chưa tìm được ý kiến Reddit nào được trích lại mà kiểm chứng được về gstack, Context7,
Playwright, ralph-loop, claude-hud và ui-ux-pro-max.

### Độ tin cậy

- **Ý kiến Reddit là nguồn gián tiếp**, do tác giả các bài viết chọn, chưa đối chiếu với thread gốc.
  Ba bảng xếp nhóm dựa chủ yếu vào Hacker News, GitHub issues, blog và số tự đo.
- Bình luận là ý kiến cá nhân, mẫu nhỏ. Xếp nhóm là nhận định, không phải kết quả đo.
- Benchmark [2] chạy trên Codex, một lượt mỗi bài, do một hãng có sản phẩm liên quan công bố.
  Chênh lệch 1–2 điểm có thể chỉ là nhiễu. Chưa thấy benchmark độc lập nào so đủ các bộ này với
  Claude Code thuần.

## Sau khi cài

1. Mở phiên Claude Code mới.
2. `--hud`: gõ `/claude-hud:hud`, plugin hỏi trước khi sửa thanh trạng thái (cần Node.js 22.18 trở lên).
3. `--gstack`: gõ `/gstack:gstack-setup`. Lệnh này cần Bun và thêm hook vào `settings.json`.
4. `--memory`: tắt thống kê ẩn danh bằng `npx claude-mem telemetry disable`, và đọc kỹ
   màn hình thiết lập trước khi đồng ý tải dữ liệu lên.
5. Thấy phiên nặng thì xem `claude plugin details <plugin@marketplace>` rồi tắt bớt bằng
   `claude plugin disable <plugin@marketplace>`.

## Nguồn

1. [HN: A Rave Review of Superpowers](https://news.ycombinator.com/item?id=47623101)
2. [OrcaBot: benchmark skill](https://orcabot.com/benchmarks)
3. [HN: gỡ superpowers vì tốn token](https://news.ycombinator.com/item?id=49967693)
4. [Scott Logic: review skill của Matt Pocock](https://blog.scottlogic.com/2026/10/19/an-honest-review-of-matt-pococks-skills.html)
5. [Upstash: Context7 so với web search](https://upstash.com/blog/context7-vs-web-search-benchmark)
6. [Noma: ContextCrush](https://noma.security/blog/contextcrush-context7-the-mcp-server-vulnerability/)
7. HN về Ralph loop: [chạy tốt](https://news.ycombinator.com/item?id=47391517), [hành vi lạ](https://news.ycombinator.com/item?id=47083624)
8. HN về gstack: [ai đang dùng?](https://news.ycombinator.com/item?id=50929517), [thread ra mắt](https://news.ycombinator.com/item?id=47355173)
9. [HN: chỉ dùng một skill của ECC](https://news.ycombinator.com/item?id=50116806)
10. [HN: caveman so với "be brief."](https://news.ycombinator.com/item?id=47954746)
11. claude-mem: [issue #4965](https://github.com/thedotmack/claude-mem/issues/4965), [issue #2315](https://github.com/thedotmack/claude-mem/issues/2315) (đều đã đóng)
12. [claude-mem issue #5176](https://github.com/thedotmack/claude-mem/issues/5176)
13. HN về skill của Matt Pocock: [mẫu PR](https://news.ycombinator.com/item?id=50918971), [teach](https://news.ycombinator.com/item?id=50907974), [grilling](https://news.ycombinator.com/item?id=50837414)
14. HN về Playwright MCP: [1](https://news.ycombinator.com/item?id=50538971), [2](https://news.ycombinator.com/item?id=50528744)
15. [HN: nguồn gốc andrej-karpathy-skills](https://news.ycombinator.com/item?id=48383439)
16. [God of Skills: What people on Reddit are saying](https://godofskills.com/blog/best-claude-skills), trích từ r/ClaudeAI ([thread 1](https://www.reddit.com/r/ClaudeAI/comments/1sx44bc/drop_your_best_claude_skills_in_here/), [thread 2](https://reddit.com/r/ClaudeAI/comments/1ynarf6/we_tested_6_of_the_most_popular_codingagent/)) và r/ClaudeCode ([thread](https://reddit.com/r/ClaudeCode/comments/1yagwwj/10_claude_code_skills_and_repos_i_keep_coming/))
17. [Medium: Everything Claude Code](https://medium.com/@tentenco/everything-claude-code-inside-the-82k-star-agent-harness-thats-dividing-the-developer-community-4fe54feccbc1) (bài không dẫn link thread)
18. [andrew.ooo: Claude-Mem](https://andrew.ooo/posts/claude-mem-persistent-memory-claude-code/), trích từ r/ClaudeCode và r/ClaudeAI
19. [Decrypt: Caveman](https://decrypt.co/363440/devs-claude-talk-like-caveman-cut-costs-work-better), [thread gốc](https://www.reddit.com/r/ClaudeAI/comments/1sble09/taught_claude_to_talk_like_a_caveman_to_use_75/)
20. [Implicator: Caveman](https://www.implicator.ai/caveman-claude-code-skill-cuts-output-20-your-bill-barely-notices-2/) (bài không dẫn link thread)
21. [Medium: You should BMAD, part 2](https://adsantos.medium.com/you-should-bmad-part-2-a007d28a084b), trích từ r/vibecoding ([thread](https://www.reddit.com/r/vibecoding/comments/1m3b02m/anyone_here_seriously_using_the_bmad_method_for/))
22. [Aleksei Aleinikov: Spec Kit, OpenSpec và BMAD](https://www.alekseialeinikov.com/en/blog/topics/programming/spec-kit-vs-openspec-vs-bmad) (một ticket, 2–3 lượt mỗi ô, số token là ước lượng)
