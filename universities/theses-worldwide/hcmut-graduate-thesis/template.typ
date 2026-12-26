#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let get(k) = if meta.at(k, default: none) == none { "" } else { str(meta.at(k)) }
  let doctor = get("degree_type") == "doctor"
  let project = get("degree_type") == "project"
  let named = not meta.is_blind
  let private(k) = if named { get(k) } else { "" }
  let student = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let kind = if doctor { "LUẬN ÁN TIẾN SĨ" } else if project { "ĐỀ ÁN TỐT NGHIỆP" } else { "LUẬN VĂN THẠC SĨ" }
  let fresh() = pagebreak(weak: true)
  let lead = 9.4pt
  let single = 1.95pt
  let as-text(t) = if t.has("text") { t.text } else if t.has("children") { t.children.map(as-text).join() } else { "" }
  let bp = if doctor { 2.5cm } else { 3cm }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "vi", region: "VN", size: 13pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: if doctor { lead + 10pt } else { lead }, first-line-indent: if doctor { 0pt } else { (amount: 1cm, all: true) })
  set page(paper: "a4", margin: (left: if doctor { 3cm } else { 3.5cm }, right: 2cm, top: bp, bottom: bp), numbering: none)
  show link: set text(fill: black)
  let cent(c, size: 13pt, bold: false, lines: single) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(first-line-indent: 0pt, justify: false, leading: lines, spacing: lines)
    align(center, text(size: size, weight: if bold { "bold" } else { "regular" }, c))
  })
  let outer() = {
    set page(margin: (left: 3cm, right: 2cm, top: 2.5cm, bottom: 2.5cm))
    cent([ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH], size: if doctor { 14pt } else { 12pt })
    cent([TRƯỜNG ĐẠI HỌC BÁCH KHOA], size: if doctor { 14pt } else { 13pt }, bold: true)
    if not doctor { v(4pt); align(center, line(length: 4cm, stroke: .5pt)) }
    v(1fr)
    cent(upper(student), size: if doctor { 14pt } else { 16pt }, bold: not doctor)
    v(1fr)
    cent(upper(meta.title), size: if doctor { 16pt } else { 20pt }, bold: true, lines: 4pt)
    if not doctor {
      v(12pt)
      align(center, grid(columns: (auto, 1fr), align: left + top, column-gutter: 6pt,
        text(16pt, [Chuyên ngành:]), text(16pt, get("specialty")),
        text(16pt, [Mã ngành:]), text(16pt, get("specialty_code"))))
    }
    v(1fr)
    cent(kind, size: if doctor { 14pt } else { 20pt }, bold: not doctor)
    v(1fr)
    cent(if doctor { [TP. HỒ CHÍ MINH#if get("year")!=""{[ \- NĂM #get("year")]}] } else { [Thành phố Hồ Chí Minh#if get("month")!=""{[, tháng #get("month")]}#if get("year")!=""{if get("month")==""{[, năm #get("year")]}else{[ năm #get("year")]}}] }, size: if doctor { 14pt } else { 13pt })
  }
  outer()
  fresh()
  if doctor {
    cent([ĐẠI HỌC QUỐC GIA TP. HCM], size: 14pt)
    cent([TRƯỜNG ĐẠI HỌC BÁCH KHOA], size: 14pt, bold: true)
    v(1fr)
    cent(upper(student), size: 14pt)
    v(1fr)
    cent(upper(meta.title), size: 16pt, bold: true, lines: 4pt)
    v(1fr)
    {
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
      grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt,
        [Chuyên ngành:], get("specialty"), [Mã số chuyên ngành:], get("specialty_code"))
      v(15pt)
      grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt,
        [Phản biện độc lập 1:], private("independent1"), [Phản biện độc lập 2:], private("independent2"))
      v(15pt)
      grid(columns: (auto, 1fr), align: left+top, column-gutter: 8pt,
        [Phản biện 1:], private("reviewer1"), [Phản biện 2:], private("reviewer2"), [Phản biện 3:], private("reviewer3"))
      v(15pt)
      [NGƯỜI HƯỚNG DẪN:]
      parbreak()
      [1. #private("supervisor")]
      parbreak()
      [2. #private("supervisor2")]
    }
    v(1fr)
  } else { outer() }
  fresh()
  let folio(style) = context align(center, text(size: 13pt, counter(page).display(style)))
  counter(page).update(if doctor {1} else {2})
  set page(numbering: if doctor {"i"} else {"1"}, header: if doctor {none} else {folio("1")}, footer: if doctor {folio("i")} else {none}, footer-descent:15.4mm,header-ascent:12mm)
  let title(t, outlined: false) = {
    set heading(numbering: none)
    show heading: set block(above: 0pt, below: lead, sticky: true)
    show heading: set text(size: 14pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false)
    align(center, heading(level: 1, outlined: outlined, t))
  }
  let declaration() = {
    title([LỜI CAM ĐOAN])
    if named and has("declaration") { s("declaration") }
    v(20pt)
    if named {
      [Tác giả #if doctor{[luận án]}else{lower(kind)}]
      v(1.6cm)
      line(length: 6cm, stroke: .5pt)
      [Chữ ký]
      parbreak()
      student
    }
  }
  let abstracts() = {
    title(if doctor { [TÓM TẮT LUẬN ÁN] } else { [TÓM TẮT #kind] })
    s("abstract")
    if meta.keywords_list.len() > 0 { parbreak(); [#strong[Từ khóa:] #meta.keywords_list.join(", ")] }
    if has("abstract-en") or meta.keywords_en_list.len() > 0 {
      if doctor { fresh() } else { v(lead) }
      title([ABSTRACT])
      { set text(lang: "en"); s("abstract-en") }
      if meta.keywords_en_list.len() > 0 { parbreak(); [#strong[Keywords:] #meta.keywords_en_list.join(", ")] }
    }
  }
  if doctor {
    declaration()
    fresh()
    abstracts()
    fresh()
    if named and has("acknowledgements") {
      title([LỜI CÁM ƠN])
      s("acknowledgements")
      fresh()
    }
  } else {
    {
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
      cent([CÔNG TRÌNH ĐƯỢC HOÀN THÀNH TẠI], bold: true)
      cent([TRƯỜNG ĐẠI HỌC BÁCH KHOA – ĐHQG-HCM], bold: true)
      v(18pt)
      for (label,k) in (([Cán bộ hướng dẫn khoa học:],"supervisor"),([Cán bộ chấm nhận xét 1:],"reviewer1"),([Cán bộ chấm nhận xét 2:],"reviewer2")) {
        block(width: 100%, {
          [#label #private(k)]
          if k == "supervisor" and private("supervisor2") != "" { parbreak(); private("supervisor2") }
          v(4pt)
          line(length: 100%, stroke: .5pt)
          cent(emph[(Ghi rõ họ, tên, học hàm, học vị và chữ ký)], size: 11pt)
        })
        v(14pt)
      }
      [#kind được bảo vệ tại Trường Đại học Bách Khoa – ĐHQG-HCM #private("defense_date").]
      v(14pt)
      [Thành phần Hội đồng đánh giá #lower(kind) gồm:]
      parbreak()
      emph[(Ghi rõ họ, tên, học hàm, học vị của Hội đồng chấm bảo vệ)]
      let committee = private("committee").split("\n").filter(x=>x!="")
      for i in range(calc.max(5,committee.len())) {
        parbreak()
        [#(i+1). #committee.at(i,default:"")]
      }
      v(14pt)
      [Xác nhận của Chủ tịch Hội đồng đánh giá và Trưởng khoa quản lý ngành sau khi đã được sửa chữa (nếu có).]
      v(20pt)
      grid(columns: (1fr,1fr), align: center, strong[CHỦ TỊCH HỘI ĐỒNG], strong[TRƯỞNG KHOA])
      v(1.5cm)
    }
    fresh()
    // Current Form 5, effective 26 August 2026. Data remains unasserted unless provided.
    {
      set page(margin:(left:2.4cm,right:1.5cm,top:2.5cm,bottom:2.5cm))
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
      align(right, block({strong[BIỂU MẪU 5];parbreak();text(size:9pt,emph[(Áp dụng từ ngày 26/8/2026)])}))
      grid(columns: (0.44fr, 0.56fr), align: center + top, column-gutter: 8pt,
        block({ cent([ĐẠI HỌC QUỐC GIA], size: 13pt); cent([THÀNH PHỐ HỒ CHÍ MINH], size: 13pt); cent([TRƯỜNG ĐẠI HỌC BÁCH KHOA], size: 13pt, bold: true) }),
        block({ cent([CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM], size: 12pt, bold: true); cent([Độc lập - Tự do - Hạnh phúc], size: 13pt, bold: true) }))
      v(16pt)
      title([NHIỆM VỤ #kind])
      grid(columns: (0.56fr, 0.44fr), align: left + top, column-gutter: 8pt, row-gutter: 8pt,
        [Họ và tên học viên: #student], [Mã số học viên: #private("student_id")],
        [Ngày, tháng, năm sinh: #private("birth_date")], [Nơi sinh: #private("birthplace")],
        [Ngành: #get("specialty")], [Mã ngành: #get("specialty_code")])
      v(14pt)
      [#strong[I. TÊN ĐỀ TÀI:] #meta.title]
      v(12pt)
      strong[II. NHIỆM VỤ VÀ NỘI DUNG:]
      parbreak()
      if named { s("assignment") }
      v(18pt)
      [#strong[III. THỜI GIAN THỰC HIỆN ĐỀ TÀI:] #private("assignment_period")]
      v(12pt)
      [#strong[IV. NGÀY HOÀN THÀNH NHIỆM VỤ:] #private("completion_date")]
      v(12pt)
      [#strong[V. CÁN BỘ HƯỚNG DẪN:] #private("supervisor")]
      if private("supervisor2") != "" { parbreak(); private("supervisor2") }
      v(18pt)
      align(right, private("assignment_signature_date"))
      v(14pt)
      grid(columns:(1fr,1fr),align:center,
        block({strong[CÁN BỘ HƯỚNG DẪN];parbreak();emph[(Ký và ghi rõ họ tên)]}),
        block({strong[TRƯỞNG KHOA];parbreak();emph[(Ký và ghi rõ họ tên)]}))
    }
    fresh()
    if named and has("acknowledgements") { title([LỜI CÁM ƠN]); s("acknowledgements"); fresh() }
    abstracts()
    fresh()
    declaration()
    fresh()
  }
  title([MỤC LỤC])
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*8mm),{
      let el=e.element
      if el.numbering!=none{e.prefix();h(if e.level==1{18pt}else{5pt})}
      if e.level==1{upper(as-text(el.body))}else{el.body}
      box(width:1fr,repeat[.])
      e.page()
    }))
    outline(title: none, depth: 4)
  }
  context {
    for (t,k) in (([DANH MỤC CÁC HÌNH ẢNH],image),([DANH MỤC BẢNG BIỂU],table)) {
      if query(figure.where(kind:k,outlined:true)).len() > 0 {
        fresh()
        title(t, outlined: true)
        set par(first-line-indent:0pt, leading:single, spacing:single,justify:false)
        outline(title:none,target:figure.where(kind:k))
      }
    }
  }
  if has("abbreviations") or has("symbols") {
    fresh()
    title([DANH MỤC CÁC TỪ VIẾT TẮT], outlined:true)
    set par(first-line-indent:0pt)
    s("abbreviations")
    s("symbols")
  }
  fresh()
  if doctor {counter(page).update(1)}
  set page(numbering:"1",header:if doctor{none}else{folio("1")},footer:if doctor{folio("1")}else{none},footer-descent:15.4mm,header-ascent:12mm)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[CHƯƠNG #a.first()]}else{numbering("1.1",..a)}
  })
  let chapter-num(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chapter-num,gap:single)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:single,below:single,inset:(bottom:if c.kind==table{4pt}else{0pt}),sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    align(center,[#c.supplement #c.counter.display(c.numbering) #c.body])
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Phương trình])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:if doctor{24pt+single}else{lead},below:if doctor{24pt+lead}else{lead},sticky:true,{
        set par(first-line-indent:0pt,justify:false,leading:single)
        set text(size:14pt,weight:"bold")
        grid(columns:(auto,1fr),align:left+top,column-gutter:18pt,
          numbering(h.numbering,..counter(heading).at(h.location())),upper(as-text(h.body)))
      })
    }
    show heading.where(level:2):h=>block(width:100%,above:6pt+single,below:12pt+lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:single)
      strong([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    show heading.where(level:3):h=>block(width:100%,above:6pt+single,below:12pt+lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:single)
      strong(emph([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]))
    })
    show heading.where(level:4):h=>block(width:100%,above:6pt+single,below:12pt+lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:single)
      emph([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    s("body")
  }
  if doctor and named and has("publications") {
    fresh()
    title([DANH MỤC CÔNG TRÌNH ĐÃ CÔNG BỐ],outlined:true)
    s("publications")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([TÀI LIỆU THAM KHẢO],outlined:true)
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has("bibliography"){render-bib(s("bibliography"),size:13pt,leading:single,entry-spacing:single,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    fresh()
    title([PHỤ LỤC],outlined:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",outlined:false)
    let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,strong([Phụ lục #numbering("A",n). #h.body]))
    }
    s("appendix")
  }
  if not doctor and named {
    fresh()
    title([PHẦN LÝ LỊCH TRÍCH NGANG], outlined:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    [Họ và tên: #student]
    parbreak()
    [Ngày, tháng, năm sinh: #private("birth_date")]
    parbreak()
    [Nơi sinh: #private("birthplace")]
    parbreak()
    [Địa chỉ liên lạc: #private("address")]
    v(12pt)
    strong[QUÁ TRÌNH ĐÀO TẠO]
    parbreak()
    s("education")
    v(12pt)
    strong[QUÁ TRÌNH CÔNG TÁC]
    parbreak()
    s("employment")
  }
}
