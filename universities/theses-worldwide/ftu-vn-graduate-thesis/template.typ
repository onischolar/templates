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
  let body-size=if get("body_size")=="14"{14pt}else{13pt}
  let lead=if body-size==14pt{10.2pt}else{9.4pt}
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","LỜI MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:if doctor{.65cm}else{.9cm})
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:3cm,bottom:if doctor{3.5cm}else{3cm}),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:14pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:2.7cm,right:2.7cm,top:2.8cm,bottom:3cm),
      background:place(top+left,dx:2.2cm,dy:2.2cm,rect(width:16.6cm,height:25.4cm,stroke:1.3pt,
        inset:2pt,rect(width:16.4cm,height:25.2cm,stroke:.5pt))))
    centerline([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:if doctor{17pt}else{16pt})
    centerline([TRƯỜNG ĐẠI HỌC NGOẠI THƯƠNG],size:if doctor{17pt}else{16pt})
    centerline("---------***---------",size:16pt)
    if not doctor and not inner and has("logo"){
      // Optional, legally supplied university image; keep original descriptive alt.
      v(10pt)
      align(center,block(width:4.5cm,height:4.5cm,align(center+horizon,{
        show image:set image(width:4.5cm,alt:"Trường Đại học Ngoại thương")
        set figure(numbering:none,outlined:false)
        show figure:f=>f.body
        s("logo")
      })))
    }
    v(if not doctor and not inner and has("logo"){.35fr}else{1.3fr})
    centerline(degree,size:if doctor{26pt}else{24pt})
    v(.8fr)
    centerline(upper(meta.title),size:if doctor{20pt}else{18pt},lines:9pt)
    v(.8fr)
    centerline([Ngành: #get("major")],size:if doctor and not inner{20pt}else{14pt})
    if inner{centerline([Mã số: #get("major_code")],size:13pt,bold:false)}
    v(.8fr)
    if inner{
      set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
      align(center,block(width:92%,{
        if named{
          align(center,if doctor{[Nghiên cứu sinh: #student]}else{[Họ và tên học viên: #student]})
          parbreak()
          if private("supervisor")!=""{align(center,[Người hướng dẫn khoa học: #private("supervisor")]);parbreak()}
          if private("supervisor2")!=""{align(center,private("supervisor2"))}
        }
      }))
    }else{
      centerline(upper(student),size:20pt)
    }
    v(2fr)
    centerline([Hà Nội – #get("year")],size:13pt)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let heading-title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:14pt,weight:"bold",top-edge:body-size,bottom-edge:0pt)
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
  set page(numbering:"i",number-align:if doctor{center+bottom}else{center+top},header-ascent:30%)
  if named and has("declaration"){
    heading-title([LỜI CAM ĐOAN],outlined:not doctor)
    s("declaration")
    v(lead)
    signer(if doctor{[Tác giả Luận án]}else{[Tác giả]},student)
    fresh()
  }
  if named and has("acknowledgements"){
    heading-title([LỜI CẢM ƠN],outlined:not doctor)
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
      let front=t in ("LỜI CAM ĐOAN","LỜI CẢM ƠN","MỤC LỤC","DANH MỤC CÁC TỪ VIẾT TẮT","DANH MỤC BẢNG BIỂU","DANH MỤC HÌNH VẼ","DANH MỤC BIỂU ĐỒ","DANH MỤC SƠ ĐỒ")
      if not doctor or not front{
        box(width:1fr,repeat[.])
        e.page()
      }
    }))
    outline(title:none,depth:4)
  }
  let abbrev()={
    if has("abbreviations") or has("symbols"){
      fresh()
      heading-title([DANH MỤC CÁC TỪ VIẾT TẮT],outlined:not doctor)
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
    }
  }
  let list-floats(kind,title)=context{
    if query(figure.where(kind:kind,outlined:true)).len()>0{
      fresh()
      heading-title(title,outlined:not doctor)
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
  if not doctor{abbrev()}
  if doctor{list-floats(image,[DANH MỤC HÌNH VẼ])}
  list-floats(table,[DANH MỤC BẢNG BIỂU])
  if has("charts"){
    fresh()
    heading-title([DANH MỤC BIỂU ĐỒ],outlined:not doctor)
    s("charts")
  }
  if not doctor{list-floats(image,[DANH MỤC HÌNH VẼ])}
  if has("diagrams"){
    fresh()
    heading-title([DANH MỤC SƠ ĐỒ],outlined:not doctor)
    s("diagrams")
  }
  if doctor{abbrev()}
  if not doctor and (has("abstract") or has("abstract-en")){
    fresh()
    heading-title([TÓM TẮT LUẬN VĂN])
    s("abstract")
    if has("abstract-en"){parbreak();{set text(lang:"en");s("abstract-en")}}
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:if doctor{center+bottom}else{center+top},header-ascent:30%)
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
      [#c.supplement #c.counter.display(c.numbering): #c.body]))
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
    context if doctor and (has("abstract") or has("abstract-en")) and not query(heading.where(level:1)).any(h=>intro(h.body)){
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
    set page(numbering:"1",number-align:if doctor{center+bottom}else{center+top})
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
