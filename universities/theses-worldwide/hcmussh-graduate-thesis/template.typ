#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let get(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{get(k)}else{""}
  let doctor=get("degree_type")=="doctor"
  let project=get("degree_type")=="project"
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let student-en=if named and private("student_en")!=""{private("student_en")}else{student}
  let kind=if doctor{"LUẬN ÁN TIẾN SĨ"}else if project{"ĐỀ ÁN THẠC SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let fresh()=pagebreak(weak:true)
  let lead=9.4pt
  let single=1.95pt
  let as-text(t)=if t.has("text"){t.text}else if t.has("children"){t.children.map(as-text).join()}else{""}
  let special(h)=upper(as-text(h)) in ("MỞ ĐẦU","INTRODUCTION","KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:13pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:3.5cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let center-line(c,size:13pt,bold:false,lines:single)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover-header(en:false)={
    if en{
      center-line([VIET NAM NATIONAL UNIVERSITY, HO CHI MINH CITY],size:13pt)
      center-line([UNIVERSITY OF SOCIAL SCIENCES AND HUMANITIES],size:13pt,bold:true)
    }else{
      center-line([ĐẠI HỌC QUỐC GIA TP HỒ CHÍ MINH],size:13pt)
      center-line([TRƯỜNG ĐẠI HỌC KHOA HỌC XÃ HỘI VÀ NHÂN VĂN],size:13pt,bold:true)
      if not doctor{v(4pt);align(center,line(length:5cm,stroke:.5pt))}
    }
  }
  let outer(en:false,spine:false)={
    set page(
      width:if doctor{19cm}else{21cm},
      height:if doctor{27cm}else{29.7cm},
      margin:(left:if spine{4cm}else{2.5cm},right:2cm,top:2.5cm,bottom:2.5cm),
      background:if spine{
        place(top+left,dx:1.8cm,dy:1.5cm,rect(width:1.8cm,height:26.7cm,stroke:.5pt))
        place(top+left,dx:3.6cm,dy:1.5cm,rect(width:15.5cm,height:26.7cm,stroke:.5pt))
      }else{none},
    )
    if spine{
      place(top+left,dx:-1.3cm,dy:0pt,rotate(90deg,reflow:true,block(width:24.5cm,{
        set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
        set text(size:11pt,weight:"bold")
        [#upper(student) #h(1fr) #upper(get("major")) #h(1fr) #upper(get("faculty"))]
      })))
    }
    cover-header(en:en)
    v(1.1fr)
    center-line(upper(if en{student-en}else{student}),size:14pt,bold:not doctor)
    v(1fr)
    center-line(upper(if en{get("title_en")}else{meta.title}),size:16pt,bold:true,lines:4pt)
    v(1fr)
    center-line(if en{[DOCTORAL THESIS#if get("major_en")!=""{[ IN #upper(get("major_en"))]}]}else{[#kind #upper(get("major"))]},size:14pt,bold:true)
    v(1.5fr)
    center-line(if en{[Ho Chi Minh City – #get("year")]}else{[TP HỒ CHÍ MINH – #get("year")]},size:12pt,bold:not doctor)
  }
  outer(spine:not doctor and get("binding_cover")=="spine" and named)
  fresh()
  if doctor{
    outer(en:true)
    fresh()
  }
  {
    set page(width:if doctor{19cm}else{21cm},height:if doctor{27cm}else{29.7cm},margin:(left:2.5cm,right:2cm,top:2.5cm,bottom:2.5cm))
    cover-header()
    v(1fr)
    center-line(upper(student),size:14pt,bold:true)
    v(1fr)
    center-line(upper(meta.title),size:16pt,bold:true,lines:4pt)
    v(1fr)
    {
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      grid(columns:(auto,1fr),column-gutter:7pt,align:left+top,
        if doctor{[Ngành:]}else{[Chuyên ngành:]},get("major"),[Mã số:],get("major_code"))
    }
    v(15pt)
    center-line(if doctor{[#kind #upper(get("major"))]}else{kind},size:14pt,bold:true)
    v(1fr)
    {
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      if doctor{
        [Người hướng dẫn khoa học: #private("supervisor")]
        if private("supervisor2")!=""{parbreak();private("supervisor2")}
        v(12pt)
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:6pt,
          [Người phản biện độc lập:],[1.],private("independent1"),[],[2.],private("independent2"))
        v(10pt)
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:6pt,
          [Người phản biện:],[1.],private("reviewer1"),[],[2.],private("reviewer2"),[],[3.],private("reviewer3"))
      }else{
        align(right,block(width:65%,align(left,{
          [NGƯỜI HƯỚNG DẪN KHOA HỌC:]
          parbreak()
          grid(columns:(auto,1fr),align:left+top,column-gutter:5pt,
            [1.],private("supervisor"),[2.],private("supervisor2"))
        })))
      }
    }
    v(1fr)
    center-line([TP HỒ CHÍ MINH – #get("year")],size:12pt,bold:not doctor)
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"i",number-align:center+top)
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let declaration()={
    title([LỜI CAM ĐOAN])
    s("declaration")
    v(2cm)
    align(right,block(width:45%,{
      center-line(if doctor{[Nghiên cứu sinh]}else{[Học viên]},bold:true)
      center-line([(Ký và ghi rõ họ tên)])
      v(1.5cm)
      center-line(student)
    }))
  }
  let thanks()={title([LỜI CẢM ƠN]);s("acknowledgements")}
  if doctor{
    if has("general-information"){title([THÔNG TIN CHUNG]);s("general-information");fresh()}
    if named and has("acknowledgements"){thanks();fresh()}
    if named and has("declaration"){declaration();fresh()}
  }else{
    if named and has("declaration"){declaration();fresh()}
    if named and has("acknowledgements"){thanks();fresh()}
  }
  if has("abstract"){
    title([TÓM TẮT])
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    fresh()
  }
  if has("abstract-en"){
    title([ABSTRACT])
    {set text(lang:"en");s("abstract-en")}
    if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
    fresh()
  }
  title([MỤC LỤC],outlined:false)
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*6mm),{
      let el=e.element
      if el.numbering!=none and not special(el.body){e.prefix();h(5pt)}
      if e.level==1 and el.numbering!=none{upper(as-text(el.body))}else{el.body}
      box(width:1fr,repeat[.])
      e.page()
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
    title([DANH MỤC TỪ VIẾT TẮT])
    set par(first-line-indent:0pt)
    s("abbreviations")
    s("symbols")
  }
  if has("glossary"){fresh();title([BẢNG CHÚ THÍCH THUẬT NGỮ]);s("glossary")}
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+top)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Chương #a.first()]}else if a.first()==0{numbering("1.1.",..a.slice(1))}else{numbering("1.1.",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,[#c.supplement #c.counter.display(c.numbering): #c.body])
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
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
      block(width:100%,above:0pt,below:lead,sticky:true,{
        if not special(h.body){center-line(numbering(h.numbering,..counter(heading).at(h.location())),size:14pt,bold:true,lines:lead)}
        center-line(upper(as-text(h.body)),size:14pt,bold:true,lines:lead)
      })
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      strong([#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))])
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      strong([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      emph([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    s("body")
  }
  let publications()={
    title([DANH MỤC CÔNG TRÌNH CÔNG BỐ CỦA TÁC GIẢ])
    s("publications")
  }
  if not doctor and named and has("publications"){fresh();publications()}
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([TÀI LIỆU THAM KHẢO])
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has("bibliography"){render-bib(s("bibliography"),size:13pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
  if doctor and named and has("publications"){fresh();publications()}
  if has("appendix"){
    fresh()
    title([PHỤ LỤC])
    counter(heading).update(0)
    set heading(numbering:"A.1",outlined:false)
    let apnum(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:apnum)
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
