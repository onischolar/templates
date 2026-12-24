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
  let field=if get("degree_field")=="law"{"LUẬT HỌC"}else if get("degree_field")=="management"{"QUẢN TRỊ KINH DOANH"}else{"KINH TẾ"}
  let kind=if doctor{"LUẬN ÁN TIẾN SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let city=if get("city")!=""{get("city")}else{"TP. HỒ CHÍ MINH"}
  let fresh()=pagebreak(weak:true)
  let lead=9.4pt
  let single=1.95pt
  let as-text(t)=if t.has("text"){t.text}else if t.has("children"){t.children.map(as-text).join()}else{""}
  let special(h)=upper(as-text(h)) in ("MỞ ĐẦU","INTRODUCTION","KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:13pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:if doctor{3cm}else{3.5cm},bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let center-line(c,size:13pt,bold:false,lines:single)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover-header()={
    center-line(if doctor{[ĐẠI HỌC QUỐC GIA TP. HCM]}else{[ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH]},size:14pt,bold:not doctor)
    v(3pt)
    center-line([TRƯỜNG ĐẠI HỌC KINH TẾ - LUẬT],size:14pt,bold:true)
  }
  {
    set page(margin:(left:2cm,right:2cm,top:2.5cm,bottom:2.5cm),numbering:none)
    cover-header()
    v(1.4fr)
    center-line(if doctor{upper(student)}else{student},size:14pt,bold:not doctor)
    v(1.4fr)
    center-line(if doctor{upper(meta.title)}else{meta.title},size:16pt,bold:true,lines:4pt)
    v(1fr)
    center-line([#kind #field],size:14pt,bold:not doctor)
    v(3fr)
    center-line(if doctor{[Tp. Hồ Chí Minh năm #get("year")]}else{[TP. HỒ CHÍ MINH – #get("year")]},size:12pt,bold:not doctor)
  }
  fresh()
  if not doctor and named and get("binding_spine")=="yes"{
    {
      set page(margin:2cm,numbering:none)
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      align(center,table(columns:(3.2cm,),rows:(11cm,11cm,3cm),stroke:.5pt,
        align:center+horizon,inset:3pt,
        text(size:12pt,weight:"bold",student),
        text(size:12pt,weight:"bold",meta.title),
        text(size:12pt,weight:"bold",get("year"))))
    }
    fresh()
  }
  {
    set page(margin:(left:2cm,right:2cm,top:2.5cm,bottom:2.5cm),numbering:none)
    cover-header()
    v(1.3fr)
    center-line(if doctor{upper(student)}else{student},size:14pt,bold:not doctor)
    v(1.1fr)
    center-line(if doctor{upper(meta.title)}else{meta.title},size:16pt,bold:true,lines:4pt)
    v(.5fr)
    {
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      align(center,{
        let label=if doctor{[Chuyên ngành:]}else{[Ngành:]}
        if doctor{[#label #get("major")]}else{emph([#label #get("major")])}
        parbreak()
        if doctor{[Mã số chuyên ngành: #get("major_code")]}else{emph([Mã số: #get("major_code")])}
      })
    }
    if not doctor{
      v(1fr)
      center-line([#kind #field],size:14pt,bold:true)
    }
    v(1fr)
    {
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      if doctor and get("defense_stage")=="institution"{
        grid(columns:(auto,1fr),column-gutter:6pt,row-gutter:4pt,align:left+top,
           [Phản biện độc lập 1:],private("independent1"),[Phản biện độc lập 2:],private("independent2"),[Phản biện độc lập 3:],private("reviewer3"))
      }else{
        center-line([NGƯỜI HƯỚNG DẪN KHOA HỌC],size:13pt,bold:true)
        if not doctor{
          center-line(private("supervisor"),bold:true)
          if private("supervisor2")!=""{center-line(private("supervisor2"),bold:true)}
        }else{
          align(center,block(width:85%,grid(columns:(auto,1fr),column-gutter:6pt,align:left+top,
            [1.],private("supervisor"),[2.],private("supervisor2"))))
        }
      }
    }
    v(2fr)
    center-line(if doctor{[Tp. Hồ Chí Minh năm #get("year")]}else{[#upper(city) – #get("year")]},size:12pt,bold:not doctor)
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
      center-line([TÁC GIẢ],bold:true)
      v(2cm)
      center-line(student)
    }))
  }
  if named and has("declaration"){declaration();fresh()}
  if named and has("acknowledgements"){
    title([LỜI CẢM ƠN])
    s("acknowledgements")
    fresh()
  }
  let abbrev-list()={
    if has("abbreviations") or has("symbols"){
      title([DANH MỤC CÁC CHỮ VIẾT TẮT])
      set par(first-line-indent:0pt)
      s("abbreviations")
      s("symbols")
      fresh()
    }
  }
  let figure-lists()={
    context{
      let figs=query(figure.where(outlined:true))
      if doctor{
        for (t,k) in (([DANH MỤC BẢNG BIỂU],table),([DANH MỤC HÌNH VẼ, ĐỒ THỊ],image)){
          if query(figure.where(kind:k,outlined:true)).len()>0{
            title(t)
            set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
            outline(title:none,target:figure.where(kind:k))
            fresh()
          }
        }
      }else if figs.len()>0{
        title([DANH MỤC CÁC BẢNG BIỂU, HÌNH VẼ, ĐỒ THỊ])
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        outline(title:none,target:figure.where(outlined:true))
        fresh()
      }
    }
  }
  if not doctor{abbrev-list();figure-lists()}
  title([MỤC LỤC],outlined:not doctor)
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*6mm),{
      let el=e.element
      if el.numbering!=none and not special(el.body){e.prefix();h(5pt)}
      if e.level==1 and el.numbering!=none{upper(as-text(el.body))}else{el.body}
      box(width:1fr,repeat[.])
      e.page()
    }))
    outline(title:none,depth:3)
  }
  fresh()
  if doctor{abbrev-list();figure-lists()}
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
  show table.cell:set text(size:13pt)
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
      if upper(as-text(h.body)) in ("MỞ ĐẦU","INTRODUCTION"){
        set text(size:13pt,weight:"regular",style:"normal")
        set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:lead,spacing:lead)
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){
          {set text(lang:"en");s("abstract-en")}
          parbreak()
        }
      }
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
  if named and has("publications"){fresh();publications()}
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([TÀI LIỆU THAM KHẢO])
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has("bibliography"){render-bib(s("bibliography"),size:13pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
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
