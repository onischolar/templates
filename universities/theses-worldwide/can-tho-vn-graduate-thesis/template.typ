#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let get(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{get(k)}else{""}
  let doctor=get("degree_type")=="doctor"
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{"LUẬN ÁN TIẾN SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let body-size=13pt
  let lead=body-size*.3784615
  let para-extra=0pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+para-extra,first-line-indent:1cm)
  set page(paper:"a4",margin:(left:3cm,right:2cm,top:2cm,bottom:2cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:3cm,right:2cm,top:2.5cm,bottom:2cm))
    centerline([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:14pt)
    centerline([ĐẠI HỌC CẦN THƠ],size:14pt)
    if get("faculty")!=""{centerline(upper(get("faculty")),size:14pt)}
    v(if inner{1.4fr}else{1.8fr})
    centerline(upper(student),size:14pt)
    if inner{centerline([#(if doctor{[MÃ SỐ NCS:]}else{[MÃ SỐ HV:]}) #private("student_id")],size:14pt)}
    v(1.1fr)
    centerline(upper(meta.title),size:20pt,lines:7pt)
    v(if inner{1.4fr}else{2fr})
    centerline(degree,size:14pt)
    if inner and get("specialization")!=""{centerline([CHUYÊN NGÀNH: #upper(get("specialization"))],size:14pt)}
    centerline([#(if doctor{[CHUYÊN NGÀNH]}else{[NGÀNH]}) #upper(get("major"))],size:14pt)
    centerline([MÃ SỐ #get("major_code")],size:14pt)
    if inner{
      v(1fr)
      centerline([NGƯỜI HƯỚNG DẪN],size:13pt)
      for ad in (private("supervisor"),private("supervisor2")).filter(x=>x!=""){centerline(upper(ad),size:13pt)}
    }
    v(if inner{.8fr}else{2.5fr})
    if get("year")!=""{centerline([NĂM #get("year")],size:14pt)}else{hide(centerline([NĂM],size:14pt))}
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signature(label,person)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:single)
    align(center,{strong(label);linebreak();emph[(ký tên)];v(1.7cm);person})
  })
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom,footer-descent:30%)
  if named and (has("approval") or get("defense_date")!=""){
    heading-title([CHẤP THUẬN CỦA HỘI ĐỒNG],outlined:false)
    if has("approval"){s("approval")}
    else{[#(if doctor{[Luận án]}else{[Luận văn]}) này, với tựa đề là “#meta.title”, do #(if doctor{[nghiên cứu sinh]}else{[học viên]}) #student thực hiện theo sự hướng dẫn của #private("supervisor")#(if private("supervisor2")!=""{[ và #private("supervisor2")]}). Ngày bảo vệ: #get("defense_date").]}
    v(8pt)
    let supervisors=(private("supervisor"),private("supervisor2")).filter(x=>x!="").join("; ")
    if doctor{
      grid(columns:(1fr,1fr),column-gutter:12pt,row-gutter:12pt,align:center+top,
        signature([Thư ký],get("secretary")),signature([Ủy viên],get("member1")),
        signature([Ủy viên],get("member2")),signature([Phản biện 3],get("reviewer3")),
        signature([Phản biện 2],get("reviewer2")),signature([Phản biện 1],get("reviewer1")),
        signature([Người hướng dẫn],supervisors),signature([Chủ tịch Hội đồng],get("chair")))
    }else if get("delegated_reviewer")!=""{
      signature([Thành viên đọc luận văn sau khi chỉnh sửa],get("delegated_reviewer"))
      grid(columns:(1fr,1fr),row-gutter:12pt,align:center+top,
        signature([Chủ tịch Hội đồng],get("chair")),signature([Thư ký],get("secretary")))
      signature([Người hướng dẫn],supervisors)
    }else{
      grid(columns:(1fr,1fr),column-gutter:12pt,row-gutter:12pt,align:center+top,
        signature([Thư ký],get("secretary")),signature([Ủy viên],get("member1")),
        signature([Phản biện 2],get("reviewer2")),signature([Phản biện 1],get("reviewer1")),
        signature([Người hướng dẫn],supervisors),signature([Chủ tịch Hội đồng],get("chair")))
    }
    fresh()
  }
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:false)
    s("acknowledgements")
    fresh()
  }
  if has("abstract") or meta.keywords_list.len()>0{
    heading-title([TÓM TẮT])
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    fresh()
  }
  if has("abstract-en") or meta.keywords_en_list.len()>0{
    set text(lang:"en")
    heading-title([ABSTRACT])
    s("abstract-en")
    if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
    fresh()
  }
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:false)
    s("declaration")
    v(lead)
    align(right,[Cần Thơ, #get("declaration_date")])
    grid(columns:(1fr,1fr),column-gutter:12pt,align:center+top,
      signature([Người hướng dẫn],private("supervisor")),
      signature([Tác giả thực hiện],student))
    fresh()
  }
  heading-title([MỤC LỤC],outlined:false)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    

    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let t=as-text(el.body)
      let appendix=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if appendix{[Phụ lục #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none and not intro(el.body) and not ending(el.body){e.prefix();h(4pt)}
      el.body
      box(width:1fr,repeat[.])
      e.page()
    }))
    outline(title:none,depth:3)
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
    if query(figure.where(kind:kind,outlined:true)).len()>0{
      fresh()
      heading-title(title,outlined:true)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,{
        e.prefix()
        [: ]
        e.body()
        box(width:1fr,repeat[.])
        e.page()
      }))
      outline(title:none,target:figure.where(kind:kind))
    }
  }
  list-floats(table,[DANH SÁCH BẢNG])
  list-floats(image,[DANH SÁCH HÌNH])
  abbrev()
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom,footer-descent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Chương #a.first():]}
    else if a.first()==0{numbering("1.1",..a.slice(1))}
    else{numbering("1.1",..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    align(if c.kind==table{left}else{center},text(size:12pt,weight:"regular",style:"normal",
      [#c.supplement #c.counter.display(c.numbering). #c.body]))
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Phương trình])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      if intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,
        centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[CHƯƠNG #counter(heading).at(h.location()).first()#linebreak()#upper(as-text(h.body))]},size:14pt,lines:lead))
    }
    show heading.where(level:2):h=>block(width:100%,inset:(left:1cm),above:6pt,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:3):h=>block(width:100%,inset:(left:1cm),above:6pt,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,inset:(left:1cm),above:6pt,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    s("body")
  }
  if has("bibliography"){
    fresh()
    heading-title([TÀI LIỆU THAM KHẢO])
    render-bib(s("bibliography"),size:13pt,leading:single,entry-spacing:single,hanging-indent:1cm)
  }
  if named and has("publications"){
    fresh()
    heading-title([DANH MỤC CÁC BÀI BÁO ĐÃ CÔNG BỐ],outlined:true)
    s("publications")
  }
  if has("appendix"){
    fresh()
    counter(page).update(1)
    set page(numbering:"1",number-align:center+bottom)
    {
      set heading(numbering:none)
      show heading:h=>context{
        let total=query(heading.where(level:1,numbering:"1.1")).len()
        block(width:100%,above:0pt,below:single,sticky:true,centerline(if total>1{[Phụ lục 1]}else{[Phụ lục]},size:14pt))
      }
      heading(level:1,outlined:true,[Phụ lục])
    }
    set par(leading:single,spacing:single)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:false)
    let apnum(n)=[PL#counter(heading).get().first().#n]
    set figure(numbering:apnum)
    set math.equation(numbering:n=>[(PL#counter(heading).get().first().#n)])
    show figure:set figure(outlined:false)
    show heading.where(level:1):head=>{
      let n=counter(heading).at(head.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,centerline(if n==1{head.body}else{[Phụ lục #n#linebreak()#head.body]},size:14pt))
    }
    s("appendix")
  }
  if named and not doctor and (has("committee_evidence") or has("revision_confirmation")){
    block(width:100%,above:6pt,below:6pt,[Minh chứng hội đồng và bản giải trình chỉnh sửa luận án dùng cho luận án tiến sĩ. Chọn loại luận án tiến sĩ khi phù hợp.])
  }
  if named and doctor{
    for (k,title) in (("committee_evidence",[MINH CHỨNG HỘI ĐỒNG]),("revision_confirmation",[BẢN GIẢI TRÌNH CHỈNH SỬA LUẬN ÁN]),("similarity_report",[XÁC NHẬN KIỂM TRA MỨC ĐỘ TRÙNG LẶP])){
      if has(k){fresh();heading-title(title,outlined:false);s(k)}
    }
  }
}

