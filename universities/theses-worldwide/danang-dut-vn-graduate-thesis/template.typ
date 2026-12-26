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
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{[LUẬN ÁN TIẾN SĨ #upper(get("degree_field"))]}else{[LUẬN VĂN THẠC SĨ]}
  let body-size=if doctor and get("body_size")=="14"{14pt}else{13pt}
  let lead=body-size*(if doctor{.7230769}else{.3784615})
  let para-extra=0pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+para-extra,first-line-indent:if doctor{12.7mm}else{1cm})
  set page(paper:"a4",margin:(left:if doctor{3.5cm}else{3cm},right:2cm,top:if doctor{3.5cm}else{2.5cm},bottom:if doctor{3cm}else{2.5cm}),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:3.2cm,right:2.8cm,top:2.7cm,bottom:2.5cm),
      background:place(top+left,dx:2.5cm,dy:2cm,rect(width:16cm,height:25.6cm,stroke:.8pt)))
    if inner and not doctor{
      set heading(numbering:none)
      show heading:h=>centerline([ĐẠI HỌC ĐÀ NẴNG],size:14pt)
      heading(level:1,outlined:true,[Trang phụ bìa])
    }else{centerline([ĐẠI HỌC ĐÀ NẴNG],size:14pt)}
    centerline([TRƯỜNG ĐẠI HỌC BÁCH KHOA],size:14pt)
    if not doctor{centerline([-----------------------------],size:12pt)}
    v(if inner{1.3fr}else{1.7fr})
    centerline(upper(student),size:16pt)
    v(1.3fr)
    centerline(upper(meta.title),size:18pt,lines:6pt)
    if inner{
      v(.7fr)
      align(center,block(width:80%,{
        set text(size:14pt,weight:"regular")
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:4pt,row-gutter:5pt,
          [Chuyên ngành],[:],get("major"),
          [Mã số],[:],get("major_code"))
      }))
    }
    v(if inner{.9fr}else{2.6fr})
    centerline(degree,size:16pt)
    if not doctor and not inner{centerline(upper(get("degree_field")),size:14pt)}
    if inner{
      v(.7fr)
      align(right,block(width:75%,align(left,{
        set text(size:14pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
        [NGƯỜI HƯỚNG DẪN KHOA HỌC:]
        parbreak()
        for (i,ad) in (private("supervisor"),private("supervisor2")).filter(x=>x!="").enumerate(){
          [#(i+1). #ad]
          parbreak()
        }
      })))
    }
    v(if inner{1.4fr}else{2.5fr})
    centerline([Đà Nẵng#if get("year")!=""{[ – Năm #get("year")]}],size:14pt,bold:false)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:if doctor{16pt}else{14pt},weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    centerline([Đà Nẵng, #get("declaration_date")],size:13pt,bold:false)
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:none)
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:true)
    s("declaration")
    v(lead)
    signer(if doctor{[Tác giả Luận án]}else{[Tác giả]},student)
    fresh()
  }
  if doctor{counter(page).update(1)}
  set page(numbering:if doctor{"i"}else{none},number-align:center+top,header-ascent:30%)
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:true)
    s("acknowledgements")
    fresh()
  }
  heading-title([MỤC LỤC],outlined:not doctor)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    

    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let t=as-text(el.body)
      let appendix=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if appendix{[Phụ lục #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none and not intro(el.body) and not ending(el.body){e.prefix();h(4pt)}
      if e.level==1 and not appendix and el.numbering!=none{upper(t)}else{el.body}
      if doctor or not (t in ("Trang phụ bìa","LỜI CAM ĐOAN","LỜI CẢM ƠN","MỤC LỤC","TRANG TÓM TẮT THÔNG TIN TIẾNG ANH","DANH MỤC TỪ VIẾT TẮT","DANH MỤC CÁC BẢNG","DANH MỤC CÁC HÌNH")){box(width:1fr,repeat[.]);e.page()}
    }))
    outline(title:none,depth:3)
  }
  if not doctor and (has("abstract") or has("abstract-en") or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0){
    fresh()
    heading-title([TRANG TÓM TẮT THÔNG TIN TIẾNG ANH],outlined:true)
    block(width:100%,stroke:.5pt,inset:6pt,breakable:true,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:2.5pt,spacing:3pt,justify:true)
      centerline(upper(meta.title),size:13pt,lines:3pt)
      if named{
        centerline([Học viên: #student #h(8pt) Chuyên ngành: #get("major")],size:11pt,bold:false)
        centerline([Mã số: #private("student_id") #h(8pt) Khóa: #private("cohort") #h(8pt) Trường Đại học Bách khoa - ĐHĐN],size:11pt,bold:false)
      }
      v(6pt)
      if has("abstract"){[#strong[Tóm tắt -] #s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#strong[Từ khóa -] #meta.keywords_list.join("; ")];parbreak()}
      if has("abstract-en") or meta.keywords_en_list.len()>0{
        v(10pt)
        if get("title_en")!=""{centerline(upper(get("title_en")),size:13pt,lines:3pt)}
        set text(lang:"en")
        [#strong[Abstract -] #s("abstract-en")]
        if meta.keywords_en_list.len()>0{parbreak();[#strong[Key words -] #meta.keywords_en_list.join("; ")]}
      }
    })
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      fresh()
      heading-title([DANH MỤC TỪ VIẾT TẮT],outlined:true)
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
    }
  }
  let list-floats(kind,title)=context{
    let entries=query(figure.where(kind:kind,outlined:true))
    if entries.len()>0{
      fresh()
      heading-title(title,outlined:true)
      set text(size:body-size)
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      let aps=query(heading.where(level:1)).filter(h=>as-text(h.body)=="PHỤ LỤC")
      let rows=entries.map(e=>{
        let loc=e.location()
        let chapter=counter(heading).at(loc).first()
        let n=counter(figure.where(kind:kind)).at(loc).first()
        let app=aps.len()>0 and loc.page()>=aps.first().location().page()
        let num=if app{[PL#chapter.#n]}else{[#chapter.#n]}
        (link(loc,num),link(loc,e.caption.body),link(loc,str(counter(page).at(loc).first())))
      }).flatten()
      table(columns:(auto,1fr,auto),stroke:.5pt,inset:4pt,align:(center,left+top,center),
        table.header([#strong[Số hiệu]],if kind==table{strong[Tên bảng]}else{strong[Tên hình vẽ]},[#strong[Trang]]),
        ..rows)
    }
  }
  abbrev()
  list-floats(table,[DANH MỤC CÁC BẢNG])
  list-floats(image,[DANH MỤC CÁC HÌNH])
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+top,header-ascent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{if doctor{[CHƯƠNG #a.first():]}else{[CHƯƠNG #a.first() –]}}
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
    align(center,text(size:body-size,weight:"bold",style:"normal",
      [#c.supplement #c.counter.display(c.numbering). #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:body-size)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Công thức])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      if intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,
        if doctor{align(left,text(size:16pt,weight:"bold",if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]}))}else{centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[CHƯƠNG #counter(heading).at(h.location()).first()#linebreak()#upper(as-text(h.body))]},size:14pt,lines:lead)})
      if doctor and intro(h.body){
        // Official thesis summaries are submitted separately; preserve filled abstract as opening text.
        set text(size:body-size,weight:"regular")
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
        if meta.keywords_list.len()>0{[#strong[Từ khóa:] #meta.keywords_list.join(", ")];parbreak()}
        if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join(", ")];parbreak()}
      }
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:if doctor{14pt}else{body-size},weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:if doctor{14pt}else{body-size},weight:"bold",style:if doctor{"italic"}else{"normal"})
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:if doctor{14pt}else{body-size},weight:if doctor{"regular"}else{"bold"},style:if doctor{"normal"}else{"italic"})
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    context if doctor and (has("abstract") or has("abstract-en") or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0) and not query(heading.where(level:1)).any(h=>intro(h.body)){
      if has("abstract"){s("abstract");parbreak()}
      if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
      if meta.keywords_list.len()>0{[#strong[Từ khóa:] #meta.keywords_list.join(", ")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join(", ")];parbreak()}
    }
    s("body")
  }
  let works()={
    if named and has("publications"){
      fresh()
      heading-title([DANH MỤC CÁC CÔNG TRÌNH KHOA HỌC ĐÃ CÔNG BỐ],outlined:true)
      s("publications")
    }
  }
  if not doctor{works()}
  if has("bibliography"){
    fresh()
    heading-title([DANH MỤC TÀI LIỆU THAM KHẢO],outlined:true)
    render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1cm)
  }
  if doctor{works()}
  if has("appendix"){
    fresh()
    set page(numbering:"1",number-align:center+top)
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
  if named and not doctor{
    for (k,title) in (("assignment_decision",[QUYẾT ĐỊNH GIAO ĐỀ TÀI]),("committee_evidence",[KẾT LUẬN CỦA HỘI ĐỒNG]),("review_comments",[NHẬN XÉT CỦA CÁC PHẢN BIỆN])){
      if has(k){fresh();heading-title(title);s(k)}
    }
  }
}

