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
  let degree=if doctor{"LUẬN ÁN TIẾN SĨ"}else if project{"ĐỀ ÁN TỐT NGHIỆP THẠC SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let field=get("degree_field")
  let body-size=if get("body_size")=="14"{14pt}else{13pt}
  let lead=if body-size==14pt{10.2pt}else{9.4pt}
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:1cm)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:if doctor{3.5cm}else{3cm},bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:2.6cm,right:2.1cm,top:2.4cm,bottom:2cm),
      background:place(top+left,dx:1.6cm,dy:1.5cm,rect(width:17.8cm,height:26.7cm,stroke:.7pt)))
    centerline([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:16pt,bold:false)
    centerline([TRƯỜNG ĐẠI HỌC SƯ PHẠM THÀNH PHỐ HỒ CHÍ MINH],size:16pt)
    v(4pt)
    align(center,line(length:8cm,stroke:.6pt))
    v(if inner{1fr}else{1.35fr})
    centerline(if doctor{upper(student)}else{student},size:20pt)
    v(if inner{.85fr}else{1.5fr})
    centerline(upper(meta.title),size:20pt,lines:7pt)
    if inner{
      v(.9fr)
      {
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        set text(size:16pt,weight:"bold")
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:5pt,
          [Ngành],[:],get("major"),
          [Mã số],[:],get("major_code"),
          ..if doctor and get("cohort")!=""{([Khóa],[:],get("cohort"))}else{()})
      }
    }
    v(1.1fr)
    centerline([#degree #upper(field)],size:16pt)
    if inner{
      v(.65fr)
      {
        set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
        set text(size:16pt,weight:"bold")
        align(right,block(width:88%,{
          align(right,[NGƯỜI HƯỚNG DẪN KHOA HỌC:])
          let advisors=(private("supervisor"),private("supervisor2")).filter(a=>a!="")
          for (i,a) in advisors.enumerate(){
            align(right,if advisors.len()>1{[#(i+1). #upper(a)]}else{upper(a)})
            parbreak()
          }
        }))
      }
    }
    v(if inner{1.3fr}else{2fr})
    centerline([Thành phố Hồ Chí Minh#if get("year")!=""{[ \- Năm #get("year")]}],size:16pt)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:body-size,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:if doctor{"i"}else{none},number-align:center+top,header-ascent:30%)
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN])
    s("declaration")
    v(lead)
    signer(if doctor{[Tác giả Luận án]}else{[Tác giả]},student)
    fresh()
  }
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN])
    s("acknowledgements")
    v(lead)
    align(right,block(width:55%,{
      centerline([Thành phố Hồ Chí Minh, #get("declaration_date")],size:13pt,bold:false)
      centerline([Tác giả],size:13pt,bold:false)
      v(2.3cm)
      centerline(student,size:13pt)
    }))
    fresh()
  }
  heading-title([MỤC LỤC])
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if doctor{[Trang phụ bìa];parbreak()}
    align(right,[Trang])
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let t=as-text(el.body)
      let appendix=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if appendix{[Phụ lục #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none and not intro(el.body) and not ending(el.body){e.prefix();h(4pt)}
      if e.level==1 and not appendix and el.numbering!=none{upper(t)}else{el.body}
      let front=t in ("LỜI CAM ĐOAN","LỜI CẢM ƠN","MỤC LỤC","DANH MỤC CÁC TỪ VIẾT TẮT","DANH MỤC CÁC BẢNG","DANH MỤC CÁC HÌNH","DANH MỤC CÁC BIỂU ĐỒ","DANH MỤC CÁC SƠ ĐỒ")
      if (doctor or not front) and t!="PHIẾU NHẬN XÉT CỦA NGƯỜI HƯỚNG DẪN KHOA HỌC"{
        box(width:1fr,repeat[.])
        if not doctor and (appendix or t=="PHỤ LỤC"){("PL"+str(counter(page).at(el.location()).first()))}
        else{e.page()}
      }
    }))
    outline(title:none,depth:4)
  }
  if has("abbreviations") or has("symbols"){
    fresh()
    heading-title([DANH MỤC CÁC TỪ VIẾT TẮT])
    s("abbreviations")
    if has("abbreviations") and has("symbols"){parbreak()}
    s("symbols")
  }
  context{
    if query(figure.where(kind:table,outlined:true)).len()>0{
      fresh()
      heading-title([DANH MỤC CÁC BẢNG])
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      align(right,[Trang])
      show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,{
        e.prefix()
        h(5pt)
        e.body()
        box(width:1fr,repeat[.])
        let ap=query(heading.where(level:1)).filter(h=>as-text(h.body)=="PHỤ LỤC")
        if not doctor and ap.len()>0 and e.element.location().page()>=ap.first().location().page(){"PL"+str(counter(page).at(e.element.location()).first())}else{e.page()}
      }))
      outline(title:none,target:figure.where(kind:table))
    }
  }
  if has("charts"){
    fresh()
    heading-title([DANH MỤC CÁC BIỂU ĐỒ])
    s("charts")
  }
  context{
    if query(figure.where(kind:image,outlined:true)).len()>0{
      fresh()
      heading-title([DANH MỤC CÁC HÌNH])
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      align(right,[Trang])
      show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,{
        e.prefix()
        h(5pt)
        e.body()
        box(width:1fr,repeat[.])
        let ap=query(heading.where(level:1)).filter(h=>as-text(h.body)=="PHỤ LỤC")
        if not doctor and ap.len()>0 and e.element.location().page()>=ap.first().location().page(){"PL"+str(counter(page).at(e.element.location()).first())}else{e.page()}
      }))
      outline(title:none,target:figure.where(kind:image))
    }
  }
  if has("diagrams"){
    fresh()
    heading-title([DANH MỤC CÁC SƠ ĐỒ])
    s("diagrams")
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+top,header-ascent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Chương #a.first().]}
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
    align(if c.kind==table{left}else{center},text(size:body-size,weight:"bold",style:"normal",
      [#c.supplement #c.counter.display(c.numbering). #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:body-size)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Phương trình])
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
        centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]},size:body-size,lines:lead))
      if intro(h.body){
        // Official doctoral abstracts are submitted separately; preserve filled abstract as opening text.
        set text(size:body-size,weight:"regular")
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
      }
    }
    show heading.where(level:2):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:3):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:lead,below:lead,sticky:true,{
      set text(size:body-size,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    context if (has("abstract") or has("abstract-en")) and not query(heading.where(level:1)).any(h=>intro(h.body)){
      if has("abstract"){s("abstract");parbreak()}
      if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
    }
    s("body")
  }
  if named and has("publications"){
    fresh()
    heading-title(if doctor{[DANH MỤC CÔNG TRÌNH KHOA HỌC ĐÃ CÔNG BỐ]}else{[DANH MỤC CÔNG TRÌNH CỦA TÁC GIẢ]},outlined:true)
    s("publications")
  }
  if has("bibliography"){
    fresh()
    heading-title([TÀI LIỆU THAM KHẢO],outlined:true)
    render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  if has("appendix"){
    fresh()
    if not doctor{counter(page).update(1)}
    set page(numbering:if doctor{"1"}else{none},number-align:center+top,header:if doctor{auto}else{context align(center,"PL"+str(counter(page).get().first()))})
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
  if not doctor and named and has("advisor_review"){
    fresh()
    counter(page).update(1)
    set page(numbering:"1",number-align:center+top,header:auto)
    grid(columns:(1fr,1fr),align:center+top,column-gutter:8pt,
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        align(center,[BỘ GIÁO DỤC VÀ ĐÀO TẠO#linebreak()#strong[TRƯỜNG ĐHSP TP.HCM]])
      }),
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        align(center,[CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM#linebreak()#strong[Độc lập – Tự do – Hạnh phúc]])
      }))
    v(lead)
    heading-title([PHIẾU NHẬN XÉT CỦA NGƯỜI HƯỚNG DẪN KHOA HỌC],outlined:true)
    {
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,
        [Họ và tên học viên:],student,[Tên đề tài:],meta.title,
        [Chuyên ngành:],get("major"),[Khóa học:],get("cohort"),
        [Người hướng dẫn:],private("supervisor"),[Cơ quan công tác:],get("advisor_affiliation"))
    }
    v(lead)
    centerline([Ý KIẾN NHẬN XÉT],size:body-size)
    s("advisor_review")
    v(lead)
    signer([NGƯỜI HƯỚNG DẪN],private("supervisor"))
  }
}
