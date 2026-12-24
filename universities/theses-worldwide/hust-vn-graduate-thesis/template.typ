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
  let lead=if doctor{9.4pt}else{3.45pt}
  let single=2pt
  let dbl=get("print_mode")=="double" and not doctor
  let p-margins=if doctor{(left:3cm,right:2cm,top:2.5cm,bottom:2.5cm)}else if dbl{(inside:3.5cm,outside:2.5cm,top:2cm,bottom:2cm)}else{(left:3.5cm,right:2.5cm,top:2cm,bottom:2cm)}
  let fresh()=pagebreak(weak:true)
  let as-text(t)=if t.has("text"){t.text}else if t.has("children"){t.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","INTRODUCTION")
  let special(h)=doctor and upper(as-text(h)) in ("MỞ ĐẦU","INTRODUCTION","KẾT LUẬN","KẾT LUẬN CHUNG","KẾT LUẬN VÀ KIẾN NGHỊ","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:13pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:p-margins,binding:left,numbering:none)
  show link:set text(fill:black)
  let cl(c,size:13pt,bold:false,lines:single)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let signatures(left-label,right-label,ls,rs)={
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    grid(columns:(1fr,1fr),align:center+top,column-gutter:8pt,
      strong(left-label),strong(right-label),
      block(width:100%,{v(2.5cm);for val in ls{cl(val,bold:true);v(1cm)}}),
      block(width:100%,{v(2.5cm);cl(rs,bold:true)}))
  }
  let cover(inner:false)={
    set page(margin:if doctor{(left:3cm,right:2cm,top:2.5cm,bottom:2.5cm)}else{(left:3.5cm,right:2.5cm,top:2cm,bottom:2.7cm)},
      background:if doctor{place(top+left,dx:1.65cm,dy:1.65cm,rect(width:17.7cm,height:26.4cm,stroke:1pt))}else{none})
    if doctor{
      cl([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:13pt)
      cl([ĐẠI HỌC BÁCH KHOA HÀ NỘI],size:14pt,bold:true)
      v(1.5fr)
      cl(upper(student),size:14pt,bold:true)
      v(1.25fr)
      cl(upper(meta.title),size:16pt,bold:true,lines:9pt)
      if inner{
        v(14pt)
        align(left,block(width:100%,inset:(left:1.3cm,right:1.3cm),{
          set par(first-line-indent:0pt,justify:false)
          grid(columns:(auto,1fr),align:left+top,column-gutter:6pt,[Ngành:],get("major"),[Mã số:],get("major_code"))
        }))
      }
      v(1fr)
      cl([LUẬN ÁN TIẾN SĨ #upper(if get("degree_field")!=""{get("degree_field")}else{get("major")})],size:14pt,bold:true)
      if inner{
        v(1fr)
        cl([NGƯỜI HƯỚNG DẪN KHOA HỌC:])
        let advisors=(private("supervisor"),private("supervisor2")).filter(x=>x!="")
        for (i,a) in advisors.enumerate(){cl(if advisors.len()>1{[#(i+1). #a]}else{a})}
      }
      v(1.65fr)
      cl([Hà Nội – #get("year")],size:14pt)
    }else{
      cl([ĐẠI HỌC BÁCH KHOA HÀ NỘI],size:15pt,bold:true)
      v(2.2fr)
      cl([LUẬN VĂN THẠC SĨ],size:25pt,bold:true)
      v(17pt)
      cl(meta.title,size:23pt,bold:true,lines:6pt)
      v(17pt)
      cl(upper(student),size:14pt,bold:true)
      if private("email")!=""{cl(private("email"))}
      v(9pt)
      cl([Ngành #get("major")],size:14pt,bold:true)
      v(1.7fr)
      {
        set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
        grid(columns:(auto,1fr,if inner{2.7cm}else{0pt}),align:left+top,column-gutter:7pt,row-gutter:12pt,
          strong[Giảng viên hướng dẫn:],
          block(width:100%,{private("supervisor");if private("supervisor2")!=""{parbreak();private("supervisor2")}}),
          if inner and named{align(center,{line(length:2.5cm,stroke:.5pt);text(size:10pt)[Chữ ký của GVHD]})}else{[]},
          strong[Trường/Viện/Khoa:],get("faculty"),[])
      }
      v(2.2fr)
      cl([HÀ NỘI, #get("month")/#get("year")],bold:true)
    }
  }
  cover()
  fresh()
  if not doctor and named and get("binding_spine")=="yes"{
    {
      set page(margin:2cm)
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      align(center+horizon,rotate(90deg,reflow:true,block(width:25cm,{
        set text(size:12pt,weight:"bold")
        align(center,[#upper(get("cohort")) – #upper(get("major")) – #upper(student) – #private("student_id")])
      })))
    }
    fresh()
  }
  cover(inner:true)
  fresh()
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:13pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    align(center,heading(level:1,outlined:outlined,t))
  }
  if doctor{counter(page).update(1)}
  set page(numbering:if doctor{"i"}else{none},number-align:center+bottom)
  if doctor{
    if named and has("declaration"){
      title([LỜI CAM ĐOAN],outlined:false)
      s("declaration")
      v(lead)
      align(right,[Hà Nội, #get("revision_date")])
      signatures([Người hướng dẫn khoa học],[TÁC GIẢ],(private("supervisor"),private("supervisor2")).filter(x=>x!=""),student)
      fresh()
    }
    if named and has("acknowledgements"){
      title([LỜI CẢM ƠN],outlined:false)
      s("acknowledgements")
      v(1cm)
      align(right,block(width:45%,{cl([TÁC GIẢ]);v(2cm);cl(student)}))
      fresh()
    }
  }else{
    if named and get("submission_stage")!="defense"{
      cl([CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM])
      cl([Độc lập – Tự do – Hạnh phúc],bold:true)
      v(18pt)
      cl([BẢN XÁC NHẬN CHỈNH SỬA LUẬN VĂN THẠC SĨ],size:18pt,bold:true)
      v(18pt)
      {
        set par(first-line-indent:0pt,justify:false)
        grid(columns:(auto,1fr),column-gutter:7pt,row-gutter:4pt,align:left+top,
          strong[Họ và tên tác giả luận văn:],student,strong[Đề tài luận văn:],meta.title,
          strong[Ngành:],get("major"),strong[Mã số SV:],private("student_id"))
      }
      v(14pt)
      [Tác giả, người hướng dẫn khoa học và hội đồng chấm luận văn xác nhận những nội dung chỉnh sửa theo biên bản #get("revision_date"):]
      parbreak()
      if get("revision_content")!=""{get("revision_content")}else{v(3cm)}
      align(right,get("revision_date"))
      signatures([Giáo viên hướng dẫn],[Tác giả luận văn],(private("supervisor"),private("supervisor2")).filter(x=>x!=""),student)
      cl([CHỦ TỊCH HỘI ĐỒNG],bold:true)
      v(2.5cm)
      cl(private("chair"))
      fresh()
    }
    if named and get("assignment_content")!=""{
      cl([ĐỀ TÀI LUẬN VĂN],bold:true)
      v(lead)
      get("assignment_content")
      v(2.5cm)
      align(right,block(width:45%,{
        cl([Giáo viên hướng dẫn])
        cl([(Ký và ghi rõ họ tên)],size:10pt)
        v(2cm)
        cl(private("supervisor"))
        if private("supervisor2")!=""{v(1cm);cl(private("supervisor2"))}
      }))
      fresh()
    }
    if dbl{pagebreak(to:"odd",weak:true)}
    if (named and has("acknowledgements")) or has("abstract") or has("abstract-en") or (named and has("declaration")){
      if named and has("acknowledgements"){cl([Lời cảm ơn],bold:true);v(lead);s("acknowledgements");v(18pt)}
      if has("abstract"){cl([Tóm tắt nội dung luận văn],bold:true);v(lead);s("abstract")}
      if has("abstract-en"){v(lead);cl([Abstract],bold:true);v(lead);{set text(lang:"en");s("abstract-en")}}
      if named and has("declaration"){v(lead);cl([Lời cam đoan],bold:true);v(lead);s("declaration")}
      if named{
        v(18pt)
        align(right,block(width:45%,{cl([HỌC VIÊN]);cl([(Ký và ghi rõ họ tên)],size:10pt);v(1.5cm);cl(student)}))
      }
      fresh()
    }
  }
  title([MỤC LỤC],outlined:false)
  {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:2pt,inset:(left:(e.level - 1)*6mm),{
      let el=e.element
      if el.numbering!=none and not special(el.body){e.prefix();h(5pt)}
      if e.level==1 and el.numbering!=none{upper(as-text(el.body))}else{el.body}
      box(width:1fr,repeat[.])
      e.page()
    }))
    outline(title:none,depth:3)
  }
  if has("abbreviations") or has("symbols"){
    fresh()
    title([DANH MỤC CÁC KÝ HIỆU VÀ CHỮ VIẾT TẮT],outlined:doctor)
    set par(first-line-indent:0pt)
    s("abbreviations")
    s("symbols")
  }
  context{
    let kinds=if doctor{(([DANH MỤC CÁC BẢNG],table),([DANH MỤC CÁC HÌNH VẼ VÀ ĐỒ THỊ],image))}else{(([DANH MỤC HÌNH VẼ],image),([DANH MỤC BẢNG BIỂU],table))}
    for (t,k) in kinds{
      if query(figure.where(kind:k,outlined:true)).len()>0{
        fresh()
        title(t,outlined:doctor)
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        outline(title:none,target:figure.where(kind:k))
      }
    }
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:if doctor{center+bottom}else{right+bottom},
    footer-descent:if doctor{40%}else{30%})
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{if doctor{[Chương #a.first().]}else{[CHƯƠNG #a.first().]}}
    else if a.len()>3 and not doctor{numbering("a)",a.last())}
    else if a.first()==0{numbering("1.1.",..a.slice(1))}
    else{numbering(if doctor{"1.1."}else{"1.1"},..a)}
  })
  let chnum(n)=[#counter(heading).get().first().#n]
  set figure(numbering:chnum,gap:lead)
  show figure.where(kind:table):set figure(supplement:[Bảng])
  show figure.where(kind:image):set figure(supplement:[Hình])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,text(size:12pt,style:"italic",[#c.supplement #c.counter.display(c.numbering) #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>if doctor{[(#counter(heading).get().first().#n)]}else{[PT #counter(heading).get().first().#n]},supplement:if doctor{[Phương trình]}else{[]})
  show math.equation.where(block:true):set math.equation(number-align:right)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      if doctor and intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,{
        let b=if special(h.body){upper(as-text(h.body))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]}
        if doctor and not special(h.body){align(left,text(size:14pt,weight:"bold",b))}else{cl(b,bold:true,lines:lead)}
      })
      if doctor and intro(h.body){
        set text(size:13pt,weight:"regular",style:"normal")
        set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:lead,spacing:lead)
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
      }
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      strong([#numbering(h.numbering,..counter(heading).at(h.location())) #box(width:1em) #h.body])
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,inset:(left:if doctor{0pt}else{1.5cm}),{
      set par(first-line-indent:0pt,justify:false)
      strong([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,inset:(left:if doctor{0pt}else{1.5cm}),{
      set par(first-line-indent:0pt,justify:false)
      emph([#numbering(h.numbering,..counter(heading).at(h.location())) #h.body])
    })
    s("body")
  }
  if named and has("publications"){
    fresh()
    title([DANH MỤC CÁC CÔNG TRÌNH ĐÃ CÔNG BỐ])
    s("publications")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([TÀI LIỆU THAM KHẢO])
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has("bibliography"){render-bib(s("bibliography"),size:13pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)}else{s("bib_manual")}
  }
  if has("appendix"){
    fresh()
    title([PHỤ LỤC])
    counter(heading).update(0)
    set heading(numbering:"A.1",outlined:false)
    let apnum(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:apnum)
    set math.equation(numbering:n=>if doctor{[(#numbering("A",counter(heading).get().first()).#n)]}else{[PT #numbering("A",counter(heading).get().first()).#n]})
    show heading.where(level:1):head=>{
      let n=counter(heading).at(head.location()).first()
      if n>1{fresh()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,cl([Phụ lục #numbering("A",n). #head.body],bold:true))
    }
    s("appendix")
  }
}
