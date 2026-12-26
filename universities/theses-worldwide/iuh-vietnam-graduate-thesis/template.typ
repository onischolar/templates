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
  let degree=if doctor{[LUẬN ÁN TIẾN SĨ]}else if project{[ĐỀ ÁN THẠC SĨ]}else{[LUẬN VĂN THẠC SĨ]}
  let body-size=if doctor and get("body_size")=="14"{14pt}else{13pt}
  let ratio=1.5
  let lead=body-size*(ratio*1.1487179 - 1.0)
  let para-extra=0pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN VÀ KHUYẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+para-extra,first-line-indent:0pt)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:3cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:3.5cm,right:2cm,top:3cm,bottom:3cm),numbering:none)
    centerline([BỘ CÔNG THƯƠNG],size:14pt,bold:false)
    centerline([TRƯỜNG ĐẠI HỌC CÔNG NGHIỆP THÀNH PHỐ HỒ CHÍ MINH],size:14pt)
    if not inner{
      v(10pt)
      // Insert legally authorized logo in slot:logo.
      if has("logo"){
        align(center,block(width:43mm,height:28mm,align(center+horizon,{
          show image:set image(width:43mm,height:28mm,fit:"contain",alt:"Industrial University of Ho Chi Minh City")
          set figure(numbering:none,outlined:false)
          show figure:f=>f.body
          s("logo")
        })))
      }else{v(28mm)}
    }
    v(1fr)
    centerline(upper(student),size:14pt)
    v(1.2fr)
    centerline(upper(meta.title),size:20pt,lines:6pt)
    v(.9fr)
    {
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      set text(size:14pt)
      grid(columns:(auto,auto,1fr),column-gutter:3pt,row-gutter:4pt,align:left+top,
        if inner{[Ngành]}else{[NGÀNH]},[:],if inner{get("major")}else{upper(get("major"))},
        if inner{[Mã ngành]}else{[MÃ NGÀNH]},[:],get("major_code"))
    }
    if inner and doctor{
      v(.5fr)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      [Hội đồng]
      parbreak()
      for member in private("committee").split("\n").filter(x=>x!=""){member;parbreak()}
      v(8pt)
      [NGƯỜI HƯỚNG DẪN:]
      parbreak()
      for (i,ad) in (private("supervisor"),private("supervisor2")).filter(x=>x!="").enumerate(){[#(i+1). #ad];parbreak()}
    }else{
      v(1.5fr)
      centerline(degree,size:14pt)
      v(1.5fr)
      centerline([THÀNH PHỐ HỒ CHÍ MINH#if get("year")!=""{[, NĂM #get("year")]}],size:14pt)
    }
  }
  cover()
  fresh()
  if doctor{
    cover(inner:true)
    fresh()
  }else{
    if named{
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      [Công trình được hoàn thành tại Trường Đại học Công nghiệp Thành phố Hồ Chí Minh.]
      parbreak()
      [Người hướng dẫn khoa học: #private("supervisor")]
      if private("supervisor2")!=""{parbreak();private("supervisor2")}
      v(lead)
      [#degree được bảo vệ tại Hội đồng đánh giá Trường Đại học Công nghiệp Thành phố Hồ Chí Minh #get("defense_date").]
      parbreak()
      [Thành phần Hội đồng đánh giá gồm:]
      parbreak()
      for (i,member) in private("committee").split("\n").filter(x=>x!="").enumerate(){[#(i+1). #member];parbreak()}
      v(lead)
      grid(columns:(1fr,1fr),align:center+top,column-gutter:20pt,block({
        strong[CHỦ TỊCH HỘI ĐỒNG]
        v(2cm)
        get("chair")
      }),block({
        strong[TRƯỞNG KHOA]
        v(2cm)
        get("dean")
      }))
      fresh()
    }else{cover(inner:true);fresh()}
  }
  if named and not doctor and has("assignment"){
    grid(columns:(1fr,1fr),align:center+top,column-gutter:10pt,
      [BỘ CÔNG THƯƠNG \ TRƯỜNG ĐẠI HỌC CÔNG NGHIỆP \ THÀNH PHỐ HỒ CHÍ MINH],
      [CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM \ Độc lập - Tự do - Hạnh phúc])
    v(lead)
    centerline(if project{[NHIỆM VỤ ĐỀ ÁN THẠC SĨ]}else{[NHIỆM VỤ LUẬN VĂN THẠC SĨ]},size:14pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    grid(columns:(1fr,1fr),align:left+top,column-gutter:10pt,
      [Họ tên học viên: #student],[MSHV: #get("student_id")],
      [Ngày tháng năm sinh: #get("birth_date")],[Nơi sinh: #get("birthplace")],
      [Ngành: #get("major")],[Mã ngành: #get("major_code")])
    strong[I. TÊN ĐỀ TÀI:]
    parbreak()
    meta.title
    parbreak()
    strong[NHIỆM VỤ VÀ NỘI DUNG:]
    parbreak()
    s("assignment")
    parbreak()
    [II. NGÀY GIAO NHIỆM VỤ: #get("assignment_date")]
    parbreak()
    [III. NGÀY HOÀN THÀNH NHIỆM VỤ: #get("completion_date")]
    parbreak()
    [IV. NGƯỜI HƯỚNG DẪN KHOA HỌC: #private("supervisor")]
    v(lead)
    align(right,[TP. Hồ Chí Minh, #get("declaration_date")])
    grid(columns:(1fr,1fr),align:center+top,[NGƯỜI HƯỚNG DẪN],[CHỦ NHIỆM BỘ MÔN ĐÀO TẠO])
    v(1.7cm)
    align(center,[TRƯỞNG KHOA/VIỆN])
    fresh()
  }
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    if get("declaration_date")!=""{centerline([TP. Hồ Chí Minh, #get("declaration_date")],size:13pt,bold:false)}
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom,footer-descent:30%)
  let declaration()=if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:true)
    s("declaration")
    v(lead)
    signer(if doctor{[Tác giả luận án]}else{[Học viên]},student)
    fresh()
  }
  let thanks()=if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:true)
    s("acknowledgements")
    fresh()
  }
  if doctor{declaration()}else{thanks()}
  if has("abstract"){
    heading-title(if doctor{[TÓM TẮT LUẬN ÁN TIẾN SĨ]}else if project{[TÓM TẮT ĐỀ ÁN THẠC SĨ]}else{[TÓM TẮT LUẬN VĂN THẠC SĨ]},outlined:true)
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    fresh()
  }
  if has("highlights"){heading-title([ĐIỂM MỚI CỦA LUẬN ÁN],outlined:true);s("highlights");fresh()}
  if has("abstract-en"){
    heading-title([ABSTRACT],outlined:true)
    {set text(lang:"en");s("abstract-en")}
    if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
    fresh()
  }
  if has("highlights-en"){heading-title([HIGHLIGHTS],outlined:true);s("highlights-en");fresh()}
  if doctor{thanks()}else{declaration()}
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      heading-title([DANH MỤC TỪ VIẾT TẮT],outlined:true)
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
      fresh()
    }
  }

  heading-title([MỤC LỤC],outlined:true)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let label=as-text(el.body)
      let ap=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if ap{[Phụ lục #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none and not intro(el.body) and not ending(el.body){
        e.prefix()
        h(4pt)
      }
      if e.level==1 and not ap and el.numbering!=none{upper(label)}else{el.body}
      if label!="Trang phụ bìa"{box(width:1fr,repeat[.]);e.page()}
    }))
    align(right,emph[Trang])
    outline(title:none,depth:3)
  }
  fresh()
  let list-floats(kind,title)=context{
    let entries=query(figure.where(kind:kind,outlined:true))
    if entries.len()>0{
      heading-title(title,outlined:true)
      set text(size:body-size)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let aps=query(heading.where(level:1)).filter(h=>as-text(h.body)=="PHỤ LỤC")
      for e in entries{
        let loc=e.location()
        let chapter=counter(heading).at(loc).first()
        let n=counter(figure.where(kind:kind)).at(loc).first()
        let app=aps.len()>0 and loc.page()>=aps.first().location().page()
        let num=if app{[PL#chapter.#n]}else{[#chapter.#n]}
        link(loc,block(width:100%,above:0pt,below:lead,{
          [#(if kind==table{[Bảng]}else{[Hình]}) #num. #e.caption.body]
          box(width:1fr,repeat[.])
          str(counter(page).at(loc).first())
        }))
      }
      fresh()
    }
  }
  list-floats(image,[DANH MỤC HÌNH ẢNH])
  list-floats(table,[DANH MỤC BẢNG BIỂU])
  abbrev()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom,footer-descent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()>3 and not doctor{[]}
    else if a.len()==1{[CHƯƠNG #a.first()]}
    else if a.first()==0{numbering("1.1.",..a.slice(1))}
    else{numbering("1.1.",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,text(size:body-size,weight:"regular",style:"normal",
      [#c.supplement #c.counter.display(c.numbering). #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:body-size)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Công thức])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    set par(spacing:lead+(lead+body-size)/2)
    show heading.where(level:1):h=>{
      fresh()
      if intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,
        centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[CHƯƠNG #counter(heading).at(h.location()).first() #upper(as-text(h.body))]},size:14pt,lines:lead))
    }
    show heading.where(level:2):h=>block(width:100%,above:lead+(lead+body-size)/2,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:3):h=>block(width:100%,above:lead+(lead+body-size)/2,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:lead+(lead+body-size)/2,below:lead,sticky:true,{
      set text(size:body-size,weight:"regular",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#(if doctor{numbering(h.numbering,..counter(heading).at(h.location()))}else{[]}) #h.body]
    })
    s("body")
  }
  let works()={
    if named and has("publications"){
      fresh()
      heading-title([DANH MỤC CÁC CÔNG TRÌNH CỦA TÁC GIẢ],outlined:true)
      s("publications")
    }
  }
  let reference-list()=if has("bibliography"){
    fresh()
    heading-title([TÀI LIỆU THAM KHẢO],outlined:true)
    render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1cm)

  }
  let appendices()=if has("appendix"){
    fresh()
    set page(numbering:"1",number-align:center+bottom)
    heading-title([PHỤ LỤC],outlined:true)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    let apnum(n)=[PL#counter(heading).get().first().#n]
    set figure(numbering:apnum)
    set math.equation(numbering:n=>[(PL#counter(heading).get().first().#n)])
    show heading.where(level:1):head=>{
      let n=counter(heading).at(head.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,centerline([PHỤ LỤC #n. #upper(as-text(head.body))],size:body-size))
    }
    s("appendix")
  }
  if doctor{reference-list();works()}else{works();reference-list()}
  appendices()
  if named and has("vita"){fresh();heading-title(if doctor{[LÝ LỊCH TRÍCH NGANG CỦA NGHIÊN CỨU SINH]}else{[LÝ LỊCH TRÍCH NGANG CỦA HỌC VIÊN]},outlined:true);s("vita")}
}
