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
  let project=get("degree_type")=="project"
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{"Luận án tiến sĩ kinh tế"}else if project{"Đề án tốt nghiệp thạc sĩ"}else{"Luận văn thạc sĩ"}
  let body-size=if doctor and get("body_size")=="14"{14pt}else{13pt}
  let lead=body-size*(if doctor and get("line_spacing")=="1.5"{.7230769}else{.4923077})
  let para-extra=if doctor{0pt}else{6pt}
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead+para-extra,first-line-indent:1cm)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:3.5cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:3.4cm,right:2.6cm,top:3cm,bottom:2.9cm),
      background:place(top+left,dx:2.5cm,dy:2.3cm,rect(width:16.4cm,height:25.4cm,stroke:1pt,
        inset:2pt,rect(width:16.2cm,height:25.2cm,stroke:.5pt))))
    centerline([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:15pt,bold:false)
    centerline([TRƯỜNG ĐẠI HỌC THƯƠNG MẠI],size:15pt)
    v(3pt)
    centerline("-------------------------",size:14pt)
    v(if inner{1fr}else{2fr})
    centerline(student,size:17pt)
    v(1.3fr)
    centerline(upper(meta.title),size:20pt,lines:7pt)
    if inner{
      v(.65fr)
      align(center,block(width:70%,{
        set text(size:16pt,weight:"bold")
        set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:5pt)
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:5pt,row-gutter:6pt,
          [Ngành],[:],get("major"),
          [Mã số],[:],get("major_code"))
      }))
    }
    v(if inner{.5fr}else{1.7fr})
    centerline(degree,size:18pt)
    if inner{
      v(.9fr)
      centerline([Người hướng dẫn khoa học:],size:16pt)
      v(5pt)
      for (i,supervisor) in (private("supervisor"),private("supervisor2")).filter(x=>x!="").enumerate(){
        centerline(if private("supervisor2")!=""{[#(i+1). #supervisor]}else{supervisor},size:15pt)
      }
    }
    v(if inner{1.1fr}else{2.6fr})
    centerline([Hà Nội#if get("year")!=""{[, Năm #get("year")]}],size:15pt)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:body-size,weight:"bold",top-edge:1em,bottom-edge:0pt)
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let signer(label,person)=align(right,block(width:55%,{
    centerline([Hà Nội, #get("declaration_date")],size:13pt,bold:false)
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  counter(page).update(1)
  set page(numbering:"i",number-align:center+top,header-ascent:30%)
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:true)
    s("declaration")
    v(lead)
    signer(if doctor{[Tác giả Luận án]}else{[Tác giả]},student)
    fresh()
  }
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:true)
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
      if e.level==1 and not appendix and el.numbering!=none{upper(t)}else{el.body}
      box(width:1fr,repeat[.])
      e.page()
    }))
    outline(title:none,depth:3)
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      fresh()
      heading-title([DANH MỤC CÁC TỪ VIẾT TẮT],outlined:true)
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
  abbrev()
  list-floats(table,[DANH MỤC BẢNG BIỂU])
  if has("charts"){
    fresh()
    heading-title([DANH MỤC BIỂU ĐỒ],outlined:true)
    s("charts")
  }
  list-floats(image,[DANH MỤC HÌNH VẼ])
  if has("diagrams"){
    fresh()
    heading-title([DANH MỤC SƠ ĐỒ],outlined:true)
    s("diagrams")
  }
  if not doctor and (has("abstract") or has("abstract-en") or meta.keywords_list.len()>0){
    fresh()
    heading-title([TÓM TẮT KẾT QUẢ NGHIÊN CỨU])
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    if has("abstract-en"){parbreak();{set text(lang:"en");s("abstract-en")}}
    if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}

  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+top,header-ascent:30%)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[CHƯƠNG #a.first():]}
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
      if doctor and intro(h.body){
        // Official doctoral abstracts are submitted separately; preserve filled abstract as opening text.
        set text(size:body-size,weight:"regular")
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
        if meta.keywords_list.len()>0{[#strong[Từ khóa:] #meta.keywords_list.join(", ")];parbreak()}
        if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join(", ")];parbreak()}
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
    context if doctor and (has("abstract") or has("abstract-en") or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0) and not query(heading.where(level:1)).any(h=>intro(h.body)){
      if has("abstract"){s("abstract");parbreak()}
      if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
      if meta.keywords_list.len()>0{[#strong[Từ khóa:] #meta.keywords_list.join(", ")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join(", ")];parbreak()}
    }
    s("body")
  }
  if named and has("publications"){
    fresh()
    heading-title(if doctor{[DANH MỤC CÁC CÔNG TRÌNH ĐÃ CÔNG BỐ KẾT QUẢ NGHIÊN CỨU CỦA ĐỀ TÀI LUẬN ÁN]}else{[DANH MỤC CÔNG TRÌNH CỦA TÁC GIẢ]},outlined:true)
    s("publications")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    heading-title([DANH MỤC TÀI LIỆU THAM KHẢO],outlined:true)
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
}
