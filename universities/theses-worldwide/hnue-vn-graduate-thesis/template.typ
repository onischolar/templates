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
  let final=get("submission_stage")=="final"
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{"LUẬN ÁN TIẾN SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let field=get("degree_field")
  let body-size=if not doctor and get("body_size")=="14"{14pt}else{13pt}
  let lead=if body-size==14pt{10.2pt}else{9.4pt}
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:1.27cm)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:if doctor{2.97cm}else{3.5cm},bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    let border=if doctor{1.5pt}else{.7pt}
    set page(margin:(left:2.8cm,right:2.2cm,top:3.2cm,bottom:3.2cm),
      background:place(top+left,dx:2.2cm,dy:2.1cm,rect(width:16.9cm,height:25.4cm,stroke:border)))
    centerline([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:14pt)
    centerline([TRƯỜNG ĐẠI HỌC SƯ PHẠM HÀ NỘI],size:14pt)
    v(if inner{1fr}else{1.4fr})
    centerline(upper(student),size:15pt)
    v(if inner{.9fr}else{1.35fr})
    centerline(upper(meta.title),size:if doctor{17pt}else{22pt},lines:7pt)
    if inner{
      v(.9fr)
      if doctor{
        centerline([Chuyên ngành: #get("major")],size:14pt)
        centerline([Mã số: #get("major_code")],size:14pt)
      }else{
        {
          set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
          grid(columns:(auto,auto,1fr),align:left+top,column-gutter:5pt,
            [Chuyên ngành],[:],get("major"),
            [Mã số],[:],get("major_code"))
        }
      }
    }
    v(1fr)
    if doctor{centerline([#degree #upper(field)],size:19pt)}
    else{
      block(width:100%,{
        set par(justify:false,first-line-indent:0pt,leading:4pt)
        align(left,[#degree: #upper(field)])
      })
    }
    if inner{
      v(.6fr)
      {
        set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
        let advisors=(private("supervisor"),private("supervisor2")).filter(x=>x!="")
        align(center,block(width:85%,grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,
          if doctor{strong[Người hướng dẫn khoa học:]}else{[Người hướng dẫn khoa học:]},
          block(width:100%,for (i,a) in advisors.enumerate(){
            if advisors.len()>1{[#(i+1). #a]}else{a}
            parbreak()
          }))))
      }
    }
    v(if inner{1.4fr}else{2fr})
    centerline(if doctor{[HÀ NỘI#if get("year")!=""{[ \- #get("year")]}]}else{[HÀ NỘI#if get("year")!=""{[, NĂM #get("year")]}]},size:15pt)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:false)={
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
      centerline([Hà Nội, #get("declaration_date")],size:13pt,bold:false)
      centerline([Tác giả],size:13pt,bold:false)
      v(2.3cm)
      centerline(student,size:13pt)
    }))
    fresh()
  }
  heading-title([MỤC LỤC])
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(right,[Trang])
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*4mm),{
      let el=e.element
      let t=as-text(el.body)
      let appendix=el.numbering=="1.1" and e.level==1
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if appendix{[Phụ lục #counter(heading).at(el.location()).first().];h(4pt)}
      else if el.numbering!=none and not intro(el.body) and not ending(el.body){e.prefix();h(4pt)}
      if e.level==1 and not appendix{upper(t)}else{el.body}
      box(width:1fr,repeat[.])
      if doctor and (appendix or t=="PHỤ LỤC"){(str(counter(page).at(el.location()).first())+".PL")}else{e.page()}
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
        if doctor and ap.len()>0 and e.element.location().page()>=ap.first().location().page(){str(counter(page).at(e.element.location()).first())+".PL"}else{e.page()}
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
        if doctor and ap.len()>0 and e.element.location().page()>=ap.first().location().page(){str(counter(page).at(e.element.location()).first())+".PL"}else{e.page()}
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
  set page(numbering:"1",number-align:if doctor{center+top}else{center+bottom},header-ascent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{if doctor{[CHƯƠNG #a.first()]}else{[CHƯƠNG #numbering("I",a.first())]}}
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
    align(center,text(size:body-size,weight:"bold",style:if doctor{"italic"}else{"normal"},
      [#c.supplement #c.counter.display(c.numbering). #c.body]))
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
      if intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,{
        if not intro(h.body) and not ending(h.body){
          centerline(numbering(h.numbering,..counter(heading).at(h.location())),size:body-size,lines:lead)
          v(lead)
        }
        centerline(upper(as-text(h.body)),size:body-size,lines:lead)
      })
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
    heading-title(if doctor{[DANH MỤC CÁC CÔNG TRÌNH KHOA HỌC ĐÃ CÔNG BỐ LIÊN QUAN ĐẾN LUẬN ÁN]}else{[DANH MỤC CÁC CÔNG TRÌNH KHOA HỌC ĐÃ CÔNG BỐ]},outlined:true)
    s("publications")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    heading-title([TÀI LIỆU THAM KHẢO],outlined:true)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    let entries=slots.at("bib_entries",default:())
    if entries.len()>0{
      if has("bib_manual"){s("bib_manual");parbreak()}
      if entries.first().label==none{
        let count-manual(c)=if c.func()==enum.item{1}else if c.has("children"){c.children.map(count-manual).sum(default:0)}else{0}
        let start=if has("bib_manual"){count-manual(s("bib_manual"))}else{0}
        let numbered=entries.enumerate().map(((i,e))=>e+(label:[#(start+i+1).]))
        oni-bib-default(mode:"grid",entries:numbered,leading:lead,entry-spacing:lead)
      }else{
        oni-bib-default(mode:"grid",entries:entries,leading:lead,entry-spacing:lead)
      }
    }else if has("bib_manual"){s("bib_manual")}
    else{render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1cm)}
  }
  if has("appendix"){
    fresh()
    if doctor{counter(page).update(1)}
    set page(numbering:if doctor{none}else{"1"},number-align:if doctor{center+top}else{center+bottom},header:if doctor{context align(center,str(counter(page).get().first())+".PL")}else{auto})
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
  if named and (final or has("revision")){
    fresh()
    set page(numbering:none,header:none)
    if doctor{
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(1fr,1fr),column-gutter:1cm,align:center+top,
        block(width:100%,{
          strong[CÁN BỘ HƯỚNG DẪN]
          v(2cm)
          get("supervisor")
          if get("supervisor2")!=""{parbreak();v(2cm);get("supervisor2")}
        }),
        block(width:100%,{
          strong[NGHIÊN CỨU SINH]
          v(2cm)
          student
        }))
      v(2cm)
      grid(columns:(1fr,1fr),column-gutter:1cm,align:center+top,
        block(width:100%,{[Xác nhận của Chủ tịch Hội đồng];v(2cm);get("chair")}),
        block(width:100%,{[Xác nhận của Thư kí Hội đồng];v(2cm);get("secretary")}))
      v(2cm)
      centerline([XÁC NHẬN CỦA CƠ SỞ ĐÀO TẠO],size:13pt)
      if has("revision"){v(lead);s("revision")}
    }else{
      heading-title([XÁC NHẬN LUẬN VĂN ĐÃ CHỈNH SỬA#linebreak()THEO GÓP Ý CỦA HỘI ĐỒNG])
      s("revision")
      v(1cm)
      signer([HỌC VIÊN CAO HỌC#linebreak()#emph[(kí và ghi rõ họ tên)]],student)
      v(2cm)
      {
        set par(first-line-indent:0pt,justify:false)
        grid(columns:(1fr,1fr),column-gutter:1cm,align:center+top,
          block(width:100%,{strong[CHỦ TỊCH HỘI ĐỒNG];parbreak();emph[(kí và ghi rõ họ tên)];v(2cm);get("chair")}),
          block(width:100%,{strong[CÁN BỘ HƯỚNG DẪN];parbreak();emph[(kí và ghi rõ họ tên)];v(2cm);get("supervisor")}))
      }
    }
  }
}
