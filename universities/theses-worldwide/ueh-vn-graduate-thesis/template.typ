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
  let student=if named{upper(meta.authors.map(a=>a.name).join(", "))}else{""}
  let kind=if doctor{"LUẬN ÁN TIẾN SĨ KINH TẾ"}else if project{"ĐỀ ÁN TỐT NGHIỆP THẠC SĨ"}else{"LUẬN VĂN THẠC SĨ"}
  let body-size=if doctor{12pt}else{13pt}
  let lead=if doctor{8.7pt}else{9.4pt}
  let single=2pt
  let fresh()=pagebreak(weak:true)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let intro(h)=upper(as-text(h)) in ("MỞ ĐẦU","PHẦN MỞ ĐẦU","INTRODUCTION")
  let ending(h)=upper(as-text(h)) in ("KẾT LUẬN","KẾT LUẬN VÀ KIẾN NGHỊ","KẾT LUẬN CHUNG","CONCLUSION","CONCLUSIONS")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"vi",region:"VN",size:body-size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:1cm)
  set page(paper:"a4",margin:(left:3.5cm,right:2cm,top:if doctor{4.34cm}else{3.5cm},bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let centerline(c,size:16pt,bold:true,lines:4pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let cover(inner:false)={
    let frame=if doctor{none}else{place(top+left,dx:1.65cm,dy:1.65cm,{
      rect(width:17.7cm,height:26.4cm,stroke:2pt)
      place(top+left,dx:2pt,dy:2pt,rect(width:17.7cm-4pt,height:26.4cm-4pt,stroke:.5pt))
    })}
    set page(margin:(left:2.5cm,right:2.5cm,top:2.3cm,bottom:2.3cm),background:frame)
    centerline([BỘ GIÁO DỤC VÀ ĐÀO TẠO],size:14pt)
    centerline([ĐẠI HỌC KINH TẾ THÀNH PHỐ HỒ CHÍ MINH],size:14pt)
    if not doctor{v(4pt);align(center,line(length:8cm,stroke:.6pt))}
    v(if inner{.8fr}else{1.2fr})
    centerline(student,size:if doctor{18pt}else{16pt})
    v(if inner{.9fr}else{1.4fr})
    centerline(upper(meta.title),size:18pt,lines:6pt)
    if inner{
      v(1fr)
      if doctor{
        align(center,block(width:75%,{
          set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
          grid(columns:(auto,auto,1fr),align:left+top,column-gutter:4pt,
            [Chuyên ngành],[:],get("major"),[Mã ngành],[:],get("major_code"))
        }))
      }else{
        centerline([Chuyên ngành: #get("major")],size:14pt,bold:false)
        centerline([Hướng đào tạo: #get("training_track")],size:14pt,bold:false)
        centerline([Mã số: #get("major_code")],size:14pt,bold:false)
      }
    }
    v(1.3fr)
    centerline(kind,size:if doctor{18pt}else{16pt})
    if inner{
      v(.8fr)
      centerline(if doctor{[Người hướng dẫn khoa học:]}else{[NGƯỜI HƯỚNG DẪN KHOA HỌC:]},size:14pt,bold:false)
      let advisors=(private("supervisor"),private("supervisor2")).filter(a=>a!="")
      for (i,a) in advisors.enumerate(){
        centerline(if doctor and advisors.len()>1{[Hướng dẫn #(i+1): #a]}else{a},size:14pt,bold:false)
      }
    }
    v(if inner{1.5fr}else{3.4fr})
    centerline(if doctor{[TP HỒ CHÍ MINH#if get("year")!=""{[ \- NĂM #get("year")]}]}else{[Thành phố Hồ Chí Minh#if get("year")!=""{[ – Năm #get("year")]}]},size:14pt)
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead,sticky:true)
    show heading:set text(size:if doctor{12pt}else{14pt},weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false,leading:lead)
    align(center,heading(level:1,outlined:outlined,t))
  }
  let folio(n)={
    set text(size:if doctor{10pt}else{13pt},font:latin-serif)
    align(center,counter(page).display(n))
  }
  counter(page).update(1)
  set page(header:if doctor{context folio("i")}else{none},header-ascent:65%)
  if named and has("declaration"){
    title([LỜI CAM ĐOAN])
    s("declaration")
    v(12pt)
    align(right,block(width:62%,{
      centerline([Thành phố Hồ Chí Minh, #get("declaration_date")],size:13pt,bold:false)
      centerline(if doctor{[Nghiên cứu sinh]}else{[Tác giả]},size:13pt,bold:false)
      v(2cm)
      centerline(student,size:13pt)
    }))
    fresh()
  }
  if named and has("acknowledgements"){
    title([LỜI CẢM ƠN])
    s("acknowledgements")
    fresh()
  }
  title([MỤC LỤC])
  {
    set par(first-line-indent:0pt,leading:lead,spacing:single,justify:false)
    if not doctor{strong[TRANG PHỤ BÌA];parbreak()}
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:single,{
      let el=e.element
      let t=as-text(el.body)
      let is-appendix=el.numbering=="1.1" and e.level==1
      let prefix=if is-appendix{[Phụ lục #counter(heading).at(el.location()).first():]}else if el.numbering!=none and not intro(el.body) and not ending(el.body){e.prefix()}else{[]}
      set text(weight:if e.level==1{"bold"}else{"regular"})
      if prefix!=[]{prefix;h(4pt)}
      if not doctor and t=="TÓM TẮT" and has("abstract-en"){[TÓM TẮT - ABSTRACT]}else if e.level==1 and el.numbering!=none and not is-appendix{upper(t)}else{el.body}
      if (doctor and t not in ("DANH MỤC TÀI LIỆU THAM KHẢO","PHỤ LỤC","DANH MỤC CÔNG TRÌNH NGHIÊN CỨU CỦA TÁC GIẢ") and not is-appendix) or (el.numbering!=none and not is-appendix){
        box(width:1fr,repeat[.])
        if doctor and el.numbering==none{numbering("i",counter(page).at(el.location()).first())}else{e.page()}
      }
    }))
    outline(title:none,depth:4)
  }
  if has("abbreviations") or has("symbols"){
    fresh()
    title([DANH MỤC CÁC TỪ VIẾT TẮT])
    s("abbreviations")
    if has("abbreviations") and has("symbols"){parbreak()}
    s("symbols")
  }
  context{
    if query(figure.where(kind:table,outlined:true)).len()>0{
      fresh()
      title([DANH MỤC CÁC BẢNG])
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      outline(title:none,target:figure.where(kind:table))
    }
  }
  if has("charts"){
    fresh()
    title([DANH MỤC CÁC BIỂU ĐỒ])
    s("charts")
  }
  context{
    if query(figure.where(kind:image,outlined:true)).len()>0{
      fresh()
      title([DANH MỤC CÁC HÌNH])
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      outline(title:none,target:figure.where(kind:image))
    }
  }
  if has("diagrams"){
    fresh()
    title([DANH MỤC CÁC SƠ ĐỒ])
    s("diagrams")
  }
  if has("abstract"){
    fresh()
    title([TÓM TẮT])
    centerline(meta.title,size:13pt)
    v(lead)
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();[#strong[Từ khóa:] #meta.keywords_list.join(", ")]}
  }
  if has("abstract-en"){
    fresh()
    title([ABSTRACT],outlined:doctor or not has("abstract"))
    if get("title_en")!=""{centerline(get("title_en"),size:13pt);v(lead)}
    {set text(lang:"en");s("abstract-en")}
    if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
  }
  fresh()
  counter(page).update(1)
  set page(header:context folio("1"))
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
    align(center,text(size:13pt,weight:"bold",[#c.supplement #c.counter.display(c.numbering): #c.body]))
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
      block(width:100%,above:0pt,below:lead,sticky:true,
        centerline(if intro(h.body) or ending(h.body){upper(as-text(h.body))}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(as-text(h.body))]},size:if doctor{12pt}else{14pt},lines:lead))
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
      set text(size:body-size,style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:lead)
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
    s("body")
  }
  if (named and has("publications")) or has("bibliography") or has("appendix"){fresh()}
  set page(header:none)
  if named and has("publications"){
    title([DANH MỤC CÔNG TRÌNH NGHIÊN CỨU CỦA TÁC GIẢ])
    s("publications")
    fresh()
  }
  if has("bibliography"){
    title([DANH MỤC TÀI LIỆU THAM KHẢO])
    render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead,hanging-indent:1cm)
  }
  if has("appendix"){
    fresh()
    title([PHỤ LỤC])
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
      block(width:100%,above:0pt,below:lead,sticky:true,centerline([Phụ lục #n. #head.body],size:14pt))
    }
    s("appendix")
  }
}
