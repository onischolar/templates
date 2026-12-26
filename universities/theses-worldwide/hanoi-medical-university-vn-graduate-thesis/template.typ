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
  let resident=get("degree_type")=="resident"
  let spec=get("degree_type")=="specialist2"
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if doctor{[LUẬN ÁN TIẾN SĨ #upper(get("degree_field"))]}else if resident{[LUẬN VĂN BÁC SĨ NỘI TRÚ]}else if spec{[LUẬN VĂN CHUYÊN KHOA CẤP II]}else{[LUẬN VĂN THẠC SĨ #upper(get("degree_field"))]}
  let body-size=if get("body_size")=="14"{14pt}else{13pt}
  let ratio=1.5
  let lead=body-size*(ratio*1.1487179 - 1.0)
  let para-extra=0pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("ĐẶT VẤN ĐỀ","MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN VÀ KHUYẾN NGHỊ","KẾT LUẬN CHUNG","KIẾN NGHỊ","KHUYẾN NGHỊ","CONCLUSION","CONCLUSIONS")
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
    set page(margin:(left:2.9cm,right:2.9cm,top:2.7cm,bottom:2.5cm),numbering:none,
      background:place(top+left,dx:2.3cm,dy:2.1cm,rect(width:16.4cm,height:25.6cm,stroke:1.3pt)))
    {
      set text(size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      grid(columns:(1fr,auto),align:(left+top,right+top),[BỘ GIÁO DỤC VÀ ĐÀO TẠO],[BỘ Y TẾ])
    }
    centerline([TRƯỜNG ĐẠI HỌC Y HÀ NỘI],size:14pt)
    v(6pt)
    // Use an authorized university emblem supplied in slot:logo.
    if has("logo"){
      align(center,block(width:30mm,height:38mm,align(center+horizon,{
        show image:set image(width:30mm,height:38mm,fit:"contain",alt:"Hanoi Medical University")
        set figure(numbering:none,outlined:false)
        show figure:f=>f.body
        s("logo")
      })))
    }else{v(38mm)}
    v(.8fr)
    centerline(upper(student),size:14pt)
    v(1.1fr)
    centerline(upper(meta.title),size:19pt,lines:5pt)
    if inner{
      v(.7fr)
      align(center,block(width:80%,{
        set text(size:14pt)
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        grid(columns:(auto,auto,1fr),align:left+top,column-gutter:4pt,row-gutter:5pt,
          [Chuyên ngành],[:],get("major"),
          [Mã số],[:],get("major_code"))
      }))
    }
    v(if inner{.7fr}else{2fr})
    centerline(degree,size:16pt)
    if inner{
      v(.7fr)
      centerline([NGƯỜI HƯỚNG DẪN KHOA HỌC:],size:14pt,bold:false)
      for (i,ad) in (private("supervisor"),private("supervisor2")).filter(x=>x!="").enumerate(){
        centerline([#(i+1). #ad],size:14pt,bold:false)
      }
    }
    v(1.5fr)
    centerline([HÀ NỘI - #get("year")],size:14pt)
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
  let signer(label,person)=align(right,block(width:55%,{
    if get("declaration_date")!=""{centerline([Hà Nội, #get("declaration_date")],size:13pt,bold:false)}
    centerline(label,size:13pt,bold:false)
    v(2.3cm)
    centerline(person,size:13pt)
  }))
  set page(numbering:none)
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:true)
    s("acknowledgements")
    v(lead)
    signer(if doctor{[Tác giả luận án]}else{[Học viên]},student)
    fresh()
  }
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:true)
    s("declaration")
    v(lead)
    signer([Người viết cam đoan],student)
    fresh()
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      heading-title([DANH MỤC CHỮ VIẾT TẮT],outlined:true)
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
      let starts=query(<hmu-main-start>)
      if starts.len()>0 and el.location().page()>=starts.first().location().page(){box(width:1fr,repeat[.]);e.page()}
    }))
    align(right,emph[Trang])
    outline(title:none,depth:3)
  }
  fresh()
  abbrev()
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
  list-floats(table,[DANH MỤC BẢNG])
  list-floats(image,[DANH MỤC HÌNH])
  counter(page).update(1)
  set page(numbering:"1",number-align:center+top,header-ascent:30%)
  [#metadata(none) <hmu-main-start>]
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
        centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[CHƯƠNG #counter(heading).at(h.location()).first(): #upper(as-text(h.body))]},size:14pt,lines:lead))
      if intro(h.body){
        // Official thesis summaries are submitted separately; preserve filled abstract as opening text.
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
      set text(size:body-size,weight:"regular",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    context if (has("abstract") or has("abstract-en") or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0) and not query(heading.where(level:1)).any(h=>intro(h.body)){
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
      heading-title([DANH MỤC CÁC CÔNG TRÌNH ĐÃ CÔNG BỐ LIÊN QUAN ĐẾN LUẬN ÁN],outlined:true)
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
  works()
  reference-list()
  appendices()
}
