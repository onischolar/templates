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
  let kind=if doctor{"LUẬN ÁN TIẾN SĨ"}else if project{"ĐỀ ÁN TỐT NGHIỆP THẠC SĨ"}else{"LUẬN VĂN TỐT NGHIỆP THẠC SĨ"}
  let field=if get("degree_field")!=""{get("degree_field")}else{get("major")}
  let lead=6.4pt
  let gap=lead+6pt
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(t)=if t.has("text"){t.text}else if t.has("children"){t.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","INTRODUCTION")
  let special(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","INTRODUCTION","KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:13pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:gap,first-line-indent:0pt)
  set page(paper:"a4",margin:(left:3cm,right:2cm,top:2cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let cl(c,size:13pt,bold:false,lines:single)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    set page(margin:(left:2.8cm,right:2.3cm,top:2.3cm,bottom:2.3cm),
      background:place(top+left,dx:1.45cm,dy:1.45cm,rect(width:18.1cm,height:26.8cm,stroke:.7pt)))
    cl([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:14pt)
    cl([ĐẠI HỌC KINH TẾ QUỐC DÂN],size:14pt,bold:true)
    v(4pt)
    if not doctor and has("logo"){
      // Supply a legally authorised university logo in slot:logo with descriptive alt.
      align(center,block(width:26mm,height:26mm,align(center+horizon,{
        show image:set image(width:26mm,alt:"Đại học Kinh tế Quốc dân")
        set figure(numbering:none,outlined:false)
        show figure:f=>f.body
        s("logo")
      })))
    }else{
      align(center,line(length:4.6cm,stroke:.6pt))
    }
    v(1fr)
    cl(if doctor{upper(student)}else{student},size:14pt,bold:true)
    v(1.15fr)
    cl(upper(meta.title),size:17pt,bold:true,lines:6pt)
    if inner and doctor{
      v(10pt)
      {
        set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
        align(center,block(width:80%,grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,
          [Chuyên ngành:],get("major"),[Mã số:],get("major_code"))))
      }
    }
    v(1.6fr)
    cl(kind,size:20pt,bold:true,lines:4pt)
    cl([NGÀNH #upper(field)],size:17pt,bold:true,lines:4pt)
    if inner and not doctor{
      v(6pt)
      cl([MÃ SỐ: #get("major_code")])
    }
    if inner{
      v(1fr)
      {
        set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
        let advisors=(private("supervisor"),private("supervisor2")).filter(x=>x!="")
        let labels=if advisors.len()>1{advisors.enumerate().map(((i,a))=>[#(i+1). #a])}else{advisors}
        align(center,block(width:85%,grid(columns:(auto,1fr),align:left+top,column-gutter:7pt,
          emph[Người hướng dẫn khoa học:],
          block(width:100%,for a in labels{a;parbreak()}))))
      }
    }
    v(1.4fr)
    cl([Hà Nội – #get("year")],size:14pt,bold:true)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:gap,sticky:true)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let thanks()={title([LỜI CẢM ƠN]);s("acknowledgements")}
  if not doctor and named and has("acknowledgements"){thanks();fresh()}
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  if named and has("declaration"){
    title([LỜI CAM ĐOAN])
    s("declaration")
    v(8pt)
    align(right,block(width:55%,{
      cl([Hà Nội, #get("declaration_date")])
      cl([Họ tên và chữ ký])
      v(2.5cm)
      cl(student,bold:true)
    }))
    if not doctor{
      v(lead)
      align(right,block(width:55%,{cl([Xác nhận của người hướng dẫn]);v(2cm);cl(private("supervisor"))}))
    }
    fresh()
  }
  if not doctor and named and has("similarity"){
    title([KẾT QUẢ KIỂM TRA ĐỘ TRÙNG LẶP])
    s("similarity")
    fresh()
  }
  if doctor and named and has("acknowledgements"){thanks();fresh()}
  title([MỤC LỤC],outlined:doctor)
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,inset:(left:(e.level - 1)*6mm),{
      let el=e.element
      if el.numbering=="1.1" and e.level==1{
        [Phụ lục #counter(heading).at(el.location()).first(). #el.body]
      }else{
        if el.numbering!=none and not special(el.body){e.prefix();h(5pt)}
        if e.level==1 and el.numbering!=none{upper(as-text(el.body))}else{el.body}
      }
      if doctor or as-text(el.body)!="LỜI CẢM ƠN"{
        box(width:1fr,repeat[.])
        e.page()
      }
    }))
    outline(title:none,depth:3)
  }
  let terms()={
    if has("abbreviations") or has("symbols"){
      fresh()
      title([DANH MỤC TỪ VIẾT TẮT])
      s("abbreviations")
      if has("abbreviations") and has("symbols"){parbreak()}
      s("symbols")
    }
  }
  if doctor{terms()}
  context{
    for (t,k) in (([DANH MỤC BẢNG],table),([DANH MỤC HÌNH],image)){
      if query(figure.where(kind:k,outlined:true)).len()>0{
        fresh()
        title(t)
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        outline(title:none,target:figure.where(kind:k))
      }
    }
  }
  if not doctor{
    terms()
    if has("abstract"){
      fresh()
      title(if project{[TÓM TẮT NỘI DUNG ĐỀ ÁN]}else{[TÓM TẮT NỘI DUNG LUẬN VĂN]})
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
    }
    if has("abstract-en"){
      if has("abstract"){v(gap)}else{fresh()}
      title([ABSTRACT])
      {set text(lang:"en");s("abstract-en")}
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
    }
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom)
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
  show figure.caption:c=>block(width:100%,above:gap,below:gap,sticky:c.kind==table,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:gap)
    align(center,text(size:13pt,weight:"bold",[#c.supplement #c.counter.display(c.numbering). #c.body]))
  })
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Phương trình])
  show quote.where(block:true):set block(inset:(left:2cm))
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  {
    show heading.where(level:1):h=>{
      fresh()
      if intro(h.body){counter(heading).update(0)}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:gap,sticky:true,
        cl(if special(h.body){upper(as-text(h.body))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]},size:14pt,bold:true,lines:lead))
      if doctor and intro(h.body){
        set text(size:13pt,weight:"regular",style:"normal")
        set par(first-line-indent:0pt,justify:true,leading:lead,spacing:gap)
        if has("abstract"){s("abstract");parbreak()}
        if has("abstract-en"){{set text(lang:"en");s("abstract-en")};parbreak()}
      }
    }
    show heading.where(level:2):h=>block(width:100%,above:gap,below:gap,sticky:true,{
      set text(size:14pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:3):h=>block(width:100%,above:gap,below:gap,sticky:true,{
      set text(size:14pt,weight:"bold",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    show heading.where(level:4):h=>block(width:100%,above:gap,below:gap,sticky:true,{
      set text(size:14pt,weight:"regular",style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    s("body")
  }
  if named and has("publications"){
    fresh()
    title([DANH MỤC CÔNG TRÌNH KHOA HỌC ĐÃ CÔNG BỐ CỦA TÁC GIẢ])
    s("publications")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([DANH MỤC TÀI LIỆU THAM KHẢO])
    set par(first-line-indent:0pt,leading:lead,spacing:gap)
    if slots.at("bib_entries",default:()).len()>0{
      let count-manual(c)=if c.func()==enum.item{1}else if c.has("children"){c.children.map(count-manual).sum(default:0)}else{0}
      let start=if has("bib_manual"){count-manual(s("bib_manual"))}else{0}
      if has("bib_manual"){s("bib_manual");parbreak()}
      let numbered=()
      for (i,e) in slots.bib_entries.enumerate(){
        numbered.push(e + (label:[#(start+i+1).]))
      }
      oni-bib-default(mode:"grid",entries:numbered,leading:lead,entry-spacing:gap)
    }else if has("bib_manual"){s("bib_manual")}
    else{render-bib(s("bibliography"),size:13pt,leading:lead,entry-spacing:gap,hanging-indent:1cm)}
  }
  if has("appendix"){
    fresh()
    title([PHỤ LỤC],outlined:false)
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
      block(width:100%,above:0pt,below:gap,sticky:true,cl([Phụ lục #n. #head.body],size:14pt,bold:true))
    }
    s("appendix")
  }
}
