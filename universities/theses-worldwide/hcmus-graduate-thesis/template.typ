#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[])
  let get(k) = if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named = not meta.is_blind
  let private(k) = if named{get(k)}else{""}
  let doctor = get("degree_type")=="doctor"
  let project = get("degree_type")=="project"
  let student = if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let student-en = if named and private("student_en")!=""{private("student_en")}else{student}
  let degree = if doctor{"LUẬN ÁN TIẾN SĨ"}else if project{"ĐỒ ÁN THẠC SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let kind = if doctor{"LUẬN ÁN"}else if project{"ĐỒ ÁN"}else{"LUẬN VĂN"}
  let fresh()=pagebreak(weak:true)
  let lead=9.4pt
  let single=1.95pt
  let as-text(t)=if t.has("text"){t.text}else if t.has("children"){t.children.map(as-text).join()}else{""}
  let special(h)=upper(as-text(h)) in ("MỞ ĐẦU","INTRODUCTION","KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:13pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(top:3.5cm,bottom:3cm,left:3.5cm,right:2cm),numbering:none)
  show link:set text(fill:black)
  let center-line(c,size:13pt,bold:false,lines:single)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(en:false)={
    set page(margin:(top:2.6cm,bottom:2.7cm,left:3.5cm,right:2cm))
    if en{
      center-line([VIET NAM NATIONAL UNIVERSITY - HO CHI MINH CITY],size:14pt,bold:true)
      center-line([UNIVERSITY OF SCIENCE],size:14pt,bold:true)
    }else{
      center-line([ĐẠI HỌC QUỐC GIA TP. HCM],size:14pt)
      center-line([TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN],size:14pt,bold:true)
    }
    v(1fr)
    center-line(upper(if en{student-en}else{student}),size:14pt,bold:true)
    v(1fr)
    center-line(upper(if en{get("title_en")}else{meta.title}),size:16pt,bold:true,lines:4pt)
    v(1fr)
    center-line(if en{[Doctoral Thesis]}else{degree},size:14pt,bold:true)
    v(1.6fr)
    center-line(if en{[Ho Chi Minh City#if get("year")!=""{[ – Year #get("year")]}]}else{[TP. Hồ Chí Minh#if get("year")!=""{[ – Năm #get("year")]}]},size:12pt,bold:en)
  }
  cover()
  fresh()
  if doctor{
    cover(en:true)
    fresh()
  }
  {
    set page(margin:(top:2.6cm,bottom:2.7cm,left:3.5cm,right:2cm))
    center-line([ĐẠI HỌC QUỐC GIA TP. HCM],size:13pt)
    center-line([TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN],size:13pt,bold:true)
    v(1fr)
    center-line(student,size:14pt,bold:true)
    v(1fr)
    center-line(upper(meta.title),size:16pt,bold:true,lines:4pt)
    v(1fr)
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,
      [Ngành:],get("major"),[Mã số ngành:],get("major_code"))
    if doctor{
      v(20pt)
      grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,row-gutter:3pt,
        [Phản biện 1:],private("reviewer1"),[Phản biện 2:],private("reviewer2"),[Phản biện 3:],private("reviewer3"),
        [Phản biện độc lập 1:],private("independent1"),[Phản biện độc lập 2:],private("independent2"))
    }
    v(1fr)
    [NGƯỜI HƯỚNG DẪN KHOA HỌC]
    parbreak()
    if named{
      if doctor{
        [1. #private("supervisor")]
        parbreak()
        [2. #private("supervisor2")]
      }else{
        [HDC: #private("supervisor")]
        if private("supervisor2")!=""{parbreak();[HDP: #private("supervisor2")]}
      }
    }
    v(1fr)
    center-line([TP. Hồ Chí Minh#if get("year")!=""{[ – Năm #get("year")]}],size:12pt,bold:doctor)
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    align(center,heading(level:1,outlined:outlined,t))
  }
  if named and has("declaration"){
    title([LỜI CAM ĐOAN])
    s("declaration")
    v(2cm)
    if doctor{
      grid(columns:(1fr,1fr),align:center+top,
        block({strong[Xác nhận của tập thể GVHD];parbreak();[(Ký tên, ghi họ tên)]}),
        block({strong[Nghiên cứu sinh];parbreak();[(Ký tên, ghi họ tên)]}))
    }else{
      align(right,block(width:45%,{
        center-line([Học viên cao học],bold:true)
        center-line([(Ký tên, ghi họ tên)])
        v(1.5cm)
        center-line(student)
      }))
    }
    fresh()
  }
  if named and has("acknowledgements"){
    title([LỜI CẢM ƠN])
    s("acknowledgements")
    fresh()
  }
  let information(en:false)={
    title(if en{if project{[PROJECT INFORMATION]}else{[THESIS INFORMATION]}}else{[TRANG THÔNG TIN #kind]})
    {
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      if en{
        grid(columns:(auto,1fr),align:left+top,column-gutter:6pt,row-gutter:3pt,
          [Thesis title:],get("title_en"),
          [Speciality:],get("major_en"),
          [Code:],get("major_code"),
          if doctor{[Name of PhD Student:]}else{[Name of Master Student:]},student-en,
          [Academic year:],get("academic_year"),
          [Supervisor:],if private("supervisor_en")!=""{private("supervisor_en")}else{private("supervisor")},
          [At:], [VNUHCM – University of Science])
      }else{
        grid(columns:(auto,1fr),align:left+top,column-gutter:6pt,row-gutter:3pt,
          [Tên đề tài #lower(kind):],meta.title,
          [Ngành:],get("major"),
          [Mã số ngành:],get("major_code"),
          if doctor{[Họ tên nghiên cứu sinh:]}else{[Họ tên học viên cao học:]},student,
          [Khóa đào tạo:],get("academic_year"),
          [Người hướng dẫn khoa học:],block({private("supervisor");if private("supervisor2")!=""{parbreak();private("supervisor2")}}),
          [Cơ sở đào tạo:], [Trường Đại học Khoa học Tự nhiên, ĐHQG-HCM])
      }
    }
    v(lead)
    strong(if en{[1. SUMMARY:]}else{[1. TÓM TẮT NỘI DUNG #kind:]})
    parbreak()
    if en{set text(lang:"en");s("abstract-en")}else{s("abstract")}
    if not en and meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    if en and meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
    v(lead)
    strong(if en{[2. NOVELTY OF THESIS:]}else{[2. NHỮNG KẾT QUẢ MỚI CỦA #kind:]})
    parbreak()
    s(if en{"novelty-en"}else{"novelty"})
    v(lead)
    strong(if en{[3. APPLICATIONS/ APPLICABILITY/ PERSPECTIVE]}else{[3. CÁC ỨNG DỤNG/ KHẢ NĂNG ỨNG DỤNG TRONG THỰC TIỄN HAY NHỮNG VẤN ĐỀ CẦN TIẾP TỤC NGHIÊN CỨU]})
    parbreak()
    s(if en{"applications-en"}else{"applications"})
  }
  if doctor{
    information()
    fresh()
    information(en:true)
    fresh()
  }
  title([MỤC LỤC],outlined:false)
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*6mm),{
      let el=e.element
      if el.numbering!=none and not special(el.body){e.prefix();h(5pt)}
      if e.level==1 and el.numbering!=none{upper(as-text(el.body))}else{el.body}
      if doctor or upper(as-text(el.body))!="PHỤ LỤC" {
        box(width:1fr,repeat[.])
        e.page()
      }
    }))
    outline(title:none,depth:4)
  }
  context{
    for (t,k) in (([DANH MỤC CÁC HÌNH, BIỂU ĐỒ],image),([DANH MỤC CÁC BẢNG SỐ LIỆU],table)){
      if query(figure.where(kind:k,outlined:true)).len()>0{
        fresh()
        title(t)
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        outline(title:none,target:figure.where(kind:k))
      }
    }
  }
  if has("abbreviations") or has("symbols"){
    fresh()
    title([DANH MỤC CÁC TỪ VIẾT TẮT])
    set par(first-line-indent:0pt)
    s("abbreviations")
    s("symbols")
  }
  if has("glossary"){
    fresh()
    title([BẢNG CHÚ THÍCH THUẬT NGỮ])
    s("glossary")
  }
  if not doctor{
    fresh()
    information()
    fresh()
    information(en:true)
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Chương #a.first().]}else if a.first()==0{numbering("1.1.",..a.slice(1))}else{numbering("1.1.",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    align(center,[#c.supplement #c.counter.display(c.numbering): #c.body])
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Phương trình])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      if upper(as-text(h.body)) in ("MỞ ĐẦU","INTRODUCTION"){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,
        center-line(if special(h.body){upper(as-text(h.body))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]},size:14pt,bold:true,lines:lead))
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      strong([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      strong(emph([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]))
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      emph([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([TÀI LIỆU THAM KHẢO])
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has("bibliography"){render-bib(s("bibliography"),size:13pt,leading:lead,entry-spacing:lead,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if named and has("publications"){
    fresh()
    title(if doctor{[DANH MỤC CÁC BÀI BÁO/ CÔNG TRÌNH KHOA HỌC]}else{[DANH MỤC CÔNG TRÌNH KHOA HỌC CỦA HVCH]})
    s("publications")
  }
  if has("appendix"){
    fresh()
    set page(numbering:if doctor{"1"}else{none})
    title([PHỤ LỤC])
    counter(heading).update(0)
    set heading(numbering:"A.1",outlined:false)
    let appnum(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appnum,outlined:doctor)
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,center-line([Phụ lục #numbering("A",n). #h.body],bold:true))
    }
    s("appendix")
  }
}
